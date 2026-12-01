create table if not exists public.fixed_term_deposits (
 id uuid primary key default gen_random_uuid(), user_id uuid not null references auth.users(id) on delete cascade,
 name text not null check (char_length(name) between 1 and 100), bank_name text not null check (char_length(bank_name) between 1 and 100),
 source_bank_account_id uuid not null references public.bank_accounts(id) on delete restrict,
 principal_eur numeric(14,2) not null check (principal_eur > 0), tae_percent numeric(7,4) not null check (tae_percent >= 0 and tae_percent <= 100),
 tin_percent numeric(7,4) check (tin_percent is null or (tin_percent >= 0 and tin_percent <= 100)),
 start_date date not null, term_months integer not null check (term_months between 1 and 120), maturity_date date not null,
 status text not null default 'active' check (status in ('active','matured','cancelled')),
 net_interest_eur numeric(14,2) not null default 0 check (net_interest_eur >= 0), notes text check (notes is null or char_length(notes) <= 500),
 created_at timestamptz not null default now(), updated_at timestamptz not null default now(), check (maturity_date > start_date)
);
create index if not exists fixed_term_deposits_user_status_idx on public.fixed_term_deposits(user_id,status);
alter table public.fixed_term_deposits enable row level security;
drop policy if exists "Users manage their own fixed term deposits" on public.fixed_term_deposits;
create policy "Users manage their own fixed term deposits" on public.fixed_term_deposits for all to authenticated using ((select auth.uid())=user_id) with check ((select auth.uid())=user_id);
grant select,insert,update,delete on public.fixed_term_deposits to authenticated;
alter table public.wealth_snapshots add column if not exists deposit_total_eur numeric(14,2) not null default 0;
