# ALYA

GPU-accelerated code editor core for the Ada and SPARK ecosystem, written in Ada 2022.
The vision lives in [MANIFESTO.md](MANIFESTO.md); this repository carries the code.

## Status

`0.2.0` — renderer first light (M2 phase 1). The pipeline is: contract-checked gap
buffer, strict UTF-8, cell-grid screen model, embedded 8x8 glyph font and atlas, and a
deterministic RGBA reference rasterizer with clipping, timing and an FPS overlay. The
window layer (Raylib) is the next step; see
[ADR-0001](docs/adr/ADR-0001-renderer-backend.md) for the backend decision and the
measured frame budgets.

## Requirements

- Alire 2.x with a GNAT 13 or newer toolchain (`alr toolchain --select gnat_native gprbuild`)
- Any operating system supported by Alire

## Build and test

```sh
alr build
./bin/alya_tests            core suite: buffer, utf8, properties, throughput
./bin/alya_render_tests     render suite: font, atlas, cells, raster, frames
./bin/alya_bench            M2 gates: cold start and 4K scroll budget
./bin/alya_smoke            built-in smoke demo
./bin/alya_smoke MANIFESTO.md   load a file, time it, exercise cursor edits
./bin/alya_demo out.ppm     render a full editor frame to a P6 PPM image
```

The crate has zero external dependencies, so a bare toolchain works too:

```sh
gprbuild -P alya.gpr
./bin/alya_tests && ./bin/alya_render_tests
```

All contracts (`Pre`, `Post`) are runtime-checked in every build with the default GNAT
assertion policy.

The embedded font is generated, not hand-drawn. To regenerate it (requires Python 3
with Pillow and the DejaVu Sans Mono font):

```sh
python3 tools/gen_font.py src/alya-font.adb
```

## Layout

| Path | Role |
| --- | --- |
| `src/alya-buffers.ads/.adb` | gap buffer core: cursor movement, insertion, deletion, capacity contracts |
| `src/alya-utf8.ads/.adb` | strict UTF-8 validation and scalar counting |
| `src/alya-font.ads/.adb` | embedded 8x8 bitmap font for ASCII 32..126 (generated) |
| `src/alya-cells.ads/.adb` | screen model: cell grid, styles, strings, scrolling |
| `src/alya-atlas.ads/.adb` | glyph atlas: 128x48 monochrome texture, tile mapping, coverage |
| `src/alya-raster.ads/.adb` | reference RGBA rasterizer with per-pixel clipping |
| `src/alya-frames.ads/.adb` | frame timing, rolling FPS, overlay text |
| `src/alya_demo.adb` | composes a styled editor frame and dumps it as P6 PPM |
| `src/alya_bench.adb` | cold start and 4K scroll benchmark with M2 gate checks |
| `src/alya_smoke.adb` | smoke and demo executable |
| `src/alya.ads` | crate identity |
| `tests/alya_tests.adb` | scripted, boundary, property, vector and throughput suites |
| `tests/alya_render_tests.adb` | font, atlas, cells, raster, frames and golden pixel suites |
| `tests/alya-checks.ads/.adb` | minimal check harness used by both suites |
| `tests/alya-randoms.ads/.adb` | seeded xoshiro256** generator for reproducible properties |
| `tools/gen_font.py` | regenerates `src/alya-font.adb` from DejaVu Sans Mono |
| `docs/adr/` | architecture decision records |
| `alire.toml` | Alire crate manifest |
| `alya.gpr` | GNAT project |

## Design notes

- The buffer is a classic gap buffer: constant-time insert, backspace and delete-forward
  at the cursor; linear cursor motion. This matches typing and navigation workloads
  before line maps and rendering arrive in later milestones.
- Capacity exhaustion is a raised exception (`Capacity_Error`). Everything else is a
  machine-checked precondition or postcondition.
- The code contains no comments by policy: precise names, contracts and test labels are
  the documentation. Read `tests/alya_render_tests.adb` after `tests/alya_tests.adb` for
  executable behavior examples.
- The render pipeline keeps the pixel source of truth reproducible: `tools/gen_font.py`
  rasterizes a free font into Ada data, `Alya.Atlas` packs it, and `Alya.Raster` is the
  oracle every GPU path must match. `Alya.Buffers` and `Alya.Utf8` stay inside the
  SPARK-provable subset; the formal proof track is a candidate follow-up after v1.0 in
  the roadmap.
- Property tests drive the buffer, the cell grid and an in-test model through the same
  seeded operation stream and compare them after every operation, so any regression
  reproduces exactly.
- Benchmarks assert the roadmap gates, not vanity numbers: `alya_bench` fails its exit
  status when the cold start or the 4K scroll budget regresses.

## Contributing

See [CONTRIBUTING.md](CONTRIBUTING.md). Patches must keep the zero-comment policy, keep
both suites green and include test coverage for any behavior change.

## License

MIT — see [LICENSE](LICENSE).
