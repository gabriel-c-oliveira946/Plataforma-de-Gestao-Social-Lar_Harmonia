# Recriar a demo num projeto Supabase novo

Use este guia para mover a demonstração (portfólio) para outra conta ou projeto Supabase.

Como a demo só tem **dados fictícios**, não é preciso copiar o banco antigo: tudo é recriado pelos scripts do repositório. O projeto antigo pode continuar pausado ou ser apagado depois.

Tempo estimado: 20 a 30 minutos.

## 1. Criar o projeto no Supabase
1. Na conta de destino, crie um projeto novo, de preferência na região São Paulo (`sa-east-1`). Guarde a senha do banco num lugar seguro.
2. Quando o projeto estiver pronto, abra **Project Settings → API** e anote:
   - **Project URL** (ex.: `https://xxxx.supabase.co`);
   - a chave **anon / public** (ou **publishable**). Ela vai no site e é pública por natureza.

   A chave `service_role` (ou secret) **nunca** vai para o site.

## 2. Rodar os scripts (SQL Editor)
Cada arquivo numa **query nova**, colando o arquivo **inteiro**, nesta ordem:

| # | Arquivo | O que faz |
| --- | --- | --- |
| 1 | `supabase/demo/00_base_demo.sql` | Cria as tabelas `profiles` e `assistidos` |
| 2 | `supabase/migrations/20261112_01_funcao_papel_atual.sql` | Função de cargo |
| 3 | `supabase/migrations/20261112_02_politicas_rls.sql` | Regras de acesso. Avisa que a tabela de voluntários não existe ainda; é esperado |
| 4 | `supabase/migrations/20261112_03_resolver_login.sql` | Login por nome de usuário |
| 5 | `supabase/migrations/20261113_05_sexo_programas.sql` | Campos do Quadro Resumo |
| 6 | `supabase/migrations/20261113_06_colunas_assistidos.sql` | Demais colunas das fichas |
| 7 | `supabase/demo/voluntarios_demo.sql` | Tabela de voluntários, com regras de acesso e 4 voluntários fictícios |
| 8 | `supabase/demo/assistidos_demo.sql` | 5 fichas fictícias, com família, sexo e programas |

Os scripts `04` e `07` de `migrations/` **não** são necessários num projeto novo: a tabela de voluntários já nasce no formato certo.

## 3. Criar o usuário visitante
1. Em **Authentication → Users → Add user → Create new user**:
   - e-mail `visitante@larharmonia.org`;
   - a senha que está no README;
   - **marque "Auto Confirm User"**.
2. No SQL Editor, rode `supabase/demo/visitante_demo.sql`. A conferência no fim deve mostrar uma linha com `role = admin`.
3. Ainda no SQL Editor, rode `supabase/demo/protecao_demo.sql`. Ele protege o visitante e agenda o reset diário dos dados fictícios.
   - Se o trecho do agendamento der erro, ative **Database → Extensions → pg_cron** e rode de novo só as duas últimas linhas do arquivo.

## 4. Configurações de autenticação
- **Authentication → Sign In / Providers → Allow new users to sign up: desligado.** Na demo, contas novas não devem ser criadas por fora.
- **Authentication → URL Configuration → Site URL:** o endereço da demo na Vercel.

## 5. (Opcional) Cadastro de membros na demo
A tela de equipe usa a Edge Function `criar-membro`. Para ela funcionar na demo:
1. Vá em **Edge Functions → Deploy a new function → Via Editor**, com o nome exato `criar-membro`.
2. Cole o conteúdo de `supabase/functions/criar-membro/index.ts` e deixe **Verify JWT ligado**.

Como o visitante é admin, qualquer pessoa que visitar a demo poderá criar contas nela. Essas contas só acessam dados fictícios. Sem a função, a tela mostra "função não publicada" e o resto da demo funciona normalmente.

## 6. Apontar o site da demo para o projeto novo (Vercel)
1. No projeto `lar-harmonia-demo` da Vercel, vá em **Settings → Environment Variables** e troque:
   - `VITE_SUPABASE_URL` → a Project URL nova;
   - `VITE_SUPABASE_ANON_KEY` → a chave anon/publishable nova.
2. **Faça um novo deploy** (Deployments → último deploy → Redeploy). O Vite grava essas variáveis no momento do build, então sem um deploy novo o site continua apontando para o projeto antigo.
3. Teste o login com o usuário `visitante`, abra uma ficha e o Quadro Resumo.

## 7. Evitar que a demo pause de novo
No plano gratuito, o Supabase pausa projetos que ficam **cerca de uma semana sem uso**. Foi o que aconteceu com a demo antiga. Quem visita pelo portfólio pode encontrá-la pausada de novo. Opções:
- entrar na demo de vez em quando;
- ou criar um "ping" automático periódico, por exemplo um workflow agendado do GitHub Actions que faça uma consulta leve à API a cada poucos dias. Confira se isso está de acordo com os termos atuais do Supabase.

Confira também o limite de projetos ativos do plano gratuito na conta de destino: se já houver dois ativos, o Supabase não deixa criar outro.
