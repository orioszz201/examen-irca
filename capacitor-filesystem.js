// Puente mínimo para registrar el plugin nativo Filesystem de Capacitor en el HTML.
// La implementación web no se usa: el selector y compartir archivos se ejecutan en el APK.
var capacitorFilesystem = (function (exports, core) {
  "use strict";
  if (core) exports.Filesystem = core.registerPlugin("Filesystem");
  return exports;
})( {}, typeof capacitorExports === "undefined" ? null : capacitorExports);
