# Changelog

All notable changes to ALYA are documented in this file.

The format is based on Keep a Changelog, and this project adheres to Semantic
Versioning.

## Unreleased

## 0.1.0 - 2026-11-02

### Added

- Gap buffer core `Alya.Buffers` with cursor movement, insertion, forward and backward
  deletion and explicit capacity contracts.
- Strict UTF-8 validator and scalar counter `Alya.Utf8`.
- Deterministic seeded generator `Alya.Randoms` and minimal check harness `Alya.Checks`.
- Property, boundary, vector and throughput suites in `tests/alya_tests.adb`.
- Alire crate manifest, GNAT project, CI workflow and FOSS governance files.
