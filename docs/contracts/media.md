# Contrato Media / FFmpeg (`docs/contracts/media.md`)

## 1. Línea base actual (verificada en el repositorio)
- Pausa de video ejecuta `Command::new("kill").arg("-STOP")` (solo Unix) `[repo: keynote-linux/crates/kn-ui/src/media.rs:158-164]`.
- Reproducción de video lanza `ffmpeg -threads 0 ... -f rawvideo -pix_fmt rgba -` sin `-hwaccel` `[repo: keynote-linux/crates/kn-ui/src/media.rs:392-403]`.
- Videos web fuerzan `vcodec^=avc1` en `yt-dlp` `[repo: keynote-linux/crates/kn-ui/src/media.rs:714-716]`.
- Exportación de video usa `-c:v libx264` (CPU) `[repo: keynote-linux/crates/kn-app/src/export.rs:560-593]`.

## 2. Resolución determinista de binarios (`ffmpeg`, `ffprobe`, `ffplay`)
- `[contrato: §2.1]` Orden de búsqueda obligatorio:
  1. Variable de entorno `KEYDECK_FFMPEG_DIR` (si existe y contiene el ejecutable).
  2. Subcarpeta `bin/` junto al ejecutable actual (`std::env::current_exe()`).
  3. `PATH` del sistema.
- `[contrato: §2.2]` El script `scripts/setup-dev.ps1` instala/verifica una versión reproducible de FFmpeg con soporte NVENC/NVDEC/D3D11VA/AV1 en Windows.

## 3. Sonda de capacidades HW (cacheada, no bloqueante)
- `[contrato: §3.1]` Al iniciar (en hilo secundario) o bajo demanda en `Settings`, se consultan `ffmpeg -hwaccels` y `ffmpeg -encoders` una sola vez y se cachea el resultado para mostrarlo en el panel de diagnóstico (`d3d11va`, `cuda`, `av1_nvenc`, `hevc_nvenc`, `h264_nvenc`, `av1_amf`, `hevc_amf`, `h264_amf`, `av1_qsv`, `hevc_qsv`, `h264_qsv`, `libx264`, `libx265`).
- `[contrato: §3.2]` Los encoders/decoders de fabricantes no probados localmente (AMD AMF, Intel QSV) se etiquetan `[UNVERIFIED-HW]` en diagnóstico.

## 4. Decodificación y Exportación (incl. AV1)
- `[contrato: §4.1]` **Reproducción:** En modo `Auto`, Windows intenta `-hwaccel d3d11va` (o `cuda` si se selecciona Nvidia). Si `ffmpeg` falla al abrir el stream con `-hwaccel`, reintenta automáticamente en software (CPU).
- `[contrato: §4.2]` **Exportación:** El usuario puede elegir códec (`H.264`, `H.265 / HEVC` o `AV1`) y aceleración (`Auto`, `NVENC`, `AMF`, `QSV`, `Software`). Para H.265 en MP4 se incluye `-tag:v hvc1`. Si el encoder HW seleccionado no está disponible o falla, hace fallback a software (`libx265` / `libsvtav1` / `libx264`) sin colgar la app.

## 5. Pausa y reanudación nativa en Windows
- `[contrato: §5.1]` En `#[cfg(target_os = "windows")]`, pausar/reanudar video y audio sincronizados no invoca `kill -STOP`/`-CONT`; se implementa control nativo de Windows sin alterar la rama Unix existente.
