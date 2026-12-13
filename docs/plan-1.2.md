# Plan Técnico SDD — Iteración 1.2

**Estado:** Aprobado  
**Referencias:** `[spec: docs/spec-1.2.md]` · `[contrato: docs/contracts/perf.md]` · `[repo: keynote-linux/]`

---

## Diseño Técnico

1. **Captura Windows con framing BMP (`[repo: keynote-linux/crates/kn-ui/src/media.rs]`):**
   - Sustituir `-f rawvideo -pix_fmt rgba -` en Windows por `-f image2pipe -vcodec bmp -pix_fmt bgr24 -` con `setsar=1`.
   - Implementar `read_bmp_frame` con resincronización automática ante cualquier byte espurio en `stdout`, validando cabecera `"BM"` (`dib_size >= 40`, `planes == 1`, `compression == 0`, `bpp` 24/32, dimensiones exactas) y convirtiendo BGR/BGRA a RGBA con `Alpha = 255` fijo.
   - Mantener Linux V4L2 (`#[cfg(not(target_os = "windows"))]`) intacto.

2. **Persistencia Windows y preferencias Live Video (`[repo: keynote-linux/crates/kn-app/src/settings.rs]`):**
   - Corregir `path()` en `#[cfg(target_os = "windows")]` para usar `APPDATA` (con fallback a `USERPROFILE\.config`).
   - Añadir `live_mirror`, `live_zoom`, `live_mask` y `live_corner_radius` a `Settings` (externo al `.key`) y exponer `Settings::live_video_style()`.

3. **Renderizador GPU de Live Video (`[repo: keynote-linux/crates/kn-app/src/builds.rs]`, `canvas.rs`, `play.rs`):**
   - Definir `LiveVideoMask` (`Rect`, `Rounded`, `Circle`) y `LiveVideoStyle`.
   - Construir malla texturizada (`egui::Mesh`) en GPU con `live_video_polygon` y `live_video_uv` (aspect-fill + zoom + mirror).
   - Usar el mismo renderizador en `canvas::live_video_preview`, `play::draw_slides` y `play::presenter_ui`.

4. **Ciclo de vida seguro e Inspector (`[repo: keynote-linux/crates/kn-app/src/canvas.rs]`, `app.rs`, `inspector.rs`):**
   - Liberar `app.live_cam = None` cuando `lives.is_empty()`, en `start_play`, `close_tab`, `restore` y `on_exit`.
   - Añadir indicador de estado (`Camera active` / `Camera disconnected`), botón `Disconnect Camera` / `Connect` y controles `Appearance` en `live_video_panel`.

---

## Trazabilidad

| Requisito | Archivo(s) | Verificación |
|---|---|---|
| REQ-120 | `kn-ui/src/media.rs` | Tests unitarios BMP + prueba en vivo Win11 |
| REQ-121 | `kn-app/src/canvas.rs`, `app.rs` | Revisión de ciclo de vida + prueba en vivo Win11 |
| REQ-122 | `kn-app/src/inspector.rs` | Inspección UI + prueba en vivo Win11 |
| REQ-123 | `kn-app/src/builds.rs`, `canvas.rs`, `play.rs`, `inspector.rs` | Tests unitarios UV/polígono + Editor/Play Win11 |
| REQ-124 | `kn-app/src/settings.rs` | Test unitario round-trip + `APPDATA` en Windows |
| REQ-125 | `kn-ui/src/media.rs`, `kn-app/src/settings.rs` | `#[cfg(target_os = "windows")]` aislado + CI |
