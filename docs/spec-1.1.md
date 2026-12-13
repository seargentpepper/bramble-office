# Especificación — Keydeck Desktop (Iteración 1.1: Video Empaquetado, Diagnóstico Limpio y Exportación Fiable en Windows)

## 1. Contexto
Tras la validación en vivo del ejecutable de la Iteración 1 en Windows 11, se identificaron tres mejoras necesarias:
1. Empaquetar las herramientas de video junto al ejecutable de Windows para que reproducción y exportación funcionen sin descargas manuales tanto en modo **portable** como en **`Program Files`**.
2. Eliminar el contador incremental de cuadros en el diagnóstico de Ajustes, corregir el mensaje cuando faltan herramientas de video y mantener todas las pestañas visibles.
3. Asegurar que la exportación de video en Windows respete el códec configurado en Ajustes, use formatos compatibles con cada codificador y muestre un aviso sencillo con el resultado.

## 2. Requisitos Funcionales (EARS)

### REQ-110 — Herramientas de video empaquetadas para uso portable y en `Program Files`
- **Requisito:** `WHEN` se genera el paquete de distribución de Windows `THEN` el sistema `SHALL` incluir las herramientas de video junto al ejecutable de forma que funcionen sin instalación adicional en carpetas portables o de solo lectura como `Program Files`, sin escribir datos temporales en el directorio de instalación ni degradar la fluidez de arranque.
- **Escenario:** El usuario descomprime el archivo en `C:\Program Files\Keydeck\` o en una carpeta portable con espacios y abre Ajustes; las herramientas de video se detectan automáticamente en menos de 1 segundo.
- **Criterio de aceptación:** Detección automática desde la subcarpeta local del ejecutable; cero escrituras en la carpeta de instalación; arranque fluido sin ventanas de consola.

### REQ-111 — Diagnóstico limpio, preciso y pestañas siempre visibles
- **Requisito:** `WHILE` la pestaña de Rendimiento y Gráficos esté abierta `SHALL` mostrar un estado estático del renderizado por GPU (sin contador incremental de cuadros), un mensaje preciso cuando falten herramientas de video y mantener la barra de pestañas visible en una sola fila.
- **Escenario:** El usuario abre la pestaña con un fondo animado activo detrás; ve `"GPU WGSL active"` sin números cambiando cada cuadro, y las 7 pestañas arriba en una fila.
- **Criterio de aceptación:** Ausencia de contador incremental en pantalla; mensaje `"FFmpeg not found"` sin afirmar ausencia de AV1 cuando no se ha sondeado; pestañas visibles sin recorte.

### REQ-112 — Sincronización del códec de exportación por defecto
- **Requisito:** `WHEN` el usuario abre el diálogo de exportación a película `THEN` el sistema `SHALL` preseleccionar automáticamente el códec de exportación configurado en Ajustes.
- **Escenario:** El usuario elige `H.265 / HEVC` o `AV1` en Ajustes y luego abre *Export → Movie*; el selector aparece ya posicionado en ese códec.
- **Criterio de aceptación:** El códec inicial del diálogo coincide con la preferencia guardada en Ajustes.

### REQ-113 — Resolución uniforme de herramientas en todos los flujos de medios
- **Requisito:** `WHEN` Keydeck ejecuta exportación de video, grabación de narración o conversión de medios `THEN` el sistema `SHALL` resolver las herramientas de video mediante el mismo mecanismo determinista sin mostrar ventanas de consola en Windows.
- **Escenario:** El usuario graba una narración o convierte un audio en Windows con las herramientas empaquetadas junto al ejecutable.
- **Criterio de aceptación:** Cero llamadas directas sin resolver al ejecutable del sistema y cero parpadeos de consola.

### REQ-114 — Formatos compatibles por codificador y notificación sencilla al exportar
- **Requisito:** `WHEN` el usuario exporta una presentación a video `THEN` el sistema `SHALL` usar un formato de píxel compatible con el codificador seleccionado (con fallback automático a software si falla) y mostrar al finalizar un mensaje sencillo indicando el códec y motor utilizado.
- **Escenario:** El usuario exporta a MP4; al terminar recibe una notificación clara como `"Exported to demo.mp4 (H.265 · GPU NVIDIA)"` o `"Exported to demo.mp4 (H.264 · CPU fallback)"`.
- **Criterio de aceptación:** Exportación exitosa en hardware NVIDIA/Intel/AMD y en fallback CPU; mensaje comprensible para cualquier usuario.

### REQ-115 — Verificación en la nube y preservación multiplataforma
- **Requisito:** `WHEN` se integran los cambios de esta iteración `THEN` todas las compilaciones y pruebas `SHALL` ejecutarse en la nube sin compilar en local y sin alterar el comportamiento de Linux ni macOS.
- **Escenario:** Se suben los cambios al repositorio y GitHub Actions valida los tests y publica el paquete de Windows.
- **Criterio de aceptación:** Flujo de integración continua en verde y sin regresiones en plataformas no modificadas.

### REQ-116 — Detección y captura de Live Video en Windows (cámaras físicas y virtuales)
- **Requisito:** `WHEN` el usuario abre el panel de Live Video o reproduce un objeto Live Video en Windows `THEN` el sistema `SHALL` listar de forma no bloqueante las cámaras de video disponibles en el sistema (incluyendo cámaras virtuales como NVIDIA Broadcast y OBS Virtual Camera) y capturar video en vivo desde la fuente seleccionada, conservando el marcador de posición si no hay cámara disponible.
- **Escenario:** El usuario selecciona `Camera (NVIDIA Broadcast)` u `OBS Virtual Camera` en *Format → Live Video → Source* con *Show Live Video Preview* activo; el recuadro muestra el video en vivo sin congelar la interfaz y sin abrir ventanas de consola.
- **Criterio de aceptación:** Lista de cámaras detectadas disponible sin bloquear la UI; cambio de cámara reinicia la vista previa limpiamente; comportamiento de Linux preservado sin cambios.

---

## 3. Checklist de Salida (Fase 3.4)
- [x] Sin detalles de implementación en `REQ-110`..`REQ-116`.
- [x] Sin marcadores `[NEEDS CLARIFICATION]`.
- [x] Todos los requisitos tienen escenario y criterios medibles.
