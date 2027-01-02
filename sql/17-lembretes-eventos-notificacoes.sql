-- Campos para eventos e lembretes criados pela Estilo Agenda.
-- Idempotente: preserva os lembretes já existentes.
alter table public.lembretes add column if not exists tipo text not null default 'lembrete';
alter table public.lembretes add column if not exists hora time;
alter table public.lembretes add column if not exists duracao_minutos integer;
alter table public.lembretes add column if not exists categoria text;
alter table public.lembretes add column if not exists descricao text;
alter table public.lembretes add column if not exists notificacao_minutos integer;
alter table public.lembretes add column if not exists notificacao_em timestamptz;

comment on column public.lembretes.tipo is 'evento ou lembrete';
comment on column public.lembretes.notificacao_minutos is 'Minutos antes do início; zero significa no horário.';
comment on column public.lembretes.notificacao_em is 'Data e hora absoluta para notificação personalizada.';
