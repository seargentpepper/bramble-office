# Especificación — Keydeck Desktop (Iteración 1: Rendimiento GPU, Video HW/AV1 y Enfoque Keydeck)

## 1. Contexto e Historias de Usuario
- **Problema:** Al usar fondos animados en Keydeck Desktop sobre Windows 11 (laptop con GPU dedicada), el renderizado por software satura múltiples núcleos del procesador, disparando temperatura y ventiladores; además, la reproducción/exportación de video no aprovecha la aceleración por hardware ni el códec AV1, y pausar un video en Windows desincroniza el audio.
- **Historia 1 (Presentador en Windows):** Como usuario de Keydeck en laptop con GPU dedicada, quiero que los fondos animados y el video usen aceleración por hardware para presentar con fluidez sin que se disparen los ventiladores.
- **Historia 2 (Control opcional y seguro):** Como usuario de cualquier equipo (Windows, Linux o macOS), quiero una pestaña clara en Ajustes para activar, ajustar o desactivar las opciones de rendimiento y GPU sin romper la compatibilidad de mi sistema.
- **Historia 3 (Validación en la nube):** Como desarrollador, quiero que las compilaciones finales y de prueba se generen en la nube para descargar y probar el ejecutable de Windows antes de cerrar la iteración.

## 2. Alcance y Exclusiones Explícitas (Iteración 1)
- **Incluido:** Limpieza del repositorio hacia Keydeck Desktop; nueva pestaña de rendimiento/gráficos en Ajustes con diagnóstico y reinicio seguro; renderizado por GPU de las 7 familias de fondos dinámicos con fallback automático; selección persistente de preferencia de GPU y motor gráfico; descubrimiento determinista de herramientas de video y script de entorno; reproducción y exportación de video con aceleración por hardware y soporte AV1 con fallback; pausa/reanudación sincronizada de video en Windows; compilación y artefacto de prueba en la nube.
- **Excluido explícitamente:** Modificaciones de comportamiento en macOS o Linux; soporte de cámara en vivo en Windows (planificado para Iteración 2); validación física en hardware AMD/Intel (queda extensible y etiquetado como no verificado en hardware).

---

## 3. Requisitos Funcionales (EARS)

### REQ-001 — Alcance exclusivo de Keydeck Desktop en el repositorio
- **Requisito:** `WHEN` el proyecto se inspecciona o empaqueta `THEN` el sistema `SHALL` contener y compilar únicamente la aplicación de escritorio Keydeck y sus descriptores asociados, sin aplicaciones hermanas ni versiones móviles.
- **Escenario:** Dado el repositorio limpio, cuando se ejecuta el flujo de construcción, solo se genera el paquete de Keydeck Desktop.
- **Criterio de aceptación:** Ausencia total de carpetas y descriptores de otras aplicaciones de la suite en la raíz y en empaquetado.

### REQ-002 — Pestaña dedicada de Rendimiento y Gráficos en Ajustes
- **Requisito:** `WHEN` el usuario abre la ventana de Ajustes `THEN` el sistema `SHALL` mostrar una pestaña dedicada con controles claros y comprensibles para preferencia de GPU, renderizado GPU de fondos dinámicos, aceleración de video por hardware y códec de exportación.
- **Escenario:** El usuario abre Ajustes, selecciona la nueva pestaña y visualiza todos los toggles agrupados con descripciones simples.
- **Criterio de aceptación:** La pestaña es accesible, persiste los cambios entre sesiones y no altera el funcionamiento de las pestañas existentes.

### REQ-003 — Modo Automático por defecto y Fallback seguro
- **Requisito:** `IF` el usuario no ha modificado la configuración de rendimiento `THEN` el sistema `SHALL` operar en modo Automático por defecto, utilizando aceleración por hardware cuando esté disponible y degradando a software sin errores si no lo está.
- **Escenario:** En un equipo sin aceleración compatible, Keydeck inicia y reproduce fondos y videos en software sin mostrar fallos ni cerrarse.
- **Criterio de aceptación:** 0 cierres inesperados ante ausencia de GPU dedicada o de codificadores por hardware.

### REQ-004 — Reinicio asistido y advertencia de trabajo sin guardar
- **Requisito:** `WHEN` el usuario cambia una opción que requiere reiniciar el motor gráfico `THEN` el sistema `SHALL` mostrar un aviso claro de que el cambio aplica al reiniciar, advertir que guarde su trabajo antes de hacerlo y ofrecer un botón para reiniciar la aplicación.
- **Escenario:** El usuario cambia la preferencia de GPU, ve el aviso de guardar su presentación y pulsa el botón de reinicio.
- **Criterio de aceptación:** El aviso y el botón aparecen solo cuando hay un cambio pendiente que requiere reinicio; los cambios se guardan antes de relanzar.

### REQ-005 — Panel de diagnóstico de hardware y video en vivo
- **Requisito:** `WHILE` la pestaña de Rendimiento y Gráficos esté abierta `SHALL` mostrar el adaptador gráfico activo, el motor gráfico en uso, la ruta detectada de las herramientas de video y las capacidades de hardware disponibles.
- **Escenario:** El usuario abre la pestaña en Windows 11 con una GPU dedicada y ve su nombre, el motor activo y si AV1 por hardware está disponible.
- **Criterio de aceptación:** Los datos mostrados coinciden con el hardware y herramientas reales del sistema en menos de 1 segundo sin bloquear la interfaz.

### REQ-006 — Selección persistente de preferencia de GPU y motor gráfico
- **Requisito:** `WHEN` el usuario selecciona una preferencia de GPU (Automático, Alto Rendimiento o Bajo Consumo) o un motor gráfico `THEN` el sistema `SHALL` persistir la elección y solicitar dicho perfil al iniciar la siguiente sesión.
- **Escenario:** En un portátil con gráficos híbridos, el usuario selecciona Alto Rendimiento, reinicia y el diagnóstico confirma la GPU dedicada activa.
- **Criterio de aceptación:** La preferencia se guarda en disco y se aplica en el arranque siguiente.

