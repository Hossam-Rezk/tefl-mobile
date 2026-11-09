-- TEFL backend logic: auth trigger, stage engine, feed, directory, RLS, storage, scheduler

-- ---------- Auth ----------
create function public.is_admin() returns boolean
language sql stable security definer set search_path = '' as $$
  select exists (
    select 1 from public.profiles
    where id = (select auth.uid()) and role = 'admin'
  );
$$;

create function public.handle_new_user() returns trigger
language plpgsql security definer set search_path = '' as $$
begin
  insert into public.profiles (id, full_name, phone, language, privacy_consent_at)
  values (
    new.id,
    new.raw_user_meta_data ->> 'full_name',
    new.raw_user_meta_data ->> 'phone',
    case when new.raw_user_meta_data ->> 'language' = 'en'
      then 'en'::public.app_language else 'ar'::public.app_language end,
    case when (new.raw_user_meta_data ->> 'privacy_consent')::boolean is true then now() end
  );
  return new;
end;
$$;

create trigger on_auth_user_created
  after insert on auth.users
  for each row execute function public.handle_new_user();

-- In-app account deletion (PDPL). Cascades to profile, children, favorites, tokens.
create function public.delete_my_account() returns void
language plpgsql security definer set search_path = '' as $$
begin
  if (select auth.uid()) is null then
    raise exception 'not authenticated';
  end if;
  delete from auth.users where id = (select auth.uid());
end;
$$;

-- ---------- Stage Calculation Engine ----------
create function public.timeline_month(p_status public.child_status, p_due date, p_birth date)
returns int
language sql stable set search_path = '' as $$
  with today as (select (now() at time zone 'Africa/Cairo')::date as d)
  select case
    when p_status = 'born' then
      (extract(year from age(today.d, p_birth)) * 12
       + extract(month from age(today.d, p_birth)))::int
    else
      least(9, greatest(1, ceil((280 - (p_due - today.d)) / 7.0 / 4.345)))::int - 10
  end
  from today;
$$;

create view public.child_current_stage with (security_invoker = true) as
select
  c.id as child_id,
  c.mother_id,
  t.m as timeline_month,
  s.id as stage_id,
  s.stage_group,
  s.name_en,
  s.name_ar
from public.children c
cross join lateral (select public.timeline_month(c.status, c.due_date, c.birth_date) as m) t
left join public.stages s on t.m between s.from_month and s.to_month;

-- A new child starts at its current stage, so only real transitions notify.
create function public.children_init_stage() returns trigger
language plpgsql set search_path = '' as $$
begin
  select s.id into new.last_stage_id
  from public.stages s
  where public.timeline_month(new.status, new.due_date, new.birth_date)
    between s.from_month and s.to_month;
  return new;
end;
$$;

create trigger children_init_stage before insert on public.children
  for each row execute function public.children_init_stage();

-- ---------- Feed Builder ----------
create function public.get_feed(p_child_id uuid) returns jsonb
language plpgsql stable set search_path = '' as $$
declare
  v_stage public.child_current_stage%rowtype;
  v_daily_care int;
  v_articles jsonb;
  v_tips jsonb;
  v_products jsonb;
begin
  select * into v_stage from public.child_current_stage where child_id = p_child_id;
  if not found then
    raise exception 'child not found' using errcode = 'P0002';
  end if;

  select id into v_daily_care from public.article_categories where name_en = 'Daily care';

  select coalesce(jsonb_agg(row_to_json(x)), '[]'::jsonb) into v_articles from (
    select a.id, a.title_ar, a.title_en, a.cover_image_path, a.stage_id,
           c.name_ar as category_ar, c.name_en as category_en, c.icon as category_icon
    from public.articles a
    join public.article_categories c on c.id = a.category_id
    where a.is_published
      and a.category_id is distinct from v_daily_care
      and (a.stage_id = v_stage.stage_id or a.stage_id is null)
    order by (a.stage_id is not distinct from v_stage.stage_id) desc, a.created_at desc
    limit 20
  ) x;

  -- Three tips: this exact stage first, then the same group, rotating daily.
  select coalesce(jsonb_agg(row_to_json(x)), '[]'::jsonb) into v_tips from (
    select a.id, a.title_ar, a.title_en, a.body_ar, a.body_en
    from public.articles a
    join public.stages s on s.id = a.stage_id
    where a.is_published
      and a.category_id = v_daily_care
      and s.stage_group = v_stage.stage_group
    order by (a.stage_id = v_stage.stage_id) desc,
             md5(a.id::text || (now() at time zone 'Africa/Cairo')::date::text)
    limit 3
  ) x;

  select coalesce(jsonb_agg(row_to_json(x)), '[]'::jsonb) into v_products from (
    select p.id, p.name_ar, p.name_en, p.brand, p.image_path,
           o.min_price, o.currency
    from public.products p
    join public.product_stages ps on ps.product_id = p.id and ps.stage_id = v_stage.stage_id
    cross join lateral (
      select min(po.price) as min_price, min(po.currency) as currency
      from public.product_offers po
      where po.product_id = p.id and po.in_stock
    ) o
    where p.is_active
    order by o.min_price nulls last
    limit 12
  ) x;

  return jsonb_build_object(
    'stage', to_jsonb(v_stage),
    'articles', v_articles,
    'tips', v_tips,
    'products', v_products
  );
