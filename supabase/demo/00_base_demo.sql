-- =====================================================================
-- SOMENTE PARA UM PROJETO NOVO — tabelas base (rode PRIMEIRO)
-- =====================================================================
-- As tabelas profiles e assistidos do projeto original foram criadas à mão
-- e nunca tiveram script. Este arquivo cria o mínimo delas num projeto
-- Supabase vazio; os scripts 01 a 06 de supabase/migrations/ completam
-- colunas, funções e regras de acesso.
-- Pode ser rodado mais de uma vez.
-- =====================================================================

-- Equipe: um perfil por usuário do Supabase Auth (cargo e situação)
create table if not exists public.profiles (
  id uuid primary key references auth.users (id) on delete cascade,
  nome text,
  role text not null default 'recepcao' check (role in ('admin', 'servico_social', 'recepcao')),
  cargo text,
  status text not null default 'ativo',
  ativo boolean not null default true,
  mensagem_desativacao text,
  data_desativacao timestamptz,
  avatar_url text,
  created_at timestamptz not null default now(),
  updated_at timestamptz default now()
);

-- Fichas: uma linha por família (pessoa de referência). As demais colunas
-- são criadas pelos scripts 05 e 06.
create table if not exists public.assistidos (
  id uuid primary key default gen_random_uuid(),
  nome_completo text not null,
  created_at timestamptz not null default now()
);

alter table public.profiles enable row level security;
alter table public.assistidos enable row level security;
