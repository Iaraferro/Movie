# CineMovie

Projeto desenvolvido para a disciplina de Programação para Dispositivos Móveis I.

O aplicativo é um diário de filmes. O usuário entra com a conta Google, busca títulos pela API do The Movie Database (TMDB) e registra o que assistiu, com nota e comentário, ou monta a lista de filmes que decidiu nunca assistir, sempre com o motivo. Ao registrar um filme assistido, ele ainda pode deixar um comentário público, que aparece para todas as pessoas logadas no app.

## Integrantes

- Di Matheus
- Kaylane
- Higor Valuar
- Iara Martins

## Tecnologias e Arquitetura

- **Flutter**: Interface e desenvolvimento mobile/web.
- **Provider**: Gerenciamento de estado.
- **MVVM**: O código está estruturado em `models`, `services`, `repositories`, `viewmodels` e `views`. Nenhuma tela chama `http` ou o Supabase diretamente: a View conversa com a ViewModel, que conversa com o Repository, que conversa com o Service.
- **TMDB API**: Consumo de API REST para a busca de filmes em português.
- **Supabase**: Autenticação com conta Google e banco de dados do diário, com Row Level Security ligado.

## Telas

O aplicativo tem seis telas, com navegação entre elas:

| Tela | O que faz |
| --- | --- |
| Entrada | Apresenta o app e faz o login com a conta Google. |
| Início | Lista os filmes do TMDB por categoria, com destaque e grade. |
| Busca | Procura filmes pelo nome, com validação do campo. |
| Detalhes | Mostra sinopse e nota, e leva ao formulário do diário. |
| Meu diário | Lista os registros do usuário em duas abas, com edição e exclusão. |
| O que estão dizendo | Reúne os comentários públicos de todos os usuários logados. |

### Prints

| Entrada | Início |
| --- | --- |
| ![Tela de entrada](prints/01-login.jpg) | ![Tela inicial](prints/02-home.jpg) |

| Busca | Detalhes |
| --- | --- |
| ![Tela de busca](prints/03-busca.jpg) | ![Tela de detalhes](prints/04-detalhes.jpg) |

| Novo registro | Lista de nunca assistir |
| --- | --- |
| ![Formulário do diário](prints/05-formulario.jpg) | ![Formulário de nunca assistir](prints/06-nunca.jpg) |

<!-- Depois de entrar com a conta Google, salve os prints como
prints/07-diario.jpg e prints/08-comentarios.jpg e apague estas duas linhas
de comentário para a tabela abaixo aparecer.

| Meu diário | O que estão dizendo |
| --- | --- |
| ![Tela do diário](prints/07-diario.jpg) | ![Tela de comentários](prints/08-comentarios.jpg) |
-->

## Funcionalidades

- Login e logout com a conta Google, pelo Supabase. Sem login, o aplicativo não abre.
- Lista de filmes do TMDB em quatro categorias: populares, mais bem avaliados, em cartaz e em breve.
- Busca de filmes por nome, com validação do formulário.
- Diário com as quatro operações: cadastrar, listar, editar e excluir.
- Dois tipos de registro: **assistido**, com nota de 0 a 10 e comentário, e **nunca assistir**, que exige o motivo da escolha.
- Comentário público opcional nos filmes assistidos, compartilhado entre todas as pessoas logadas.
- Filtros aplicados na consulta ao Supabase: por tipo de registro (as abas do diário) e ordenação por data, nota ou título.
- Todas as telas que dependem de rede tratam os quatro estados: carregando, sucesso, vazio e erro.

## Banco de dados

A tabela `diario` guarda os registros. O script completo, com as colunas e as políticas de acesso, está em [`supabase/schema.sql`](supabase/schema.sql). Para preparar o banco, abra o **SQL Editor** no painel do Supabase e rode esse arquivo.

A tabela tem Row Level Security ligado, e as políticas valem apenas para usuários autenticados:

- **Leitura**: cada pessoa vê o próprio diário, mais os registros que têm comentário público.
- **Escrita**: cadastrar, editar e excluir só funcionam nos registros da própria pessoa.

A URL e a chave do Supabase não ficam no repositório: elas são lidas do arquivo `.env`, que está no `.gitignore`.

## Como executar o projeto

1. Clone este repositório:

   ```bash
   git clone https://github.com/Iaraferro/Movie.git
   ```

2. Crie um arquivo `.env` na raiz do projeto (no mesmo nível do `pubspec.yaml`) com a chave do TMDB e os dados do Supabase. Para a chave do TMDB, crie uma conta no site do [TMDB](https://www.themoviedb.org/); a URL e a chave publicável do Supabase ficam em **Project Settings > API**:

   ```env
   TMDB_API_KEY=sua_chave_aqui
   SUPABASE_URL=https://seu_projeto.supabase.co
   SUPABASE_PUBLISHABLE_KEY=sua_chave_publicavel_aqui
   ```

3. Prepare o banco rodando o arquivo `supabase/schema.sql` no SQL Editor do Supabase.

4. No painel do Supabase, em **Authentication > Providers**, habilite o provedor Google. Em **Authentication > URL Configuration**, adicione o endereço em que o app vai rodar na lista de *Redirect URLs*.

5. Instale as dependências:

   ```bash
   flutter pub get
   ```

6. Execute o aplicativo:

   ```bash
   flutter run -d chrome
   ```

## Status do Projeto

- [x] Estrutura base e MVVM
- [x] Consumo da API do TMDB
- [x] Telas de navegação e busca
- [x] Autenticação com Google (Supabase)
- [x] CRUD do diário de filmes (Supabase)
- [x] Segurança do banco com Row Level Security
- [x] Filtros na consulta ao Supabase
