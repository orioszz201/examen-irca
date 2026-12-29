# RZ Pro Examen — Estado al 2026-12-28

## Release v3.9 (2026-12-28) — Hoja de pedido, candado, M10 (PUBLICADA)
- Publicada: commits `bf06be4`, `d3c5bd0`, `fddf928`; release [v3.9](https://github.com/orioszz201/examen-irca/releases/tag/v3.9) con `RZ-TecnoFrio-v3.9-debug.apk` (tag movido a `fddf928`). **Pendiente en Supabase: pegar `sql_clave_M10.sql`** y probar M10 en teléfono con nombre ficticio (clave `c a b c a b c a b c` = 10/10).
- Siguiente paso al retomar: cargar clave M10 en Supabase, probar en teléfono, borrar fila de prueba; luego próxima práctica M11.
- Motivo: al compartir un archivo, WhatsApp y otras apps descartan el texto del mensaje y llega solo el PDF.
- Ahora **📄 Compartir PDF para imprimir** arma un solo PDF: **página 1 = hoja de pedido** (práctica, grupo, copias en grande, hojas por copia, nota, fecha; dice "Esta hoja NO se imprime: imprimir desde la página 2") + la práctica sin cambios. El nombre del archivo lleva los datos: `Practica_M09_<Grupo>_<N>copias.pdf`. El texto del mensaje se sigue mandando por si la app lo respeta.
- Usa `pdf-lib` (v1.17.1) empacado en `pdf-lib.min.js` (raíz y `www/`), se carga solo al compartir; funciona sin internet.
- QA: navegador a 360 px con la práctica M09 real (3 páginas = portada + 2, páginas originales intactas, tildes y Ñ bien, sin errores JS ni desborde). Sin teléfono real.
- **Candado por dispositivo (práctica):** al enviar con éxito, el celular marca el enlace como usado (`rz_done_link_<token>`). Si vuelve a abrir el mismo enlace ve "Este dispositivo ya abrió este enlace" (sin formulario ni nota). Un enlace nuevo en el mismo celular funciona. Ya no se vuelve a mostrar la nota guardada (`rz_prac_`, de v3.7/v3.8, se lee solo como "ya usado"). El bloqueo es al enviar, no al abrir, para no quemar el intento si se cierra la app sin enviar.
- **Confirmación al enviar:** "¿Estás seguro de enviar tus respuestas? Solo tienes un intento y no podrás volver a abrir este enlace." (si faltan, lista las que faltan).
- QA candado: cancelar no envía; aceptar envía una vez y muestra la nota; recargar bloquea; otro token abre normal; sin errores JS.
- **Práctica M10** (Normativa y diseño, diagramas esquemático/multifilar/unifilar; clase del 24-dic): 10 preguntas a/b/c, ejercicios propios distintos al cuaderno. Clave `c a b c a b c a b c`. Fuente única: `practicas_electricidad/build_m10.py` (genera PDF alumno, hoja del instructor y `sql_clave_M10.sql`; la clave NO va al repo). PDF del alumno en `practicas/Practica_M10_Alumno.pdf`. **Para activarla falta pegar `sql_clave_M10.sql` en Supabase** (verificar con `select practica, count(*) from practicas_claves group by 1;` → M10 = 10).
- QA M10: enlace `?p=M10` valida, 10 filas, respuestas de la clave envían `[2,0,1,2,0,1,2,0,1,2]`, nota 10/10 simulada; compartir PDF M10 → hoja de pedido + 2 páginas de la práctica.
- Publicar: `cp index.html www/index.html`, `cp pdf-lib.min.js www/`, `cp -r practicas www/`, `npx cap sync android`, `./gradlew assembleDebug` (`versionCode 10`, `versionName 3.9`), commit/push, release v3.9.

## Release v3.8 — Compartir PDF de la práctica para imprimir (commit 04e1d6d, ya en origin)
- En ✏️ Prácticas: campo **Copias**, nota opcional y botón **📄 Compartir PDF para imprimir**. Abre la hoja de compartir de Android con el PDF del alumno (sin respuestas) y un mensaje para quien imprime (práctica, grupo si está elegido, copias, nota). En computadora abre el PDF y copia el mensaje.
- El PDF va empacado en la app: `practicas/Practica_M09_Alumno.pdf` (repo y `www/practicas/`). La hoja del instructor y la clave **no** van al repo (público): quedan en `practicas_electricidad/` (ignorada por git).
- Para otra práctica: sumar su `pdf` en `PRACTICAS_ELECTRICIDAD` y copiar el PDF a `practicas/` y `www/practicas/`.
- QA: navegador (mensaje, copias inválidas, fallback web) y simulación del APK (Capacitor Filesystem/Share: se escribe el PDF en CACHE con cabecera %PDF y se comparte). Sin teléfono real conectado.
- Publicar: `cp index.html www/index.html`, `cp -r practicas www/`, `npx cap sync android`, `./gradlew assembleDebug` (`versionCode 9`, `versionName 3.8`), commit/push, release v3.8.

## Release v3.7 (2026-12-28) — Prácticas de Electricidad con clave
- Publicada: commit `541c5e6`, release v3.7 con `RZ-TecnoFrio-v3.7-debug.apk`. SQL de estructura y clave M09 ya cargados en Supabase (practicas_claves: M09 = 10 filas).
- Nueva sección **✏️ Prácticas** en el panel: elige grupo + práctica, comparte el enlace y ve las notas (nombre, nota, % y preguntas falladas).
- Enlace del alumno: `?g=<codigo>&p=<practica>&l=<token>`. El alumno pone su nombre y marca a/b/c por pregunta (sin enunciados: la práctica va impresa). Se califica en el servidor, ve nota + preguntas falladas (sin la correcta). **Un solo intento** por nombre, práctica y grupo; el dispositivo recuerda su nota.
- Compartir otra vez el enlace de la misma práctica y grupo devuelve el **mismo** enlace vigente (no anula el anterior, a diferencia de los exámenes).
- Lista de temas de ⚡ Electricidad reemplazada por la **calendarización oficial M01–M24** (sin agregar ni mover temas).
- Primera práctica: **M09** (Ley de Ohm, potencia, serie/paralelo/mixto), 10 preguntas a/b/c. Fuente única: `practicas_electricidad/build_m09.py` (genera PDF alumno, hoja del instructor y SQL de clave). Para otra práctica: duplicar el script, sumarla a `PRACTICAS_ELECTRICIDAD` en `index.html` y cargar su clave.
- SQL nuevo (solo crea objetos nuevos; no toca los exámenes): `sql_electricidad_practicas.sql` y luego `sql_clave_M09.sql` (clave validada por Oscar antes de pegarla).
- QA: SQL probado en Postgres 16 local (califica, duplicados, enlaces inválidos, clave oculta); frontend probado en navegador a 360 px con Supabase simulado.
- Pendiente: probar en teléfono con un nombre ficticio (esperado b c a b a c b a c b = 10/10) y borrar la fila de prueba en `resultados_practicas`.

## Release v3.6 (2026-12-02) — Compartir práctica de Electricidad
- Nueva sección **⚡ Electricidad** en el panel: tema de la calendarización seleccionable y editable para cada envío.
- Los temas personalizados se guardan por separado en el dispositivo y se pueden reutilizar; no altera la calendarización base.
- Fecha editable (por defecto, el próximo jueves) y horario del grupo: jueves, 1:00 p. m.–5:00 p. m.
- Selección de hasta 8 fotos; el APK pasa el texto y las imágenes juntos a la hoja nativa de Android.
- QA navegador: guardar/seleccionar tema agregado, edición temporal, fecha, vista previa y fotos; responsive a 360 px sin desborde y sin errores de consola.
- QA Android: compilación Java de la app y del plugin Filesystem exitosa. Pendiente probar la llegada del caption y fotos a WhatsApp en un teléfono.
- APK `RZ-TecnoFrio-v3.6-debug.apk` construida (versionCode 7, versionName 3.6); SHA-256 `b329338fd74deaf3c8f44d8f4ce05202800961c172b7dfde06d030d87e264c21`.
- No había teléfono Android conectado para comprobar el envío real.
- Commit `059c041` y tag `v3.6` pusheados. Release publicado: https://github.com/orioszz201/examen-irca/releases/tag/v3.6

**Release v3.5:** cada nuevo envío genera otro intento para el mismo grupo/etapa.
- El botón «Compartir enlace» crea un token nuevo; el token anterior de ese grupo+etapa queda anulado.
- El candado del dispositivo y la prevención de duplicados se limitan al token del enlace; el mismo nombre puede volver a participar con el enlace nuevo. Los resultados anteriores se conservan.
- Nueva migración `sql_enlaces_nuevos_intentos.sql`: tabla de enlaces activos, RPC para crear/validar enlaces y nueva firma de guardado.
- QA local con RPCs simuladas: cada envío genera token nuevo, el enlace viejo se bloquea, el nuevo abre la misma etapa, permite un intento por token y no hay desborde en móvil.
- Oscar confirmó que ejecutó la migración en Supabase.
- QA Supabase sin mutaciones: creador rechaza código de grupo inválido (HTTP 400), validador devuelve vacío para token inválido, y guardado rechaza token inválido (HTTP 400).
- QA local con RPCs simuladas: un envío genera token para grupo/etapa seleccionados; enlace nuevo inicia la misma etapa y el anterior queda bloqueado; un botón y sin desborde móvil.
- APK construida como `versionCode 6` / `versionName 3.5`; bundle verificado. No hubo dispositivo Android conectado para prueba manual.
- SHA-256 del APK: `83e75d997c04e2d9126c63eb33e72076b5b9dd69be2050520feb2eb6693254c3`.
- Oscar acepta dejar autenticación/controles de seguridad en espera hasta cerrar la funcionalidad; revisar ese riesgo antes de considerar la app al 100%.
- Commit `b007151` pusheado a `master`; Release [v3.5](https://github.com/orioszz201/examen-irca/releases/tag/v3.5) publicado con `RZProExamen-v3.5-debug.apk`.
- GitHub Pages reporta `building`; pendiente confirmar que el enlace web actualizado ya haya terminado de desplegarse.

**Release v3.4 (2026-11-30):** selector del grupo/etapa en el panel de compartir.
- En 📤 Compartir ahora se eligen grupo y etapa en dos desplegables y hay un solo botón «Compartir enlace».
- El enlace mantiene grupo y etapa fijos; el alumno no ve selectores.
- QA local: un solo botón, selector de grupo y etapa, enlace generado con ambas opciones y sin desborde horizontal a 360 px. La versión anterior ya se probó en el sitio público con Supabase real; no se creó resultado de prueba.
- APK construida con `versionCode 5` / `versionName 3.4`; el bundle APK incluye ambos selectores y un botón único. Sin dispositivo Android conectado para prueba manual.
- Commit `3506ab1` pusheado a `master`; Release [v3.4](https://github.com/orioszz201/examen-irca/releases/tag/v3.4) publicado con `RZProExamen-v3.4-debug.apk`.
- SHA-256 del APK: `d6101ce1ffec68dbf28014e13bc5892931a8fd5082a9d7fbb5a6321a9d50a2bf`.

## Release v3.3 (2026-11-30)
- Links fijos por grupo + etapa; selector eliminado en la vista del alumno.
- Migración `sql_grupos_link.sql` aplicada por Oscar. QA web real: inicio de Etapa 1 con 15 preguntas; el RPC rechaza código inválido con HTTP 400; no se guardó resultado de prueba.
- APK v3.3 publicada: [Release](https://github.com/orioszz201/examen-irca/releases/tag/v3.3), archivo `RZProExamen-v3.3-debug.apk`, `versionCode 4`, `versionName 3.3`.
- Commit de código `dda58aa`; actualización del estado publicada en `b968952`.
- SHA-256 del APK: `5a27aa27f2c2745476b61a8b827d21dd164078f709af96ac14d70e4bbc9cd8b5`.
- GitHub Pages desplegó el nuevo flujo. En web hay 404 de los puentes Capacitor, que no afectan la experiencia web. No hubo dispositivo Android para probar el APK.

### Implementación base v3.3
- Modificado `index.html`: link `?g=<codigo>&e=<etapa>` fija el grupo y el examen, sin selector; sin parámetros/código válido no inicia examen.
- Al guardar, el frontend manda el código y la función SQL valida que corresponda al mismo grupo.
- Nueva migración `sql_grupos_link.sql`: genera código corto para grupos actuales y nuevos, reemplaza la RPC de guardado y quita la política de inserción directa en resultados.

**Siguiente paso:** confirmar el despliegue de GitHub Pages v3.4; luego retomar los pendientes de ⏱️ Horas y PDF del APK.

## Novedad v3.2 (2026-11-18)
Control de horas reorganizado:
- **Grupo**: el detalle libre se reemplazó por un desplegable con los grupos de la sección 👥 Grupos; se guarda el nombre como texto y hay copia local (`rz_grupos_cache`) para cuando Supabase no responde. Registros viejos con "Detalle" se siguen mostrando.
- **Por mes**: selector de mes (por defecto el actual); tabla, horas acumuladas, bruto, renta 10%, neto y reporte se calculan solo para ese mes. La fecha debe caer en el mes elegido.
- **Reporte/PDF**: encabezado con mes, nombre y fecha de emisión; fechas `dd/mm/aaaa`; sin columna de borrar; línea de firma; neto sin descuadre de centavos. El PDF toma el nombre `Horas_<mes>_<año>.pdf`.
- Móvil: la tabla ya no se corta (se oculta la columna Día en pantallas angostas).
- Verificado en navegador (1280 y 360 px) con datos reales, sin errores JS.

## Novedad v3.1 (2026-11-17, publicada)
Resultados expandibles: cada fila (▶/▼) muestra pregunta por pregunta lo contestado + respuesta abierta; oculto por defecto + botón mostrar/ocultar todo. Verificado con datos reales.

## Novedad v3.0 (2026-11-17, publicada)
Sección ⏱️ Horas: precio/hora guardado, registro por fecha de calendario con día automático, detalle opcional, acumulado, bruto, renta 10%, neto y botón Reporte/PDF (imprime solo tabla + resumen con período). Datos en localStorage del instructor. Verificado en navegador (cálculo 8h×$8.50=$61.20 neto + modo impresión).

## Novedad v2.9 (2026-11-17)
Responsive corregido: `align-items: stretch` en móvil + tabla con scroll horizontal (antes empujaba el layout a la izquierda con resultados). Verificado a 375px con datos reales.

## Qué es
App web + APK Android para aplicar los exámenes de conocimiento del diplomado (Etapa 1 · Refrigeración, Etapa 2 · Aire Acondicionado) a varios grupos.

- **Web (alumnos):** `https://orioszz201.github.io/examen-irca/`
- **Panel (instructor):** `https://orioszz201.github.io/examen-irca/#panel`
- **APK:** `github.com/orioszz201/examen-irca/releases` → `RZProExamen-v2.8-debug.apk`
- **Código:** `/home/oscar/workspace/Utiles/examen_app/` (repo git `orioszz201/examen-irca`)

## Novedad v2.8 (2026-11-17)
Panel con **menú lateral** (Resultados / Grupos / Compartir / Exámenes; barra superior en celular) + tarjeta **resumen** (notas, promedio, aprobados ≥70) + **semáforo** en % por fila. Verificado en navegador sin errores (QA 2026-11-17).

## Stack
HTML/CSS/JS vanilla (sin framework) · Supabase (Postgres + RPC) · GitHub Pages (hosting) · Capacitor 8 (APK) · `@capacitor/share` (compartir nativo).

## Supabase
- Project URL: `https://ahcblxfjshrvukhfrteq.supabase.co`
- Publishable key: `sb_publishable_mNCgIg37tfX7hBbudsWdKw_xQ87xkGG`
- Tablas: `claves` (clave de respuestas, **sin lectura pública**), `resultados`, `grupos`
- Funciones: `calificar(examen, respuestas)` (solo calcula, no guarda) · `guardar_resultado(nombre, examen, respuestas, abierta, grupo)` (recalcula y guarda)

## Flujo del alumno (link)
1. El link fija **grupo + etapa** (`?g=<codigo>&e=etapa1|etapa2`); escribe su **nombre** → "Empezar examen".
2. Contesta → **"Calificar"** → ve la nota (no se guarda todavía).
3. Satisfecho → **"✅ Guardar nota"**. No → **"🔄 Reintentar"** (máx 3 intentos).
4. Preguntas y opciones se **barajan** en cada intento.

## Flujo del instructor (app / #panel)
- "📤 Compartir link" (hoja nativa Android) · "👁️ Ver examen" · "➕ Agregar grupo" · "➖ Quitar grupo" · filtro por grupo · "Exportar JSON" · "Imprimir/PDF" · "🗑️ Vaciar resultados" (con confirmación).

## Seguridad
- Clave de respuestas **solo en el servidor** (no se ve inspeccionando el código).
- El grupo y etapa quedan fijos en la interfaz; el servidor valida el par código-grupo al guardar. El código del enlace es compartible, no equivale a autenticación de alumno.
- Bloqueo por **nombre + etapa + grupo** (servidor).
- **Candado por dispositivo** (localStorage `rz_done_<etapa>_<grupo>`): el mismo celular no repite aunque cambie el nombre.
- ⚠️ Límite honesto: el candado es de dispositivo, no de identidad. Bypass real = borrar datos del navegador / otro equipo. Blindaje 100% = link único por alumno (contradice "un mismo link para el grupo").

## Reglas de publicación (de cada cambio)
1. Editar `index.html` → `cp index.html www/index.html` → `npx cap sync android`.
2. `git add/commit/push` (token: `/home/oscar/.config/opencode/.gh-token`, usar `GH_TOKEN`+`GITHUB_TOKEN`).
3. `./gradlew assembleDebug` en `android/` → copiar a `RZProExamen-v<n>-debug.apk`.
4. `gh release create v<n> RZProExamen-v<n>-debug.apk` (Release = único canal de prueba).

## Pendientes
- [ ] **Ícono propio** de la app (hoy usa el default de Capacitor).
- [ ] **Confirmar clave de respuestas Etapa 2** (la de Etapa 1 ya está en `claves`).
- [ ] **Supabase gratis pausa el proyecto tras ~1 semana de inactividad** → reanudar desde el dashboard (los datos se conservan).
- [ ] Opcional: link único por alumno (token) para blindaje total.
- [ ] Opcional: nota de corte (70%) configurable; hoy es fijo en el front.
- [ ] Horas: renta 10% fija sin opción de desactivar/cambiar tasa (si no hay retención, el neto sale mal).
- [ ] Horas: precio/hora es global y retroactivo (cambiarlo recalcula meses anteriores); falta guardar el precio por registro.
- [ ] Horas: sin exportar/importar respaldo (solo localStorage del dispositivo; web y APK no comparten datos).
- [ ] Horas: no se pueden editar registros (solo borrar).
- [ ] En el APK, "Reporte / PDF" (`window.print()`) no funciona en el WebView de Android.
- [ ] Publicar siempre a `master` (es la rama por defecto y la que usa GitHub Pages).

## Exámenes (fuera de la app)
- V1 (original, 29 preg.) y V2 (22→15) en `/home/oscar/Escritorio/Irca/`
- `Examen_Etapa_1_Refrigeracion_V2.pdf/.md` (15 preg) · `Examen_Etapa_2_Aire_Acondicionado.pdf/.md` (15 preg)
- `Intencion_clase_S13-S24.md/.pdf` (intención por sesión, solo para nosotros)
- Generador: `/home/oscar/.tmp/opencode/gen_examenes_v2.py` (Etapa 1 V2) y `gen_examenes.py` (V1 + Etapa 2)
- SQL de Supabase en `sql_para_pegar.txt` (solo texto SQL, sin ``` para pegar directo)
