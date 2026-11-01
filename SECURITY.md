# Security Policy

## Supported versions

Only the latest release tag receives security fixes.

## Reporting

Open a private security advisory on GitHub or contact the maintainers listed in
`alire.toml`. Do not open a public issue for exploitable defects.

## Scope notes

Buffer inputs are length-checked against the declared capacity and overflow is refused
through the `Capacity_Error` exception path. `Alya.Utf8` rejects overlong encodings,
surrogates and scalar values beyond U+10FFFF.
