-- 1) Tabla de puntos de seguimiento
create table if not exists public.puntos (
  id            integer primary key,
  titulo        text not null,
  responsables  text default '',
  pregunta      text not null,
  respuesta     text default '',
  accion        text default '',
  hecho         boolean default false,
  updated_at    timestamptz default now(),
  updated_by    text
);

-- 2) Lista blanca de personas del equipo que pueden entrar
create table if not exists public.miembros (
  email text primary key
);

-- 3) Marca de fecha y autor en cada cambio
create or replace function public.tg_puntos_audit() returns trigger
language plpgsql security definer set search_path = public as $$
begin
  new.updated_at := now();
  new.updated_by := coalesce(auth.jwt() ->> 'email', new.updated_by);
  return new;
end $$;
drop trigger if exists puntos_audit on public.puntos;
create trigger puntos_audit before insert or update on public.puntos
for each row execute function public.tg_puntos_audit();

-- 4) Seguridad (RLS): solo usuarios autenticados cuyo email esté en "miembros"
create or replace function public.es_miembro() returns boolean
language sql stable security definer set search_path = public as $$
  select exists (select 1 from public.miembros where lower(email) = lower(auth.jwt() ->> 'email'));
$$;

alter table public.puntos   enable row level security;
alter table public.miembros enable row level security;

drop policy if exists "leer puntos" on public.puntos;
drop policy if exists "crear puntos" on public.puntos;
drop policy if exists "editar puntos" on public.puntos;
create policy "leer puntos"   on public.puntos for select to authenticated using (public.es_miembro());
create policy "crear puntos"  on public.puntos for insert to authenticated with check (public.es_miembro());
create policy "editar puntos" on public.puntos for update to authenticated using (public.es_miembro()) with check (public.es_miembro());
-- (sin política de DELETE: nadie puede borrar puntos desde la web)

-- 5) Tiempo real: emitir cambios de la tabla a todos los navegadores conectados
do $$ begin
  alter publication supabase_realtime add table public.puntos;
exception when duplicate_object then null; end $$;

-- 6) Alta del equipo (edita los correos)
insert into public.miembros (email) values
  ('gorka.morales@stratesys-ts.com')
on conflict do nothing;
