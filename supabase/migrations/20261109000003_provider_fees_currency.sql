-- Schools publish fees in USD or GBP; fees_min/fees_max are read with this currency.
alter table public.providers add column fees_currency char(3) not null default 'EGP';
