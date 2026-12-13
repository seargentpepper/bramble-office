# Reporte de Iteración 1.2 — Live Video Windows

**Fecha:** 2026-12-13  
**Estado:** Implementado (pendiente de compilación y pruebas en GitHub Actions — Plan A)

## Cambios realizados

1. **`keynote-linux/crates/kn-ui/src/media.rs` (`T-121`):**
   - Añadido `read_bmp_frame` con resincronización automática ante bytes espurios en `stdout`, validación de cabecera BMP y conversión BGR/BGRA → RGBA con `Alpha = 255`.
   - `camera_worker` en Windows usa `-f image2pipe -vcodec bmp -pix_fmt bgr24 -` con `setsar=1`; Linux V4L2 permanece sin cambios.
   - Añadidos 4 tests unitarios (`bmp_frame_*`).

2. **`keynote-linux/crates/kn-app/src/settings.rs` (`T-122`):**
   - Corregido `path()` en Windows (`APPDATA` → `USERPROFILE\.config`).
   - Añadidos `live_mirror`, `live_zoom`, `live_mask`, `live_corner_radius` y `live_video_style()` (externos al `.key`), más test unitario `live_video_settings_round_trip_and_clamp`.

3. **`keynote-linux/crates/kn-app/src/builds.rs`, `canvas.rs`, `play.rs` (`T-123`):**
   - Añadidos `LiveVideoMask`, `LiveVideoStyle`, `live_video_polygon`, `live_video_uv`, `draw_live_video_local` y `draw_live_video` con 2 tests unitarios.
   - Integrados en Editor (`canvas.rs`), Presentación y Presenter Display (`play.rs`).

4. **`keynote-linux/crates/kn-app/src/app.rs`, `inspector.rs` (`T-124`):**
   - Liberación de `live_cam` en `canvas.rs` (`lives.is_empty()`), `start_play`, `close_tab`, `restore` y `on_exit`.
   - Añadido indicador de estado, botón `Disconnect Camera` / `Connect` y controles `Appearance` en `live_video_panel`.

## Verificación
- **Plan A (Cloud-only):** No se ejecutaron comandos `cargo` en local. La compilación, `cargo test --workspace` y el empaquetado de `Keydeck-windows-x86_64.zip` se ejecutarán en GitHub Actions al hacer push.
