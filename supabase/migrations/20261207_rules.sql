create table if not exists public.crown_rules (
 id integer primary key check (id=1),
 content text not null default '' check (char_length(content)<=20000)
);
insert into public.crown_rules(id) values(1) on conflict do nothing;
alter table public.crown_rules enable row level security;
revoke all on public.crown_rules from anon, authenticated;
grant select on public.crown_rules to authenticated;
drop policy if exists crown_rules_read on public.crown_rules;
create policy crown_rules_read on public.crown_rules for select to authenticated using (true);
create or replace function public.crown_save_rules(p_content text)
returns void language plpgsql security definer set search_path=''
as $$
begin
 if auth.uid() is null or not public.crown_is_admin() then
  raise exception 'Somente administradores.';
 end if;
 update public.crown_rules set content=p_content where id=1;
end;
$$;
revoke all on function public.crown_save_rules(text) from public, anon;
grant execute on function public.crown_save_rules(text) to authenticated;