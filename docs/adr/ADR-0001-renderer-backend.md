# ADR-0001: Renderer backend architecture

- Status: Accepted (M2 phase 1, headless)
- Date: 2026-11-02
- Deciders: ALYA core team

## Context

The M2 milestone ("Renderer First Light") exists to retire the biggest technical
risk of the project: text rendering for a GPU-accelerated editor built from pure
Ada. The roadmap scope for M2 is a window and event loop, font rasterization, a
glyph atlas, an immediate Latin text path and an FPS overlay, with the binding
decision recorded as an architecture decision record. Themes, CJK and RTL
shaping, ligatures and UI chrome are explicitly out of scope.

Two binding candidates were considered: Raylib and SDL2. Both are C libraries,
both are licensed permissively, and neither has an official Ada binding, so any
choice implies a thin C import layer owned by this repository.

## Decision

The renderer is split into two layers with a hard contract between them.

Layer 1 — backend-free pixel pipeline, shipped in v0.2.0:

- `Alya.Font` embeds an 8x8 bitmap font for ASCII 32..126, generated from
  DejaVu Sans Mono by `tools/gen_font.py`, so the pixel source of truth is
  reproducible from a free font file.
- `Alya.Cells` holds the screen model: a col/row grid of (character, fg, bg)
  cells with clear, put, put-string, fill-row and scroll operations.
- `Alya.Atlas` packs all 95 glyphs into a 128x48 monochrome texture (16 tiles
  per row, 8x8 tiles) with a pure coverage query, ready for GPU upload.
- `Alya.Raster` is the reference rasterizer: it turns a cell screen into an
  RGBA frame with per-pixel clipping. It defines the expected pixels.
- `Alya.Frames` measures frame durations, keeps a 60-frame rolling window and
  formats the FPS overlay text.

Layer 1 is pure Ada 2022 with zero external dependencies, deterministic and
testable in a headless CI container.

Layer 2 — window, event loop and present path (M2 phase 2, next step):
Raylib is selected over SDL2. Rationale: its C API is roughly an order of
magnitude smaller, it bundles windowing plus OpenGL loading in one library, it
is MIT licensed, and community Ada bindings already exist as a starting point.
The integration shape is fixed: upload `Alya.Atlas` as an alpha texture, draw
one textured quad per visible cell, and present. The GPU path must reproduce
the reference rasterizer's pixels; `tests/alya_render_tests.adb` already
encodes those expectations as golden checks.

## Fallback plan

If the Raylib binding effort stalls: switch layer 2 to SDL2, keeping the same
upload-and-quad contract. If both stall: present the software-rendered frame
through a minimal framebuffer blit (X11/Wayland window copy or the Linux
framebuffer device). Layer 1 and the test suite are unaffected by any of the
three outcomes.

## Measured reference numbers

GNAT 14.2.1, gprbuild 22.0.1, `-O2`, Linux x86_64, containerized CI-class CPU,
`./bin/alya_bench`, v0.2.0:

- Cold start, first editable 4K frame (alloc + page + raster), median of 20
  runs: 8.5 ms. Gate: < 100 ms. PASS.
- Sustained scroll of a 1 MiB buffer in a 3840x2160 frame, 300 frames:
  min 8.4 ms, median 8.5 ms, max 11.7 ms per frame, rolling 117 FPS.
  Gate: < 16.6 ms (60 FPS). PASS.
- 1080p full frame (clear + raster): about 2.0 ms.

These numbers are the software reference path; they prove the pipeline fits the
frame budget before any GPU work.

## Consequences

Open until layer 2 lands: keystroke-to-photon p99 < 5 ms (needs instrumented
swap timestamps) and the 30-minute rendering soak. A follow-up ADR will record
the swap-timestamp measurements and any deviation between the GPU path and the
reference raster. Keeping `Alya.Raster` in the tree is permanent: it is the
oracle for GPU-path regressions and the emergency present path.
