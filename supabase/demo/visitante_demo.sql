-- =====================================================================
-- SOMENTE PARA O PROJETO DEMO — perfil do usuário público "visitante"
-- =====================================================================
-- Antes, crie o usuário em Authentication > Users > Add user:
--   e-mail visitante@larharmonia.org, a senha do README,
--   com "Auto Confirm User" marcado.
-- Este script dá a ele o cargo de Diretoria (admin), para mostrar todas
-- as funções; protecao_demo.sql impede que ele seja desativado ou
-- rebaixado por quem visitar a demo.
-- =====================================================================

insert into public.profiles (id, nome, role, cargo, status, ativo)
select id, 'Visitante', 'admin', 'Admin', 'ativo', true
from auth.users
where lower(email) = 'visitante@larharmonia.org'
on conflict (id) do update
  set nome = excluded.nome, role = 'admin', cargo = 'Admin', status = 'ativo', ativo = true;

-- Conferência: deve mostrar uma linha com role = admin
select p.id, u.email, p.role, p.status
from public.profiles p join auth.users u on u.id = p.id
where lower(u.email) = 'visitante@larharmonia.org';
