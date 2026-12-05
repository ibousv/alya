# Changelog

All notable changes to ALYA are documented in this file.

The format is based on Keep a Changelog, and this project adheres to Semantic
Versioning.

## 0.2.0 - 2026-11-02

### Added

- Cell-grid screen model `Alya.Cells` with styles, strings, row fill and scrolling.
- Embedded 8x8 bitmap font `Alya.Font` for ASCII 32..126, generated from DejaVu Sans
  Mono by `tools/gen_font.py`.
- Glyph atlas `Alya.Atlas`: 128x48 monochrome texture, tile mapping and coverage query.
- Reference RGBA rasterizer `Alya.Raster` with per-pixel clipping and style colors.
- Frame timing `Alya.Frames`: rolling 60-frame window, FPS counter, overlay text.
- Render test suite `tests/alya_render_tests.adb`: font coverage, atlas mapping, cell
  property model, golden pixels, origin and clipping, determinism, frame timing,
  1080p and 4K throughput.
- Benchmark executable `alya_bench` asserting the M2 headless gates: cold first 4K
  frame median 8.5 ms (gate < 100 ms) and sustained 1 MiB scroll at 4K median 8.5 ms
  per frame, 117 FPS (gate < 16.6 ms).
- ADR-0001: renderer backend split, Raylib selected for the window layer, SDL2 and
  framebuffer blit recorded as fallbacks.

### Changed

- Build uses `-O2` so the reference rasterizer is measured at production speed.
- Character comparison overload added to the `Alya.Checks` harness.

## 0.1.0 - 2026-11-02

### Added

- Gap buffer core `Alya.Buffers` with cursor movement, insertion, forward and backward
  deletion and explicit capacity contracts.
- Strict UTF-8 validator and scalar counter `Alya.Utf8`.
- Deterministic seeded generator `Alya.Randoms` and minimal check harness `Alya.Checks`.
- Property, boundary, vector and throughput suites in `tests/alya_tests.adb`.
- Alire crate manifest, GNAT project, CI workflow and FOSS governance files.
