-- Migracja: tabela lists + funkcje RPC (limit 200 KB na liste)
create table if not exists public.lists (
  id text primary key check (id ~ '^[a-zA-Z0-9_-]{1,64}$'),
  items jsonb not null default '[]'::jsonb,
  updated_at timestamptz not null default now(),
  constraint lists_max_200kb check (octet_length(items::text) <= 204800)
);

alter table public.lists enable row level security;
revoke all on public.lists from anon, authenticated;

create or replace function public.get_list(p_id text) returns jsonb
language plpgsql security definer set search_path = '' as $$
declare v jsonb;
begin
  insert into public.lists(id) values (p_id) on conflict (id) do nothing;
  select items into v from public.lists where id = p_id;
  return v;
end $$;

create or replace function public.add_item(p_id text, p_what text) returns jsonb
language plpgsql security definer set search_path = '' as $$
declare v jsonb;
begin
  p_what := left(trim(coalesce(p_what,'')), 200);
  if p_what = '' then raise exception 'pusta wartosc'; end if;
  insert into public.lists(id) values (p_id) on conflict (id) do nothing;
  update public.lists
     set items = items || jsonb_build_array(jsonb_build_object('what', p_what, 'who', '')),
         updated_at = now()
   where id = p_id returning items into v;
  return v;
end $$;

create or replace function public.set_who(p_id text, p_what text, p_who text) returns jsonb
language plpgsql security definer set search_path = '' as $$
declare v jsonb;
begin
  update public.lists l
     set items = (select coalesce(jsonb_agg(
            case when e->>'what' = p_what
                 then jsonb_set(e, '{who}', to_jsonb(left(trim(coalesce(p_who,'')), 100)))
                 else e end order by ord), '[]'::jsonb)
          from jsonb_array_elements(l.items) with ordinality t(e, ord)),
         updated_at = now()
   where l.id = p_id returning l.items into v;
  return v;
end $$;

create or replace function public.remove_item(p_id text, p_what text, p_password text) returns jsonb
language plpgsql security definer set search_path = '' as $$
declare v jsonb;
begin
  if encode(sha256(convert_to(coalesce(p_password,''), 'UTF8')), 'hex') <> '63b347973bb99fed9277b33cb4646b205e9a31331acfa574add3d2351f445e43' then
    raise exception 'zle haslo';
  end if;
  update public.lists l
     set items = (select coalesce(jsonb_agg(e order by ord), '[]'::jsonb)
          from jsonb_array_elements(l.items) with ordinality t(e, ord)
          where e->>'what' <> p_what),
         updated_at = now()
   where l.id = p_id returning l.items into v;
  return v;
end $$;

revoke all on function public.get_list(text), public.add_item(text,text),
  public.set_who(text,text,text), public.remove_item(text,text,text) from public;
grant execute on function public.get_list(text), public.add_item(text,text),
  public.set_who(text,text,text), public.remove_item(text,text,text) to anon;
