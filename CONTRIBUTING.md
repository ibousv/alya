# Contributing

## Workflow

1. Fork the repository and create a topic branch.
2. `alr build && ./bin/alya_tests && ./bin/alya_render_tests && ./bin/alya_bench`
   must pass before every push.
3. Keep changes narrow; every behavior change ships with new checks in
   `tests/alya_tests.adb`.
4. Open a pull request with a short rationale and the milestone it belongs to.
5. Sign off commits (`git commit -s`) to certify the Developer Certificate of Origin.

## Source rules

- No comments in source files. Use precise names, contracts (`Pre`, `Post`) and test
  labels instead; the test suite is the executable specification.
- Ada 2022. Everything under `src/alya-buffers*` and `src/alya-utf8*` stays inside the
  SPARK-provable subset.
- Warnings are enabled project-wide (`-gnatwa` in `alya.gpr`); fix warnings rather than
  suppressing them.
- Determinism first: any randomized check must be seeded through `Alya.Randoms` so a
  failure reproduces bit for bit on any machine.
- No external dependencies in v0.x. If a dependency becomes unavoidable, raise it in an
  issue before adding it to `alire.toml`.

## Reporting issues

Include the Alire version, the GNAT target, the failing check label and the seed if the
failure involves randomized tests.

## License

By contributing you agree that your contributions are licensed under the MIT license of
this repository.
