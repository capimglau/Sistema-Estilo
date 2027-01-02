-- Assinatura privada do calendário Apple do Sistema Estilo.
-- Execute este arquivo no SQL Editor do projeto Supabase.
-- Depois execute SEPARADAMENTE a consulta de emissão de token abaixo.
-- Guarde o token retornado: ele não é armazenado em texto puro e não pode ser recuperado.

create extension if not exists pgcrypto;

create table if not exists public.calendar_subscriptions (
  id uuid primary key default gen_random_uuid(),
  token_hash text not null unique,
  active boolean not null default true,
  created_at timestamptz not null default now(),
  revoked_at timestamptz
);

alter table public.calendar_subscriptions enable row level security;
revoke all on public.calendar_subscriptions from anon, authenticated;

comment on table public.calendar_subscriptions is
  'Tokens privados para assinatura iCalendar do Sistema Estilo. Nunca armazenar o token em texto puro.';

-- EMISSÃO DO TOKEN (execute uma única vez depois de criar a tabela):
-- O resultado contém o token privado. Copie-o imediatamente.
--
-- with issued as (
--   select encode(gen_random_bytes(32), 'hex') as token
-- ),
-- stored as (
--   insert into public.calendar_subscriptions (token_hash)
--   select encode(digest(token, 'sha256'), 'hex') from issued
--   returning id
-- )
-- select issued.token, stored.id as subscription_id
-- from issued cross join stored;

-- REVOGAR UMA ASSINATURA:
-- update public.calendar_subscriptions set active = false, revoked_at = now()
-- where id = 'COLE_AQUI_O_SUBSCRIPTION_ID';
