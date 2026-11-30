-- RZ Pro Examen v3.5: cada envío crea un enlace nuevo y reemplaza el anterior
-- del mismo grupo/etapa. Ejecutar en Supabase ANTES de publicar v3.5.

alter table public.resultados
  add column if not exists enlace_token uuid;

create table if not exists public.enlaces_examen (
  token uuid primary key default gen_random_uuid(),
  codigo_grupo text not null references public.grupos(codigo) on update cascade on delete cascade,
  examen text not null check (examen in ('etapa1', 'etapa2')),
  activo boolean not null default true,
  creado_en timestamptz not null default now()
);

alter table public.enlaces_examen enable row level security;

create unique index if not exists enlaces_examen_unico_activo
  on public.enlaces_examen (codigo_grupo, examen)
  where activo;

create unique index if not exists resultados_unicos_por_enlace
  on public.resultados (lower(btrim(nombre)), examen, grupo, enlace_token)
  where enlace_token is not null;

drop function if exists public.crear_enlace_examen(text, text);
create function public.crear_enlace_examen(
  p_codigo text,
  p_examen text
)
returns table (token uuid)
language plpgsql
security definer
set search_path = public
as $$
declare
  v_token uuid;
begin
  if p_examen not in ('etapa1', 'etapa2')
     or not exists (select 1 from public.grupos where codigo = upper(p_codigo)) then
    raise exception using errcode = '22023', message = 'Grupo o examen no válido';
  end if;

  -- La nueva emisión reemplaza el enlace anterior de ese grupo y etapa.
  update public.enlaces_examen
  set activo = false
  where codigo_grupo = upper(p_codigo)
    and examen = p_examen
    and activo;

  insert into public.enlaces_examen (codigo_grupo, examen)
  values (upper(p_codigo), p_examen)
  returning enlaces_examen.token into v_token;

  return query select v_token;
end;
$$;

revoke all on function public.crear_enlace_examen(text, text) from public;
grant execute on function public.crear_enlace_examen(text, text) to anon, authenticated;

drop function if exists public.validar_enlace_examen(uuid, text, text);
create function public.validar_enlace_examen(
  p_token uuid,
  p_codigo text,
  p_examen text
)
returns table (nombre_grupo text)
language sql
security definer
set search_path = public
as $$
  select g.nombre
  from public.enlaces_examen e
  join public.grupos g on g.codigo = e.codigo_grupo
  where e.token = p_token
    and e.codigo_grupo = upper(p_codigo)
    and e.examen = p_examen
    and e.activo;
$$;

revoke all on function public.validar_enlace_examen(uuid, text, text) from public;
grant execute on function public.validar_enlace_examen(uuid, text, text) to anon, authenticated;

-- Elimina la versión anterior, que no llevaba token de enlace.
drop function if exists public.guardar_resultado(text, text, integer[], text, text, text);
drop function if exists public.guardar_resultado(text, text, integer[], text, text, text, uuid);

create function public.guardar_resultado(
  p_nombre text,
  p_examen text,
  p_respuestas integer[],
  p_abierta text default null,
  p_grupo text default null,
  p_codigo text default null,
  p_enlace_token uuid default null
)
returns table (nota integer, total integer, pct integer)
language plpgsql
security definer
set search_path = public
as $$
declare
  v_nota integer := 0;
  v_total integer;
  v_pct integer;
begin
  if p_examen not in ('etapa1', 'etapa2') then
    raise exception using errcode = '22023', message = 'Examen no válido';
  end if;

  if p_grupo is null or p_codigo is null or p_enlace_token is null or not exists (
    select 1
    from public.enlaces_examen e
    join public.grupos g on g.codigo = e.codigo_grupo
    where e.token = p_enlace_token
      and e.codigo_grupo = upper(p_codigo)
      and e.examen = p_examen
      and e.activo
      and g.nombre = p_grupo
  ) then
    raise exception using errcode = '22023', message = 'El enlace fue reemplazado o no es válido';
  end if;

  select count(*) into v_total
  from public.claves
  where examen = p_examen;

  if v_total = 0 then
    raise exception using errcode = '22023', message = 'No hay clave configurada para este examen';
  end if;

  select count(*) into v_nota
  from public.claves c
  where c.examen = p_examen
    and c.correcta = p_respuestas[c.num];

  v_pct := round((v_nota::numeric / v_total) * 100);

  insert into public.resultados
    (nombre, examen, nota, total, pct, respuesta_abierta, grupo, enlace_token)
  values
    (p_nombre, p_examen, v_nota, v_total, v_pct, p_abierta, p_grupo, p_enlace_token);

  return query select v_nota, v_total, v_pct;
end;
$$;

revoke all on function public.guardar_resultado(text, text, integer[], text, text, text, uuid) from public;
grant execute on function public.guardar_resultado(text, text, integer[], text, text, text, uuid)
  to anon, authenticated;