end;
$$;

-- ---------- Directory Services ----------
create function public.provider_types_for_stage(p_group public.stage_group)
returns public.provider_type[]
language sql immutable set search_path = '' as $$
  select case p_group
    when 'pregnancy' then array['obstetrician', 'maternity_hospital']::public.provider_type[]
    when 'infancy' then array['pediatrician', 'childrens_hospital', 'nursery']::public.provider_type[]
    when 'early_childhood' then array['pediatrician', 'childrens_hospital', 'nursery']::public.provider_type[]
    when 'preschool' then array['nursery', 'school', 'pediatrician']::public.provider_type[]
    else array['school', 'pediatrician']::public.provider_type[]
  end;
$$;

create function public.search_directory(
  p_child_id uuid default null,
  p_type public.provider_type default null,
  p_area_id int default null,
  p_query text default null,
  p_limit int default 20,
  p_offset int default 0
) returns setof jsonb
language plpgsql stable set search_path = '' as $$
declare
  v_types public.provider_type[];
  v_home int;
  v_group public.stage_group;
begin
  -- Guests (anon) can browse but have no profile or children to personalize from.
  if (select auth.uid()) is not null then
    select home_area_id into v_home from public.profiles where id = (select auth.uid());
  end if;

  if p_type is not null then
    v_types := array[p_type];
  elsif p_child_id is not null and (select auth.uid()) is not null then
    select stage_group into v_group from public.child_current_stage where child_id = p_child_id;
    if v_group is not null then
      v_types := public.provider_types_for_stage(v_group);
    end if;
  end if;

  return query
  select to_jsonb(p) || jsonb_build_object(
    'area_en', a.name_en,
    'area_ar', a.name_ar
  )
  from public.providers p
  join public.areas a on a.id = p.area_id
  where p.is_active
    and (v_types is null or p.type = any (v_types))
    and (p_area_id is null or p.area_id = p_area_id)
    and (
      nullif(trim(p_query), '') is null
      or p.name_en ilike '%' || trim(p_query) || '%'
      or p.name_ar ilike '%' || trim(p_query) || '%'
      or p.specialty ilike '%' || trim(p_query) || '%'
      or p.address ilike '%' || trim(p_query) || '%'
    )
  order by (p.area_id is not distinct from v_home) desc, p.name_en
  limit least(greatest(p_limit, 1), 100) offset greatest(p_offset, 0);
end;
$$;

-- ---------- Stage transition job (Block 5) ----------
create function public.run_stage_transitions() returns int
language plpgsql security definer set search_path = '' as $$
declare
  v_row record;
  v_count int := 0;
begin
  for v_row in
    select c.id as child_id, c.mother_id, c.name, c.last_stage_id, s.stage_id, s.name_en, s.name_ar
    from public.children c
    join public.child_current_stage s on s.child_id = c.id
    where s.stage_id is not null and c.last_stage_id is distinct from s.stage_id
  loop
    update public.children set last_stage_id = v_row.stage_id where id = v_row.child_id;
    if v_row.last_stage_id is not null then
      insert into public.notifications (user_id, child_id, stage_id, title_en, title_ar, body_en, body_ar)
      values (
        v_row.mother_id, v_row.child_id, v_row.stage_id,
        v_row.name_en || ' starts today',
        'بدأت مرحلة ' || v_row.name_ar,
        'New tips, articles and products are ready.',
        'نصائح ومقالات ومنتجات جديدة في انتظارك.'
      );
      v_count := v_count + 1;
    end if;
  end loop;
  return v_count;
end;
$$;

-- ---------- Row Level Security ----------
alter table public.areas enable row level security;
alter table public.stages enable row level security;
alter table public.article_categories enable row level security;
alter table public.product_categories enable row level security;
alter table public.profiles enable row level security;
alter table public.children enable row level security;
alter table public.device_tokens enable row level security;
alter table public.notifications enable row level security;
alter table public.articles enable row level security;
alter table public.providers enable row level security;
alter table public.school_details enable row level security;
alter table public.nursery_details enable row level security;
alter table public.products enable row level security;
alter table public.product_stages enable row level security;
alter table public.stores enable row level security;
alter table public.product_offers enable row level security;
alter table public.favorites enable row level security;

-- Profiles: own row (admins all); mothers may only edit the granted columns below.
create policy profiles_select on public.profiles for select to authenticated
  using (id = (select auth.uid()) or (select public.is_admin()));
create policy profiles_update on public.profiles for update to authenticated
  using (id = (select auth.uid()) or (select public.is_admin()))
  with check (id = (select auth.uid()) or (select public.is_admin()));

