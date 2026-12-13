# Especificación SDD — Iteración 1.2: Live Video Windows (Fidelidad, Liberación Segura y Controles GPU)

**Estado:** Aprobada  
**Fecha:** 2026-12-13  
**Alcance:** Keydeck Desktop Windows (`kn-ui`, `kn-app`) sin alterar el comportamiento en Linux ni macOS ni modificar el formato `.key`.

---

## Requisitos EARS

- **REQ-120 (Fidelidad de frames en Windows Live Video):**  
  Cuando la vista previa o presentación en Windows capture video de una cámara, cada frame entregado al renderizador deberá preservar sus canales de color originales, opacidad completa (`Alpha = 255`) y alineación espacial exacta, sin desplazamientos de bytes ni divisiones verticales.

- **REQ-121 (Liberación automática de cámara):**  
  Cuando el usuario elimine todos los objetos Live Video de la diapositiva activa, cambie a una diapositiva sin Live Video, inicie el modo Presentación (Play), cambie o cierre una pestaña de documento, o cierre la aplicación, el sistema deberá liberar de inmediato el dispositivo de cámara activo en el editor.

- **REQ-122 (Estado explícito y desconexión manual):**  
  En el panel de Live Video, el sistema deberá mostrar si la cámara está activa o desconectada y ofrecer una acción explícita para desconectar o volver a conectar la vista previa de forma segura.

- **REQ-123 (Controles de apariencia GPU externos al `.key`):**  
  El panel de Live Video deberá permitir configurar espejo horizontal (`Mirror`), zoom (`1.0x`–`3.0x`) y máscara de forma (`Rectangle`, `Rounded` con radio ajustable, `Circle`), aplicándose de forma idéntica en el Editor, en Presentación y en la vista de Presentador sin modificar los archivos `.key`.

- **REQ-124 (Persistencia confiable en Windows):**  
  Las preferencias locales de Keydeck en Windows deberán guardarse y cargarse desde el directorio de configuración del usuario, funcionando tanto en ejecución portátil como en instalaciones de solo lectura (`Program Files`).

- **REQ-125 (No regresión multiplataforma):**  
  La captura de cámara en Linux (V4L2) y la resolución de rutas de configuración en Linux y macOS deberán permanecer intactas.
