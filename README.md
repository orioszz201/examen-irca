# RZ Pro Examen

App para aplicar exámenes de conocimiento (Etapa 1 · Refrigeración y Etapa 2 · Aire Acondicionado).

- Cada grupo recibe un enlace separado para cada etapa; el grupo y el examen quedan fijos en el enlace.
- El alumno pone su **nombre**, contesta y al darle **guardar** ve su **nota al instante**.
- El instructor ve el **panel** con el reporte de notas.
- Backend: **Supabase** (gratis). La clave de respuestas vive **solo en el servidor** (no se puede ver inspeccionando el código).

Para activar los enlaces fijos en una base existente, ejecutar `sql_grupos_link.sql` en Supabase **antes** de publicar el frontend.

Rz-Pro Servicio Técnico · Oscar G. Ríos
