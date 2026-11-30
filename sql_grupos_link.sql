-- RZ Pro Examen: links fijos por grupo y etapa.
-- Ejecutar una sola vez en Supabase → SQL Editor, ANTES de publicar el frontend.

-- Código corto, no ambiguo al dictarlo (no usa 0, 1, I ni O).
alter table public.grupos add column if not exists codigo text;

-- Asignar códigos a grupos existentes. Reintenta si hubiera una colisión.
do $$
declare
  g record;
  nuevo_codigo text;
begin
  for g in select id from public.grupos where codigo is null or btrim(codigo) = '' loop
    loop
      nuevo_codigo := upper(substr(
        replace(replace(replace(gen_random_uuid()::text, '-', ''), '0', 'G'), '1', 'H'),
        1, 6
      ));
      exit when not exists (select 1 from public.grupos where codigo = nuevo_codigo);
    end loop;
    update public.grupos set codigo = nuevo_codigo where id = g.id;
  end loop;
end $$;

alter table public.grupos
  alter column codigo set default (
    upper(substr(replace(replace(replace(gen_random_uuid()::text, '-', ''), '0', 'G'), '1', 'H'), 1, 6))
  ),
  alter column codigo set not null;

create unique index if not exists grupos_codigo_unique on public.grupos (codigo);

-- Quitar firmas antiguas que permitían guardar sin comprobar el código del enlace.
drop function if exists public.guardar_resultado(text, text, integer[], text);
drop function if exists public.guardar_resultado(text, text, integer[], text, text);
drop function if exists public.calificar(text, text, integer[], text);
drop policy if exists "resultados_insert" on public.resultados;

-- Solo guarda si grupo y código corresponden a la misma fila.
create or replace function public.guardar_resultado(
  p_nombre text,
  p_examen text,
  p_respuestas integer[],
  p_abierta text default null,
  p_grupo text default null,
  p_codigo text default null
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

  if p_grupo is null or p_codigo is null or not exists (
    select 1
    from public.grupos g
    where g.nombre = p_grupo and g.codigo = upper(p_codigo)
  ) then
    raise exception using errcode = '22023', message = 'Grupo o enlace no válido';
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
    (nombre, examen, nota, total, pct, respuesta_abierta, grupo)
  values
    (p_nombre, p_examen, v_nota, v_total, v_pct, p_abierta, p_grupo);

  return query select v_nota, v_total, v_pct;
end;
$$;

grant execute on function public.guardar_resultado(text, text, integer[], text, text, text)
  to anon, authenticated;
