-- =============================================================================
-- keep_alive_probe: policy de SELECT para o anon
-- =============================================================================
-- O detector de inatividade do plano free do Supabase não considerou suficiente
-- um SELECT que devolve zero linhas (RLS sem policy) poucas vezes por dia: o dono
-- recebeu o e-mail de aviso de pausa com o keep-alive verde.
--
-- A sonda continua sendo a ÚNICA exceção de acesso do `anon` no schema public:
--   - grant de SELECT (já existia, migration 20261110000000);
--   - policy abaixo, restrita ao role anon, liberando a linha da sonda;
--   - a tabela não guarda dado sensível: uma linha (id = 1) e um timestamp.
--
-- `authenticated` continua sem qualquer privilégio na tabela.

drop policy if exists keep_alive_probe_anon_select on public.keep_alive_probe;

create policy keep_alive_probe_anon_select
  on public.keep_alive_probe
  for select
  to anon
  using (true);

comment on table public.keep_alive_probe is
  'Sonda de atividade do keep-alive. anon tem SELECT com policy (uma linha, sem dado sensível); authenticated sem privilégio.';

notify pgrst, 'reload schema';
