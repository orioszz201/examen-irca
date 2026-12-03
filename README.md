# RZ Pro Examen

App para aplicar exámenes de conocimiento (Etapa 1 · Refrigeración y Etapa 2 · Aire Acondicionado).

- Cada grupo recibe un enlace separado para cada etapa; el grupo y el examen quedan fijos en el enlace.
- El alumno pone su **nombre**, contesta y al darle **guardar** ve su **nota al instante**.
- El instructor ve el **panel** con el reporte de notas.
- Backend: **Supabase** (gratis). La clave de respuestas vive **solo en el servidor** (no se puede ver inspeccionando el código).

Para activar los enlaces fijos en una base existente, ejecutar `sql_grupos_link.sql` en Supabase. Para v3.5, ejecutar además `sql_enlaces_nuevos_intentos.sql` **antes** de publicar: cada envío crea un enlace nuevo y revoca el anterior del mismo grupo y etapa.

La sección **Electricidad** permite preparar publicaciones con tema, fecha y fotos. Para sincronizar el APK, copiar `index.html` y `capacitor-filesystem.js` a `www/` antes de `npx cap sync android`.

Rz-Pro Servicio Técnico · Oscar G. Ríos