### REQ-007 — Fondos dinámicos acelerados por GPU
- **Requisito:** `WHILE` un fondo dinámico animado esté activo en el editor o en presentación y la aceleración GPU de fondos esté habilitada `SHALL` renderizarse íntegramente en GPU sin calcular píxeles por procesador ni subir texturas desde memoria principal en cada cuadro.
- **Escenario:** El usuario abre una diapositiva con fondo animado durante 60 segundos en Windows 11 con GPU dedicada.
- **Criterio de aceptación:** 0 llamadas por segundo al renderizador de fondos en procesador y uso estacionario de CPU ≤ 5% a 60 cuadros por segundo.

### REQ-008 — Paridad visual de fondos dinámicos y fallback a procesador
- **Requisito:** `IF` el renderizado GPU de fondos dinámicos falla al inicializarse o está desactivado por el usuario `THEN` el sistema `SHALL` renderizar el fondo mediante el motor de procesador manteniendo paridad visual en las 7 familias de fondos.
- **Escenario:** Se desactiva el toggle de fondos por GPU y el fondo continúa animándose con la misma apariencia visual.
- **Criterio de aceptación:** Error medio absoluto por canal ≤ 2.0/255 y percentil 99 ≤ 5/255 frente a la referencia en las 7 familias.

### REQ-009 — Descubrimiento determinista de herramientas de video y entorno reproducible
- **Requisito:** `WHEN` Keydeck busca las herramientas externas de video `THEN` el sistema `SHALL` resolverlas en orden determinista (directorio configurado por entorno, carpeta local junto al ejecutable y ruta del sistema) y el repositorio `SHALL` incluir un script de configuración reproducible para desarrolladores.
- **Escenario:** Un desarrollador nuevo ejecuta el script de preparación y Keydeck detecta las herramientas sin configuración manual adicional.
- **Criterio de aceptación:** Resolución consistente en entorno local y empaquetado portable.

### REQ-010 — Reproducción de video acelerada por hardware (incluyendo AV1)
- **Requisito:** `WHEN` se reproduce un video en una diapositiva en Windows con aceleración habilitada `THEN` el sistema `SHALL` intentar decodificación por hardware (compatible con AV1 y H.264) y `IF` falla `THEN` el sistema `SHALL` reintentar automáticamente en software.
- **Escenario:** El usuario reproduce un video AV1 en una presentación; si la decodificación por hardware falla, el video se reproduce igualmente por software sin congelarse.
- **Criterio de aceptación:** Reproducción fluida sin errores visibles ante fallo de hardware.

### REQ-011 — Exportación de video con aceleración por hardware y códecs H.265/AV1
- **Requisito:** `WHEN` el usuario exporta una presentación a video `THEN` el sistema `SHALL` permitir elegir entre H.264, H.265 (HEVC) y AV1 y usar codificación por hardware cuando esté disponible, haciendo fallback automático a software con notificación si el codificador por hardware falla.
- **Escenario:** El usuario selecciona AV1 y exporta una presentación; se genera un archivo MP4 reproducible.
- **Criterio de aceptación:** Exportación exitosa en hardware compatible y fallback limpio en equipos sin soporte.

### REQ-012 — Pausa y reanudación sincronizada de video en Windows
- **Requisito:** `WHEN` el usuario pausa o reanuda un video en reproducción dentro de Windows `THEN` el sistema `SHALL` pausar y reanudar tanto el video como el audio de forma sincronizada mediante control nativo de Windows.
- **Escenario:** El usuario pausa un video con audio a los 5 segundos, espera 3 segundos y reanuda; audio y video continúan desde los 5 segundos sin desfase.
- **Criterio de aceptación:** El audio no continúa sonando en segundo plano mientras el video está pausado.

### REQ-013 — Compilación en la nube y artefacto de prueba descargable
- **Requisito:** `WHEN` se envía código al repositorio o se dispara el flujo de construcción `THEN` el sistema de integración continua `SHALL` compilar Keydeck para Windows y publicar un artefacto ejecutable descargable para pruebas en vivo antes de la versión final.
- **Escenario:** El desarrollador descarga el artefacto de Windows generado en la nube y verifica las nuevas opciones en su equipo con GPU dedicada.
- **Criterio de aceptación:** Flujo de construcción en verde y artefacto ejecutable funcional.

### REQ-014 — No regresión multiplataforma y transparencia en hardware no verificado
- **Requisito:** `WHEN` se ejecuta o compila Keydeck en Linux, macOS o hardware de otros fabricantes no probado localmente `THEN` el sistema `SHALL` conservar su comportamiento previo y etiquetar claramente en diagnóstico cualquier ruta de hardware no verificada localmente.
- **Escenario:** En diagnóstico se muestra una etiqueta de hardware no verificado para rutas de fabricantes distintos al probado localmente.
- **Criterio de aceptación:** Cero regresiones de compilación o ejecución en plataformas no modificadas.

---

## 4. Checklist de Salida (Fase 3.4)
- [x] Bloques A y B de Fase 1 respondidos explícitamente por el usuario.
- [x] Cada requisito usa sintaxis EARS con un único resultado `SHALL` testeable.
- [x] Cero detalles de implementación dentro de `REQ-001`..`REQ-014`.
- [x] Cero marcadores `[NEEDS CLARIFICATION]`.
- [x] Cada requisito tiene escenario y criterios de aceptación medibles.
- [x] Sonda de *grounding* ejecutada y reflejada en `docs/contracts/*.md`.
