-- TEFL schema: tables, constraints, indexes (ERD v1 + architecture additions)

create type public.child_status as enum ('expected', 'born');
create type public.app_language as enum ('ar', 'en');
create type public.user_role as enum ('mother', 'admin');
create type public.stage_group as enum ('pregnancy', 'infancy', 'early_childhood', 'preschool', 'school');
create type public.provider_type as enum ('obstetrician', 'pediatrician', 'maternity_hospital', 'childrens_hospital', 'nursery', 'school');

create function public.set_updated_at() returns trigger
language plpgsql set search_path = '' as $$
begin
  new.updated_at = now();
  return new;
end;
$$;

-- Lookups
create table public.areas (
  id serial primary key,
  city text not null default 'Cairo',
  name_en text not null,
  name_ar text not null,
  unique (city, name_en)
);

create table public.stages (
  id serial primary key,
  stage_group public.stage_group not null,
  name_en text not null,
  name_ar text not null,
  from_month int not null,
  to_month int not null,
  sort_order int not null,
  check (from_month <= to_month)
);

create table public.article_categories (
  id serial primary key,
  name_en text not null unique,
  name_ar text not null,
  icon text
);

create table public.product_categories (
  id serial primary key,
  name_en text not null unique,
  name_ar text not null,
  icon text
);

-- Users
create table public.profiles (
  id uuid primary key references auth.users (id) on delete cascade,
  full_name text,
  phone text,
  language public.app_language not null default 'ar',
  home_area_id int references public.areas (id) on delete set null,
  role public.user_role not null default 'mother',
  privacy_consent_at timestamptz,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create table public.children (
  id uuid primary key default gen_random_uuid(),
  mother_id uuid not null default auth.uid() references public.profiles (id) on delete cascade,
  name text,
  gender text check (gender in ('male', 'female')),
  status public.child_status not null,
  due_date date,
  birth_date date,
  last_stage_id int references public.stages (id) on delete set null,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  check (
    (status = 'expected' and due_date is not null)
    or (status = 'born' and birth_date is not null)
  )
);

create table public.device_tokens (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null default auth.uid() references public.profiles (id) on delete cascade,
  token text not null unique,
  platform text not null check (platform in ('android', 'ios', 'web')),
  updated_at timestamptz not null default now()
);

-- In-app delivery of stage-change messages until FCM credentials exist.
create table public.notifications (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references public.profiles (id) on delete cascade,
  child_id uuid references public.children (id) on delete cascade,
  stage_id int references public.stages (id) on delete set null,
  title_en text not null,
  title_ar text not null,
  body_en text not null,
  body_ar text not null,
  read_at timestamptz,
  created_at timestamptz not null default now()
);

-- Educational content
create table public.articles (
  id uuid primary key default gen_random_uuid(),
  category_id int not null references public.article_categories (id) on delete restrict,
  stage_id int references public.stages (id) on delete restrict,
  title_en text not null,
  title_ar text not null,
  body_en text not null,
  body_ar text not null,
  cover_image_path text,
  source_reference text,
  source_url text,
  reviewed_by text,
  reviewed_at timestamptz,
  is_published boolean not null default false,
  created_by uuid references public.profiles (id) on delete set null,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

-- Directory
create table public.providers (
  id uuid primary key default gen_random_uuid(),
  type public.provider_type not null,
  name_en text not null,
  name_ar text not null,
  area_id int not null references public.areas (id) on delete restrict,
  address text,
  latitude numeric(9, 6),
  longitude numeric(9, 6),
  location_approximate boolean not null default false,
  phone text,
  website text,
  specialty text,
  fees_min numeric(12, 2) check (fees_min >= 0),
  fees_max numeric(12, 2) check (fees_max >= 0),
  description_en text,
  description_ar text,
  image_path text,
  is_active boolean not null default true,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  check (fees_min is null or fees_max is null or fees_min <= fees_max)
);

create table public.school_details (
  provider_id uuid primary key references public.providers (id) on delete cascade,
  curricula text[] not null default '{}',
  languages text[] not null default '{}',
  educational_stages text[] not null default '{}',
  services text[] not null default '{}',
  activities text[] not null default '{}',
  admission_requirements text,
  min_admission_age_months int
);

create table public.nursery_details (
  provider_id uuid primary key references public.providers (id) on delete cascade,
  min_age_months int,
  max_age_months int,
  working_hours text,
  languages text[] not null default '{}',
  services text[] not null default '{}',
  has_transport boolean
);

-- Product guide
create table public.products (
  id uuid primary key default gen_random_uuid(),
  category_id int not null references public.product_categories (id) on delete restrict,
  name_en text not null,
  name_ar text not null,
  brand text,
  purpose_en text,
  purpose_ar text,
  image_path text,
  is_active boolean not null default true,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create table public.product_stages (
  product_id uuid not null references public.products (id) on delete cascade,
  stage_id int not null references public.stages (id) on delete cascade,
  primary key (product_id, stage_id)
);

create table public.stores (
  id serial primary key,
  name text not null unique,
  area_id int references public.areas (id) on delete set null,
  address text,
  phone text,
  website text,
  is_online boolean not null default true
);

create table public.product_offers (
  id uuid primary key default gen_random_uuid(),
  product_id uuid not null references public.products (id) on delete cascade,
  store_id int not null references public.stores (id) on delete cascade,
  price numeric(10, 2) not null check (price >= 0),
  currency char(3) not null default 'EGP',
  product_url text,
  in_stock boolean not null default true,
  updated_at timestamptz not null default now(),
  unique (product_id, store_id)
);

create table public.favorites (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null default auth.uid() references public.profiles (id) on delete cascade,
  article_id uuid references public.articles (id) on delete cascade,
  provider_id uuid references public.providers (id) on delete cascade,
  product_id uuid references public.products (id) on delete cascade,
  created_at timestamptz not null default now(),
  check (num_nonnulls(article_id, provider_id, product_id) = 1)
);

-- Indexes: every foreign key, plus directory filtering
create index on public.profiles (home_area_id);
create index on public.children (mother_id);
create index on public.children (last_stage_id);
create index on public.device_tokens (user_id);
create index notifications_user_created_idx on public.notifications (user_id, created_at desc);
create index on public.notifications (child_id);
create index on public.notifications (stage_id);
create index on public.articles (category_id);
create index on public.articles (stage_id);
create index on public.articles (created_by);
create index providers_type_area_idx on public.providers (type, area_id);
create index on public.providers (area_id);
create index on public.products (category_id);
create index on public.product_stages (stage_id);
create index on public.stores (area_id);
create index on public.product_offers (store_id);
create unique index favorites_article_uq on public.favorites (user_id, article_id) where article_id is not null;
create unique index favorites_provider_uq on public.favorites (user_id, provider_id) where provider_id is not null;
create unique index favorites_product_uq on public.favorites (user_id, product_id) where product_id is not null;
create index on public.favorites (article_id);
create index on public.favorites (provider_id);
create index on public.favorites (product_id);

-- updated_at triggers
create trigger set_updated_at before update on public.profiles for each row execute function public.set_updated_at();
create trigger set_updated_at before update on public.children for each row execute function public.set_updated_at();
create trigger set_updated_at before update on public.device_tokens for each row execute function public.set_updated_at();
create trigger set_updated_at before update on public.articles for each row execute function public.set_updated_at();
create trigger set_updated_at before update on public.providers for each row execute function public.set_updated_at();
create trigger set_updated_at before update on public.products for each row execute function public.set_updated_at();
create trigger set_updated_at before update on public.product_offers for each row execute function public.set_updated_at();
