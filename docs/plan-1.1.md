# Plan Técnico — Keydeck Desktop (Iteración 1.1)

## 0. Restricciones Globales
- **Verificación en la nube (Plan A):** Cero compilación local; toda prueba y build corre en GitHub Actions `[spec: REQ-115]`.
- **Compatibilidad `Program Files` y Portable:** Todas las escrituras de caché/temporales permanecen en `%TEMP%` / `%LOCALAPPDATA%` / `%APPDATA%`, nunca junto al ejecutable `[repo: keynote-linux/crates/kn-app/src/export.rs:476]`, `[repo: keynote-linux/crates/kn-app/src/play.rs:1918]`, `[repo: keynote-linux/crates/kn-ui/src/media.rs:296-303]`.

## 1. Anclas y Hallazgos (*Grounding*)
- Empaquetado Windows en CI: `[repo: .github/workflows/build.yml:22-50]`
- Resolución determinista `<exe_dir>/bin/`: `[repo: keynote-linux/crates/kn-ui/src/media.rs:46-52]`
- Falta sincronizar códec en `ExportState::show`: `[repo: keynote-linux/crates/kn-app/src/export.rs:194-199]`
- Notificación y cadena de encoders en `export.rs`: `[repo: keynote-linux/crates/kn-app/src/export.rs:228-255]`, `[repo: keynote-linux/crates/kn-app/src/export.rs:665-726]`
- Llamadas crudas `Command::new("ffmpeg")`: `[repo: keynote-linux/crates/kn-app/src/play.rs:2018]`, `[repo: keynote-linux/crates/kn-app/src/mediabrowser.rs:138]`
- Diagnóstico con contador de frames y perfil sin FFmpeg: `[repo: keynote-linux/crates/kn-app/src/settings.rs:358-560]`
- Live Video (solo Linux `/sys/class/video4linux` y `-f v4l2`): `[repo: keynote-linux/crates/kn-ui/src/media.rs:815-880]`, `[repo: keynote-linux/crates/kn-app/src/inspector.rs:271-299]`

## 2. Arquitectura de Cambios
1. **Empaquetado FFmpeg en Windows (`.github/workflows/build.yml`):**
   - Descargar `ffmpeg-master-latest-win64-gpl.zip` (BtbN/FFmpeg-Builds), copiar `ffmpeg.exe`, `ffprobe.exe`, `ffplay.exe` a `out/keydeck/bin/`, verificar encoders (`av1_nvenc`, `hevc_nvenc`, `h264_nvenc`, `libx264`) y comprimir `dist/Keydeck-windows-x86_64.zip` `[spec: REQ-110]`.
2. **Diagnóstico limpio y pestañas en una fila (`kn-app/src/settings.rs`):**
   - En `classify_gpu_profile`: si `media.is_none_or(|m| m.ffmpeg_path.is_none())`, mostrar `"Dedicated NVIDIA GPU (FFmpeg not found — video codecs not probed) — {name}"` `[spec: REQ-111]`.
   - Mostrar estado estático `"GPU WGSL active"` sin contador incremental de cuadros `[spec: REQ-111]`.
   - Ajustar ancho de `fitted_window` a `620.0` y agrupar líneas técnicas en `ui.collapsing("Technical video details", ...)` para mantener las 7 pestañas en una fila `[spec: REQ-111]`.
3. **Exportación fiable (`kn-app/src/export.rs`):**
   - Añadir `synced: bool` en `ExportState` (reseteado en `ExportState::show`) para sincronizar `app.export.codec = ExportCodec::from_key(&app.settings.export_codec)` al abrir el diálogo `[spec: REQ-112]`.
   - Añadir `pix_fmt: &'static str` (`"nv12"` para `*_qsv`/`*_amf`, `"yuv420p"` para `*_nvenc`/`libx264`/`libx265`/`libsvtav1`) y `human_label(&self) -> String` en `EncoderAttempt` `[spec: REQ-114]`.
   - Retornar `Result<String, String>` desde `encode_frames_with_options` y `encode_with_options` para que `poll_encoding` muestre `"Exported to <archivo> (<códec · motor>)"` `[spec: REQ-114]`.
4. **Resolución uniforme (`kn-app/src/play.rs`, `kn-app/src/mediabrowser.rs`):**
   - Reemplazar `Command::new("ffmpeg")` en `play.rs:2018` y `mediabrowser.rs:138` por `Command::new(kn_ui::media::resolve_tool("ffmpeg"))` + `kn_ui::no_console` `[spec: REQ-113]`.
5. **Live Video Windows vía DirectShow (`kn-ui/src/media.rs`, `kn-app/src/inspector.rs`, `kn-app/src/app.rs`):**
   - Parser puro `parse_dshow_cameras(stderr: &str) -> Vec<(String, String)>` para dispositivos `(video)` y secciones `DirectShow video devices` (ignorando `(audio)` y `Alternative name`).
   - Enumeración asíncrona cacheada en Windows (`start_camera_probe()`, `refresh_cameras()`) con `ffmpeg -hide_banner -list_devices true -f dshow -i dummy` + `no_console`, disparada al arrancar y bajo demanda con botón `"Refresh"` en `live_video_panel`.
   - En `#[cfg(target_os = "windows")]`, `camera_device()` devuelve `String::new()` si no hay cámaras y `camera_worker()` captura con `-f dshow -rtbufsize 100M -i video=<device>`; Linux (`v4l2`) queda intacto `[spec: REQ-116]`.

## 3. Matriz de Trazabilidad
| REQ | Criterio | Sección Plan | Tarea |
|---|---|---|---|
| `REQ-110` | FFmpeg empaquetado en `bin/` (portable y `Program Files`) | §2.1 | `T-101`, `T-104`, `T-106` |
| `REQ-111` | Sin contador de frames, mensaje sin FFmpeg, pestañas en 1 fila | §2.2 | `T-102` |
| `REQ-112` | Códec por defecto sincronizado al abrir Export | §2.3 | `T-103` |
| `REQ-113` | Cero llamadas crudas a `ffmpeg` | §2.4 | `T-104`, `T-105` |
| `REQ-114` | `pix_fmt` compatible + notificación sencilla de encoder/fallback | §2.3 | `T-103` |
| `REQ-115` | Verificación en GitHub Actions sin compilar en local | §0 | `T-101`, `T-106` |
| `REQ-116` | Live Video Windows (cámaras físicas/virtuales) sin bloquear UI | §2.5 | `T-105`, `T-106` |
