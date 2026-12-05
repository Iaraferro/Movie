-- Tabela do diário e as regras de acesso.
-- Rode este arquivo no SQL Editor do Supabase.

create table if not exists public.diario (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references auth.users (id) on delete cascade,
  movie_id bigint not null,
  titulo text not null,
  poster_path text,
  tipo text not null check (tipo in ('assistido', 'nunca')),
  nota numeric,
  comentario text,
  motivo text,
  comentario_publico text,
  data timestamptz not null default now()
);

alter table public.diario add column if not exists motivo text;
alter table public.diario add column if not exists comentario_publico text;

alter table public.diario enable row level security;

drop policy if exists "diario_select" on public.diario;
drop policy if exists "diario_insert" on public.diario;
drop policy if exists "diario_update" on public.diario;
drop policy if exists "diario_delete" on public.diario;

-- Leitura: o próprio diário, mais os registros que têm comentário público.
create policy "diario_select" on public.diario
  for select to authenticated
  using (auth.uid() = user_id or comentario_publico is not null);

-- Escrita: cada um só mexe no que é seu.
create policy "diario_insert" on public.diario
  for insert to authenticated
  with check (auth.uid() = user_id);

create policy "diario_update" on public.diario
  for update to authenticated
  using (auth.uid() = user_id)
  with check (auth.uid() = user_id);

create policy "diario_delete" on public.diario
  for delete to authenticated
  using (auth.uid() = user_id);

grant select, insert, update, delete on public.diario to authenticated;
