-- TYMCZASOWA tabela do testu synchronizacji, do usuniecia kolejna migracja
create table if not exists public.tmp_sync_test (id int primary key);
alter table public.tmp_sync_test enable row level security;
revoke all on public.tmp_sync_test from anon, authenticated;
