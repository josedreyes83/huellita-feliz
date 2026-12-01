-- APLICADA el 2026-11-30 (con ALTER POLICY en vez de DROP). Se conserva como referencia del esquema.
-- 1) Administradores por correo  2) Historial de estados  3) Bucket de fotos  4) RPC crear_solicitud

create table if not exists public.admins (
  email text primary key,
  nombre text,
  created_at timestamptz not null default now()
);
alter table public.admins enable row level security;

create or replace function public.is_admin() returns boolean language sql stable security definer set search_path = public as $$
  select exists (select 1 from public.admins where lower(email) = lower(coalesce(auth.jwt() ->> 'email', '')));
$$;
grant execute on function public.is_admin() to anon, authenticated;

drop policy if exists "admins ven admins" on public.admins;
drop policy if exists "admins gestionan admins" on public.admins;
create policy "admins ven admins" on public.admins for select to authenticated using (public.is_admin());
create policy "admins gestionan admins" on public.admins for all to authenticated using (public.is_admin()) with check (public.is_admin());

insert into public.admins (email, nombre) values ('blackjoi@gmail.com', 'José David Reyes') on conflict do nothing;

-- Políticas de gestión: solo administradores
drop policy if exists "admin animales" on public.animales;
drop policy if exists "admin zonas" on public.zonas;
drop policy if exists "admin barrios" on public.barrios_bloqueados;
drop policy if exists "admin config" on public.config;
drop policy if exists "admin solicitudes" on public.solicitudes;
drop policy if exists "admin solicitudes upd" on public.solicitudes;
drop policy if exists "admin solicitudes del" on public.solicitudes;
create policy "admin animales" on public.animales for all to authenticated using (public.is_admin()) with check (public.is_admin());
create policy "admin zonas" on public.zonas for all to authenticated using (public.is_admin()) with check (public.is_admin());
create policy "admin barrios" on public.barrios_bloqueados for all to authenticated using (public.is_admin()) with check (public.is_admin());
create policy "admin config" on public.config for all to authenticated using (public.is_admin()) with check (public.is_admin());
create policy "admin solicitudes" on public.solicitudes for select to authenticated using (public.is_admin());
create policy "admin solicitudes upd" on public.solicitudes for update to authenticated using (public.is_admin()) with check (public.is_admin());
create policy "admin solicitudes del" on public.solicitudes for delete to authenticated using (public.is_admin());

-- Historial de cambios de estado
create table if not exists public.solicitudes_historial (
  id bigserial primary key,
  solicitud_id uuid references public.solicitudes(id) on delete cascade,
  estado_anterior text, estado_nuevo text, por text, created_at timestamptz not null default now()
);
alter table public.solicitudes_historial enable row level security;
drop policy if exists "admin historial" on public.solicitudes_historial;
create policy "admin historial" on public.solicitudes_historial for all to authenticated using (public.is_admin()) with check (public.is_admin());
create or replace function public.registrar_cambio_estado() returns trigger language plpgsql security definer as $$
begin
  if new.estado is distinct from old.estado then
    insert into public.solicitudes_historial (solicitud_id, estado_anterior, estado_nuevo, por)
    values (new.id, old.estado, new.estado, coalesce(auth.jwt() ->> 'email', new.atendido_por));
  end if;
  return new;
end $$;
drop trigger if exists solicitudes_historial_trg on public.solicitudes;
create trigger solicitudes_historial_trg after update on public.solicitudes for each row execute function public.registrar_cambio_estado();

-- Crear solicitud desde el sitio y devolver el radicado (el público no puede leer la tabla)
create or replace function public.crear_solicitud(datos jsonb) returns int language plpgsql security definer set search_path = public as $$
declare rad int;
begin
  if coalesce((datos->>'habeas')::boolean, false) is not true then raise exception 'Se requiere autorización de datos'; end if;
  insert into public.solicitudes (animal_id, animal_nombre, localidad, barrio, direccion, upz, upz_nombre, zona_estado, lat, lng,
    vivienda, horas_solo, otros_animales, arriendo, motivo, nombre, telefono, habeas, origen)
  values (
    nullif(datos->>'animal_id',''), datos->>'animal_nombre', datos->>'localidad', datos->>'barrio', datos->>'direccion',
    nullif(datos->>'upz','')::int, datos->>'upz_nombre', nullif(datos->>'zona_estado',''),
    nullif(datos->>'lat','')::double precision, nullif(datos->>'lng','')::double precision,
    datos->>'vivienda', datos->>'horas_solo', datos->>'otros_animales', datos->>'arriendo', datos->>'motivo',
    datos->>'nombre', datos->>'telefono', true, coalesce(datos->>'origen','web'))
  returning radicado into rad;
  return rad;
end $$;
grant execute on function public.crear_solicitud(jsonb) to anon, authenticated;

-- Bucket público de fotos
insert into storage.buckets (id, name, public, file_size_limit, allowed_mime_types)
values ('fotos', 'fotos', true, 5242880, '{image/jpeg,image/png,image/webp,video/mp4}')
on conflict (id) do nothing;
drop policy if exists "fotos publicas" on storage.objects;
drop policy if exists "admins suben fotos" on storage.objects;
drop policy if exists "admins actualizan fotos" on storage.objects;
drop policy if exists "admins borran fotos" on storage.objects;
create policy "fotos publicas" on storage.objects for select to anon, authenticated using (bucket_id = 'fotos');
create policy "admins suben fotos" on storage.objects for insert to authenticated with check (bucket_id = 'fotos' and public.is_admin());
create policy "admins actualizan fotos" on storage.objects for update to authenticated using (bucket_id = 'fotos' and public.is_admin());
create policy "admins borran fotos" on storage.objects for delete to authenticated using (bucket_id = 'fotos' and public.is_admin());

-- Limpieza de la prueba
delete from public.solicitudes where nombre like 'PRUEBA Claude%';
