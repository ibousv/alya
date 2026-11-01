# ALYA

GPU-accelerated code editor core for the Ada and SPARK ecosystem, written in Ada 2022.
The vision lives in [MANIFESTO.md](MANIFESTO.md); this repository carries the code.

## Status

`0.1.0` — foundation milestone (M1). The scope is deliberately narrow: a correct, fast,
contract-checked gap buffer with deterministic property tests. Rendering, language
intelligence and Alire-native UI integration land in later milestones of the roadmap.

## Requirements

- Alire 2.x with a GNAT 13 or newer toolchain (`alr toolchain --install gnat_native gprbuild`)
- Any operating system supported by Alire

## Build and test

```sh
alr build
./bin/alya_tests            full suite: scripted, boundary, property, vector, throughput
./bin/alya_smoke            built-in smoke demo
./bin/alya_smoke MANIFESTO.md   load a file, time it, exercise cursor edits
```

The crate has zero external dependencies, so a bare toolchain works too:

```sh
gprbuild -P alya.gpr
./bin/alya_tests
```

All contracts (`Pre`, `Post`) are runtime-checked in every build with the default GNAT
assertion policy.

## Layout

| Path | Role |
| --- | --- |
| `src/alya-buffers.ads/.adb` | gap buffer core: cursor movement, insertion, deletion, capacity contracts |
| `src/alya-utf8.ads/.adb` | strict UTF-8 validation and scalar counting |
| `src/alya_smoke.adb` | smoke and demo executable |
| `src/alya.ads` | crate identity |
| `tests/alya_tests.adb` | scripted, boundary, property, vector and throughput suites |
| `tests/alya-checks.ads/.adb` | minimal check harness used by the suite |
| `tests/alya-randoms.ads/.adb` | seeded xoshiro256** generator for reproducible properties |
| `alire.toml` | Alire crate manifest |
| `alya.gpr` | GNAT project |

## Design notes

- The buffer is a classic gap buffer: constant-time insert, backspace and delete-forward
  at the cursor; linear cursor motion. This matches typing and navigation workloads
  before line maps and rendering arrive in later milestones.
- Capacity exhaustion is a raised exception (`Capacity_Error`). Everything else is a
  machine-checked precondition or postcondition.
- The code contains no comments by policy: precise names, contracts and test labels are
  the documentation. Read `tests/alya_tests.adb` first for executable behavior examples.
- `Alya.Buffers` and `Alya.Utf8` are written in the SPARK-provable subset: no access
  types, no controlled types, no functions with side effects. gnatprove integration is
  scheduled for the v0.2 milestone.
- Property tests drive the buffer and an unbounded-string model through the same seeded
  operation stream and compare them after every operation, so any regression reproduces
  exactly.

## Contributing

See [CONTRIBUTING.md](CONTRIBUTING.md). Patches must keep the zero-comment policy, keep
the suite green and include test coverage for any behavior change.

## License

MIT — see [LICENSE](LICENSE).
