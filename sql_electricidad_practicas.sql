-- RZ Pro Examen v3.7: prácticas de Electricidad con clave (a/b/c), un intento por alumno.
-- Pegar TODO en Supabase → SQL Editor → Run. Solo crea objetos nuevos: no toca los exámenes de refrigeración.
-- La clave de cada práctica se carga aparte (sql_clave_M09.sql).

-- 1) Clave (oculta: RLS activo y sin políticas)
create table if not exists public.practicas_claves (
  practica text not null,
  num int not null,
  correcta int not null check (correcta between 0 and 2),
  primary key (practica, num)
);
alter table public.practicas_claves enable row level security;

-- 2) Enlaces activos por grupo y práctica
create table if not exists public.enlaces_practica (
  token uuid primary key default gen_random_uuid(),
  codigo_grupo text not null references public.grupos(codigo) on update cascade on delete cascade,
  practica text not null,
  activo boolean not null default true,
  creado_en timestamptz not null default now()
);
alter table public.enlaces_practica enable row level security;
create unique index if not exists enlaces_practica_unico_activo
  on public.enlaces_practica (codigo_grupo, practica)
  where activo;

-- 3) Resultados
create table if not exists public.resultados_practicas (
  id bigint generated always as identity primary key,
  nombre text not null,
  practica text not null,
  grupo text not null,
  nota int not null,
  total int not null,
  pct int not null,
  falladas int[] not null default '{}',
  enlace_token uuid not null,
  creado_en timestamptz not null default now()
);
alter table public.resultados_practicas enable row level security;
drop policy if exists "resultados_practicas_select" on public.resultados_practicas;
create policy "resultados_practicas_select" on public.resultados_practicas
  for select to anon, authenticated using (true);
-- Un solo intento por persona, práctica y grupo
create unique index if not exists resultados_practicas_unico
  on public.resultados_practicas (lower(btrim(nombre)), practica, grupo);

-- 4) Crear (o reutilizar) el enlace de una práctica para un grupo
drop function if exists public.crear_enlace_practica(text, text);
create function public.crear_enlace_practica(p_codigo text, p_practica text)
returns table (token uuid)
language plpgsql
security definer
set search_path = public
as $$
declare
  v_token uuid;
begin
  if not exists (select 1 from public.grupos where codigo = upper(p_codigo))
     or not exists (select 1 from public.practicas_claves where practica = p_practica) then
    raise exception using errcode = '22023', message = 'Grupo o práctica no válidos';
  end if;

  select e.token into v_token
  from public.enlaces_practica e
  where e.codigo_grupo = upper(p_codigo) and e.practica = p_practica and e.activo;

  if v_token is null then
    insert into public.enlaces_practica (codigo_grupo, practica)
    values (upper(p_codigo), p_practica)
    returning enlaces_practica.token into v_token;
  end if;

  return query select v_token;
end;
$$;
revoke all on function public.crear_enlace_practica(text, text) from public;
grant execute on function public.crear_enlace_practica(text, text) to anon, authenticated;

-- 5) Validar el enlace (devuelve nombre del grupo y número de preguntas)
drop function if exists public.validar_enlace_practica(uuid, text, text);
create function public.validar_enlace_practica(p_token uuid, p_codigo text, p_practica text)
returns table (nombre_grupo text, total int)
language sql
security definer
set search_path = public
as $$
  select g.nombre,
         (select count(*)::int from public.practicas_claves c where c.practica = p_practica)
  from public.enlaces_practica e
  join public.grupos g on g.codigo = e.codigo_grupo
  where e.token = p_token
    and e.codigo_grupo = upper(p_codigo)
    and e.practica = p_practica
    and e.activo;
$$;
revoke all on function public.validar_enlace_practica(uuid, text, text) from public;
grant execute on function public.validar_enlace_practica(uuid, text, text) to anon, authenticated;

-- 6) Enviar: califica en el servidor, guarda y devuelve nota + preguntas falladas (no revela la correcta)
drop function if exists public.enviar_practica(text, text, integer[], text, text, uuid);
create function public.enviar_practica(
  p_nombre text,
  p_practica text,
  p_respuestas integer[],
  p_grupo text,
  p_codigo text,
  p_token uuid
)
returns table (nota integer, total integer, pct integer, falladas integer[])
language plpgsql
security definer
set search_path = public
as $$
declare
  v_nombre text := btrim(coalesce(p_nombre, ''));
  v_total integer;
  v_nota integer;
  v_pct integer;
  v_fall integer[];
begin
  if char_length(v_nombre) < 3 or char_length(v_nombre) > 80 then
    raise exception using errcode = '22023', message = 'Nombre no válido';
  end if;

  if p_grupo is null or p_codigo is null or p_token is null or not exists (
    select 1
    from public.enlaces_practica e
    join public.grupos g on g.codigo = e.codigo_grupo
    where e.token = p_token
      and e.codigo_grupo = upper(p_codigo)
      and e.practica = p_practica
      and e.activo
      and g.nombre = p_grupo
  ) then
    raise exception using errcode = '22023', message = 'El enlace no es válido';
  end if;

  select count(*) into v_total from public.practicas_claves where practica = p_practica;
  if v_total = 0 then
    raise exception using errcode = '22023', message = 'No hay clave configurada para esta práctica';
  end if;

  select count(*) filter (where c.correcta = p_respuestas[c.num]),
         coalesce(array_agg(c.num order by c.num) filter (where c.correcta is distinct from p_respuestas[c.num]), '{}')
    into v_nota, v_fall
  from public.practicas_claves c
  where c.practica = p_practica;

  v_pct := round((v_nota::numeric / v_total) * 100);

  begin
    insert into public.resultados_practicas
      (nombre, practica, grupo, nota, total, pct, falladas, enlace_token)
    values
      (v_nombre, p_practica, p_grupo, v_nota, v_total, v_pct, v_fall, p_token);
  exception when unique_violation then
    raise exception using errcode = '23505', message = 'Ya existe una respuesta con ese nombre para esta práctica';
  end;

  return query select v_nota, v_total, v_pct, v_fall;
end;
$$;
revoke all on function public.enviar_practica(text, text, integer[], text, text, uuid) from public;
grant execute on function public.enviar_practica(text, text, integer[], text, text, uuid) to anon, authenticated;
