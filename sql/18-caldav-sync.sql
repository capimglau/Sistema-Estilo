-- Estrutura de apoio à sincronização bidirecional CalDAV do AutoGest Pro.
-- Esta migration NÃO armazena senha/token CalDAV e NÃO executa chamadas HTTP.
-- As credenciais devem ficar nos Supabase Edge Function Secrets.
-- Acesso às tabelas abaixo: somente servidor (service_role); sem políticas para anon/authenticated.

begin;

create table if not exists public.caldav_sync_state (
  id uuid primary key default gen_random_uuid(),
  provider text not null default 'caldav.lt',
  account_username text not null,
  calendar_url text not null,
  sync_token text,
  ctag text,
  last_synced_at timestamptz,
  last_sync_status text not null default 'pending'
    check (last_sync_status in ('pending', 'running', 'success', 'error')),
  last_sync_error text,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  constraint caldav_sync_state_account_unique unique (provider, account_username, calendar_url)
);

create table if not exists public.caldav_sync_items (
  id uuid primary key default gen_random_uuid(),
  state_id uuid not null references public.caldav_sync_state(id) on delete cascade,
  local_table text not null default 'lembretes',
  local_id text,
  caldav_uid text not null,
  caldav_href text,
  etag text,
  direction text not null default 'both'
    check (direction in ('to_caldav', 'from_caldav', 'both')),
  local_updated_at timestamptz,
  remote_updated_at timestamptz,
  last_synced_at timestamptz,
  deleted_at timestamptz,
  metadata jsonb not null default '{}'::jsonb,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  constraint caldav_sync_items_uid_unique unique (state_id, caldav_uid)
);

create unique index if not exists caldav_sync_items_local_unique
  on public.caldav_sync_items (state_id, local_table, local_id)
  where local_id is not null and deleted_at is null;

create index if not exists caldav_sync_items_href_idx
  on public.caldav_sync_items (state_id, caldav_href);

create index if not exists caldav_sync_items_pending_idx
  on public.caldav_sync_items (state_id, updated_at)
  where deleted_at is null;

create or replace function public.caldav_set_updated_at()
returns trigger
language plpgsql
set search_path = public
as $$
begin
  new.updated_at = now();
  return new;
end;
$$;

drop trigger if exists caldav_sync_state_updated_at on public.caldav_sync_state;
create trigger caldav_sync_state_updated_at
before update on public.caldav_sync_state
for each row execute function public.caldav_set_updated_at();

drop trigger if exists caldav_sync_items_updated_at on public.caldav_sync_items;
create trigger caldav_sync_items_updated_at
before update on public.caldav_sync_items
for each row execute function public.caldav_set_updated_at();

alter table public.caldav_sync_state enable row level security;
alter table public.caldav_sync_items enable row level security;

comment on table public.caldav_sync_state is
  'Estado e cursor de sincronização da conta CalDAV do AutoGest Pro. Não contém credenciais.';
comment on table public.caldav_sync_items is
  'Mapeamento idempotente entre eventos locais e recursos CalDAV, incluindo ETag e tombstones.';
comment on column public.caldav_sync_items.metadata is
  'Metadados técnicos da sincronização; não armazenar tokens, senhas ou dados secretos.';
comment on column public.caldav_sync_items.deleted_at is
  'Tombstone para propagar exclusões entre Supabase e CalDAV sem recriar eventos.';

commit;
