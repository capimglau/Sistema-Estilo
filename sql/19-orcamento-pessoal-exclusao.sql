-- Suporte a exclusão lógica e sincronização de lançamentos do Orçamento Pessoal.
-- Idempotente: preserva os registros existentes.
begin;

alter table public.orcamento_pessoal
  add column if not exists updated_at timestamptz not null default now(),
  add column if not exists deleted_at timestamptz;

create index if not exists orcamento_pessoal_deleted_at_idx
  on public.orcamento_pessoal (deleted_at);
create index if not exists orcamento_pessoal_updated_at_idx
  on public.orcamento_pessoal (updated_at desc);

-- Mantém updated_at atualizado quando a função padrão do sistema existe.
do $do$
begin
  if to_regprocedure('public.ag_touch_updated_at()') is not null then
    execute 'drop trigger if exists ag_touch_orcamento_pessoal on public.orcamento_pessoal';
    execute 'create trigger ag_touch_orcamento_pessoal before update on public.orcamento_pessoal for each row execute function public.ag_touch_updated_at()';
  end if;
end
$do$;

commit;
