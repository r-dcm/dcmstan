# Changelog

## dcmstan (development version)

- dcmstan no longer depends on ‘dagitty’ or ‘ggdag’ (and therefore
  ‘V8’). Attribute hierarchies are now parsed internally, using the same
  syntax as before ([\#18](https://github.com/r-dcm/dcmstan/issues/18),
  [\#20](https://github.com/r-dcm/dcmstan/issues/20)).

- Attribute hierarchies with undirected edges (`--`) now give an
  informative error, rather than being silently accepted, and
  hierarchies with invalid syntax now give an informative error message.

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
