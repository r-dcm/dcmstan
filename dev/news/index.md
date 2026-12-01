# Changelog

## dcmstan (development version)

- Fixed
  [`stan_code()`](https://dcmstan.r-dcm.org/dev/reference/stan_code.md)
  for LCDM and C-RUM models with
  [`hdcm()`](https://dcmstan.r-dcm.org/dev/reference/structural-model.md)
  when attributes in the hierarchy have unequal numbers of parents or
  children (e.g., an attribute that is both converging and diverging),
  which previously errored with “Can’t convert a character vector to a
  symbol.”

## dcmstan 0.1.1

CRAN release: 2026-11-30

- Model identifiers are read-only after construction, including
  assignment of the existing value.

- Updated documentation for S7 updates.

## dcmstan 0.1.0

CRAN release: 2025-11-24

- Initial CRAN submission.
