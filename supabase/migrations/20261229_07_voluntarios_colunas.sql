-- =====================================================================
-- ETAPA 7 — Alinha a tabela voluntarios aos nomes de coluna do sistema
-- =====================================================================
-- A tabela voluntarios do projeto oficial foi criada com outros nomes
-- (nome, formacao, atividades_apoio, horario_turno) e sem algumas colunas
-- que o sistema grava (status, updated_at, criado_por, atualizado_por).
-- Por isso cadastrar um voluntário falhava.
--
-- Este script:
--   1. renomeia as colunas antigas para os nomes usados pelo sistema
--      (só quando a antiga existe e a nova ainda não);
--   2. cria as colunas que faltam;
--   3. converte dias_semana e habilidades para lista (text[]) se forem
--      texto, aceitando "Seg, Qua" ou '["Seg","Qua"]'.
-- Os dados existentes são mantidos. As regras de acesso (RLS) continuam
-- valendo. Pode ser rodado mais de uma vez.
-- Rode no projeto oficial. (A demo já foi criada com os nomes certos.)
-- =====================================================================

create or replace function public._lh_texto_para_lista(valor text)
returns text[] language sql immutable as $$
  select case
    when valor is null or btrim(valor) = '' then null
    when btrim(valor) like '[%' then array(select jsonb_array_elements_text(btrim(valor)::jsonb))
    else regexp_split_to_array(btrim(valor), '\s*[,;]\s*')
  end
$$;

create or replace function public._lh_json_para_lista(valor jsonb)
returns text[] language sql immutable as $$
  select case
    when valor is null then null
    when jsonb_typeof(valor) = 'array' then array(select jsonb_array_elements_text(valor))
    else array[valor #>> '{}']
  end
$$;

do $$
declare
  r record;
  tipo text;
begin
  if to_regclass('public.voluntarios') is null then
    raise notice 'Tabela public.voluntarios não existe; nada a fazer.';
    return;
  end if;

  -- 1) Renomeações
  for r in
    select * from (values
      ('nome', 'nome_completo'),
      ('formacao', 'profissao_formacao'),
      ('atividades_apoio', 'projeto_atividade'),
      ('horario_turno', 'turno_horario')
    ) as t(antiga, nova)
  loop
    if exists (select 1 from information_schema.columns
               where table_schema = 'public' and table_name = 'voluntarios' and column_name = r.antiga)
       and not exists (select 1 from information_schema.columns
               where table_schema = 'public' and table_name = 'voluntarios' and column_name = r.nova) then
      execute format('alter table public.voluntarios rename column %I to %I', r.antiga, r.nova);
      raise notice 'Coluna renomeada: % -> %', r.antiga, r.nova;
    end if;
  end loop;

  -- 2) Colunas que faltam
  alter table public.voluntarios add column if not exists nome_completo text;
  alter table public.voluntarios add column if not exists profissao_formacao text;
  alter table public.voluntarios add column if not exists cpf text;
  alter table public.voluntarios add column if not exists rg text;
  alter table public.voluntarios add column if not exists data_nascimento date;
  alter table public.voluntarios add column if not exists telefone text;
  alter table public.voluntarios add column if not exists celular text;
  alter table public.voluntarios add column if not exists email text;
  alter table public.voluntarios add column if not exists endereco text;
  alter table public.voluntarios add column if not exists projeto_atividade text;
  alter table public.voluntarios add column if not exists dias_semana text[];
  alter table public.voluntarios add column if not exists turno_horario text;
  alter table public.voluntarios add column if not exists data_admissao date;
  alter table public.voluntarios add column if not exists habilidades text[];
  alter table public.voluntarios add column if not exists observacoes text;
  alter table public.voluntarios add column if not exists status text default 'ativo';
  alter table public.voluntarios add column if not exists created_at timestamptz default now();
  alter table public.voluntarios add column if not exists updated_at timestamptz default now();
  alter table public.voluntarios add column if not exists criado_por uuid;
  alter table public.voluntarios add column if not exists atualizado_por uuid;

  update public.voluntarios set status = 'ativo' where status is null;

  -- 3) Listas: dias_semana e habilidades como text[]
  foreach tipo in array array['dias_semana', 'habilidades'] loop
    case (select data_type from information_schema.columns
          where table_schema = 'public' and table_name = 'voluntarios' and column_name = tipo)
      when 'ARRAY' then
        null; -- já é lista
      when 'jsonb' then
        execute format('alter table public.voluntarios alter column %I type text[] using public._lh_json_para_lista(%I)', tipo, tipo);
        raise notice 'Coluna % convertida de jsonb para lista', tipo;
      when 'json' then
        execute format('alter table public.voluntarios alter column %I type text[] using public._lh_json_para_lista(%I::jsonb)', tipo, tipo);
        raise notice 'Coluna % convertida de json para lista', tipo;
      else
        execute format('alter table public.voluntarios alter column %I type text[] using public._lh_texto_para_lista(%I::text)', tipo, tipo);
        raise notice 'Coluna % convertida de texto para lista', tipo;
    end case;
  end loop;
end $$;

drop function if exists public._lh_texto_para_lista(text);
drop function if exists public._lh_json_para_lista(jsonb);

-- Atualiza o cache de colunas da API
notify pgrst, 'reload schema';

-- Conferência:
--   select column_name, data_type from information_schema.columns
--   where table_schema = 'public' and table_name = 'voluntarios' order by ordinal_position;
