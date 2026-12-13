# Tareas SDD — Iteración 1.2

**Estado:** En ejecución (Plan A: compilación y tests exclusivamente en GitHub Actions)

- [ ] **T-121** (`REQ-120`, `REQ-125`): Implementar `read_bmp_frame` + `camera_worker` BMP `image2pipe` en Windows y tests unitarios en `keynote-linux/crates/kn-ui/src/media.rs`.
- [ ] **T-122** (`REQ-124`, `REQ-125`): Corregir `settings::path()` en Windows (`APPDATA`) y añadir `live_mirror`, `live_zoom`, `live_mask`, `live_corner_radius` + tests en `keynote-linux/crates/kn-app/src/settings.rs`.
- [ ] **T-123** (`REQ-123`): Añadir `LiveVideoStyle`, `LiveVideoMask`, `draw_live_video_local` y `draw_live_video` en `builds.rs` + tests, e integrarlos en `canvas.rs` y `play.rs`.
- [ ] **T-124** (`REQ-121`, `REQ-122`, `REQ-123`): Liberar `live_cam` en `canvas.rs` (`lives.is_empty()`), `app.rs` (`start_play`, `close_tab`, `restore`, `on_exit`) y añadir estado/botón de desconexión + controles `Appearance` en `inspector.rs`.
- [ ] **T-125**: Actualizar `CHANGELOG.md`, `docs/debt-register.md` y crear `docs/reports/iteration-1.2.md`.
