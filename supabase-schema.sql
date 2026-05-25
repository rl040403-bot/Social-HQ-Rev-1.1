-- ════════════════════════════════════════════════════════
-- SocialHQ Database Schema
-- Paste this into Supabase Dashboard → SQL Editor → Run
-- ════════════════════════════════════════════════════════

-- USER PROFILES (extends Supabase auth.users)
create table if not exists profiles (
  id uuid primary key references auth.users(id) on delete cascade,
  email text,
  name text,
  company text,
  account_type text default 'business',
  country text,
  state_province text,
  city text,
  plan text default 'trial',
  trial_start timestamptz default now(),
  language text default 'en',
  stripe_customer_id text,
  created_at timestamptz default now()
);

-- CAMPAIGNS
create table if not exists campaigns (
  id uuid primary key default gen_random_uuid(),
  user_id uuid references auth.users(id) on delete cascade not null,
  name text not null,
  goal text,
  pillar text,
  owner text,
  due_date date,
  status text default 'draft',
  channels jsonb default '[]'::jsonb,
  channel_urls jsonb default '{}'::jsonb,
  progress int default 0,
  created_at timestamptz default now()
);

-- POSTS
create table if not exists posts (
  id uuid primary key default gen_random_uuid(),
  user_id uuid references auth.users(id) on delete cascade not null,
  campaign_id uuid references campaigns(id) on delete set null,
  title text not null,
  caption text,
  channels jsonb default '[]'::jsonb,
  channel_urls jsonb default '{}'::jsonb,
  scheduled_for timestamptz,
  status text default 'draft',
  created_at timestamptz default now()
);

-- CAPTURE PAGES
create table if not exists capture_pages (
  id uuid primary key default gen_random_uuid(),
  user_id uuid references auth.users(id) on delete cascade not null,
  name text not null,
  headline text,
  subheadline text,
  cta text,
  campaign text,
  status text default 'draft',
  views int default 0,
  conversions int default 0,
  created_at timestamptz default now()
);

-- LEADS (from capture pages + inbox)
create table if not exists leads (
  id uuid primary key default gen_random_uuid(),
  user_id uuid references auth.users(id) on delete cascade not null,
  name text,
  email text,
  message text,
  source text,
  channel text,
  campaign text,
  read boolean default false,
  created_at timestamptz default now()
);

-- CRM CONTACTS
create table if not exists crm_contacts (
  id uuid primary key default gen_random_uuid(),
  user_id uuid references auth.users(id) on delete cascade not null,
  name text not null,
  company text,
  email text,
  stage text default 'lead',
  score int default 0,
  value text,
  source text,
  campaign text,
  notes text,
  created_at timestamptz default now()
);

-- ROW LEVEL SECURITY (so users only see their own data)
alter table profiles enable row level security;
alter table campaigns enable row level security;
alter table posts enable row level security;
alter table capture_pages enable row level security;
alter table leads enable row level security;
alter table crm_contacts enable row level security;

-- Profiles policies
create policy "Users can view own profile" on profiles for select using (auth.uid() = id);
create policy "Users can update own profile" on profiles for update using (auth.uid() = id);
create policy "Users can insert own profile" on profiles for insert with check (auth.uid() = id);

-- Generic policies for user-owned tables
create policy "Users see own campaigns" on campaigns for all using (auth.uid() = user_id);
create policy "Users see own posts" on posts for all using (auth.uid() = user_id);
create policy "Users see own capture_pages" on capture_pages for all using (auth.uid() = user_id);
create policy "Users see own leads" on leads for all using (auth.uid() = user_id);
create policy "Users see own crm_contacts" on crm_contacts for all using (auth.uid() = user_id);

-- Auto-create profile when user signs up
create or replace function public.handle_new_user()
returns trigger as $$
begin
  insert into public.profiles (id, email, name, company, account_type, country, state_province, city)
  values (
    new.id,
    new.email,
    new.raw_user_meta_data->>'name',
    new.raw_user_meta_data->>'company',
    coalesce(new.raw_user_meta_data->>'account_type', 'business'),
    new.raw_user_meta_data->>'country',
    new.raw_user_meta_data->>'state_province',
    new.raw_user_meta_data->>'city'
  );
  return new;
end;
$$ language plpgsql security definer;

drop trigger if exists on_auth_user_created on auth.users;
create trigger on_auth_user_created
  after insert on auth.users
  for each row execute procedure public.handle_new_user();