-- Private rows
create policy children_all on public.children for all to authenticated
  using (mother_id = (select auth.uid()))
  with check (mother_id = (select auth.uid()));
create policy favorites_all on public.favorites for all to authenticated
  using (user_id = (select auth.uid()))
  with check (user_id = (select auth.uid()));
create policy device_tokens_all on public.device_tokens for all to authenticated
  using (user_id = (select auth.uid()))
  with check (user_id = (select auth.uid()));
create policy notifications_select on public.notifications for select to authenticated
  using (user_id = (select auth.uid()));
create policy notifications_update on public.notifications for update to authenticated
  using (user_id = (select auth.uid()))
  with check (user_id = (select auth.uid()));
create policy notifications_delete on public.notifications for delete to authenticated
  using (user_id = (select auth.uid()));

-- Publishable content: read filtered, write admin-only
create policy articles_select on public.articles for select to anon, authenticated
  using (is_published or (select public.is_admin()));
create policy providers_select on public.providers for select to anon, authenticated
  using (is_active or (select public.is_admin()));
create policy products_select on public.products for select to anon, authenticated
  using (is_active or (select public.is_admin()));

create policy articles_insert on public.articles for insert to authenticated with check ((select public.is_admin()));
create policy articles_update on public.articles for update to authenticated using ((select public.is_admin())) with check ((select public.is_admin()));
create policy articles_delete on public.articles for delete to authenticated using ((select public.is_admin()));
create policy providers_insert on public.providers for insert to authenticated with check ((select public.is_admin()));
create policy providers_update on public.providers for update to authenticated using ((select public.is_admin())) with check ((select public.is_admin()));
create policy providers_delete on public.providers for delete to authenticated using ((select public.is_admin()));
create policy products_insert on public.products for insert to authenticated with check ((select public.is_admin()));
create policy products_update on public.products for update to authenticated using ((select public.is_admin())) with check ((select public.is_admin()));
create policy products_delete on public.products for delete to authenticated using ((select public.is_admin()));

-- Public lookups: everyone reads, admins write
do $$
declare t text;
begin
  foreach t in array array[
    'areas', 'stages', 'article_categories', 'product_categories',
    'school_details', 'nursery_details', 'product_stages', 'stores', 'product_offers'
  ] loop
    execute format('create policy %I on public.%I for select to anon, authenticated using (true)', t || '_select', t);
    execute format('create policy %I on public.%I for insert to authenticated with check ((select public.is_admin()))', t || '_insert', t);
    execute format('create policy %I on public.%I for update to authenticated using ((select public.is_admin())) with check ((select public.is_admin()))', t || '_update', t);
    execute format('create policy %I on public.%I for delete to authenticated using ((select public.is_admin()))', t || '_delete', t);
  end loop;
end;
$$;

-- ---------- Grants ----------
revoke all on all tables in schema public from anon, authenticated;
revoke execute on all functions in schema public from public, anon, authenticated;

grant select on public.areas, public.stages, public.article_categories, public.product_categories,
  public.articles, public.providers, public.school_details, public.nursery_details,
  public.products, public.product_stages, public.stores, public.product_offers
  to anon, authenticated;

grant insert, update, delete on public.areas, public.stages, public.article_categories,
  public.product_categories, public.articles, public.providers, public.school_details,
  public.nursery_details, public.products, public.product_stages, public.stores,
  public.product_offers
  to authenticated;

grant select, insert, update, delete on public.children, public.favorites, public.device_tokens to authenticated;
grant select, delete on public.notifications to authenticated;
grant update (read_at) on public.notifications to authenticated;
grant select on public.child_current_stage to authenticated;

-- Column-level: a mother cannot change her role or consent timestamp.
grant select on public.profiles to authenticated;
grant update (full_name, phone, language, home_area_id) on public.profiles to authenticated;

grant usage, select on all sequences in schema public to authenticated;

grant execute on function public.is_admin() to anon, authenticated;
grant execute on function public.timeline_month(public.child_status, date, date) to authenticated;
grant execute on function public.delete_my_account() to authenticated;
grant execute on function public.get_feed(uuid) to authenticated;
grant execute on function public.provider_types_for_stage(public.stage_group) to anon, authenticated;
grant execute on function public.search_directory(uuid, public.provider_type, int, text, int, int) to anon, authenticated;

-- ---------- Storage ----------
insert into storage.buckets (id, name, public)
values ('content-images', 'content-images', true)
on conflict (id) do nothing;

create policy content_images_admin_insert on storage.objects for insert to authenticated
  with check (bucket_id = 'content-images' and (select public.is_admin()));
create policy content_images_admin_update on storage.objects for update to authenticated
  using (bucket_id = 'content-images' and (select public.is_admin()));
create policy content_images_admin_delete on storage.objects for delete to authenticated
  using (bucket_id = 'content-images' and (select public.is_admin()));

-- ---------- Scheduler: 01:00 UTC is early morning in Cairo ----------
create extension if not exists pg_cron;
select cron.schedule('stage-transition', '0 1 * * *', 'select public.run_stage_transitions()');
