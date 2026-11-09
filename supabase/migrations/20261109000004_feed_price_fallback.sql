-- Feed products show the lowest in-stock price, or the lowest listed price when none are in stock.
create or replace function public.get_feed(p_child_id uuid) returns jsonb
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
      select coalesce(min(po.price) filter (where po.in_stock), min(po.price)) as min_price,
             min(po.currency) as currency
      from public.product_offers po
      where po.product_id = p.id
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
