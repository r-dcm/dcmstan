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

- Fixed priors defined with `type = "structural"`, which were ignored
  for
  [`unconstrained()`](https://dcmstan.r-dcm.org/dev/reference/structural-model.md)
  and
  [`hdcm()`](https://dcmstan.r-dcm.org/dev/reference/structural-model.md)
  structural models in favor of the default prior. Models estimated with
  such a prior should be re-estimated. The default prior is now defined
  for the `structural` type, rather than for the `Vc` coefficient. The
  generated ‘Stan’ code is unchanged when using the default, but saved
  measr models that used the default prior will be re-estimated the next
  time they are requested
  ([\#31](https://github.com/r-dcm/dcmstan/issues/31)).

- Fixed
  [`bayesnet()`](https://dcmstan.r-dcm.org/dev/reference/structural-model.md)
  models that did not match the specified hierarchy when there were 10
  or more attributes, or when an attribute name appeared inside another
  attribute name or inside “att” (e.g., `a` or `t`). Models with these
  features should be re-estimated
  ([\#31](https://github.com/r-dcm/dcmstan/issues/31)).

- Fixed LCDM and C-RUM models with
  [`hdcm()`](https://dcmstan.r-dcm.org/dev/reference/structural-model.md)
  and 10 or more attributes, which could omit item parameters or use the
  wrong ones. Models with these features should be re-estimated
  ([\#31](https://github.com/r-dcm/dcmstan/issues/31)).

- [`get_parameters()`](https://dcmstan.r-dcm.org/dev/reference/get_parameters.md)
  now returns the correct attribute names when there are 10 or more
  attributes, or when the attribute names look like generic names (e.g.,
  `att1`, `att2`) ([\#31](https://github.com/r-dcm/dcmstan/issues/31)).

- Priors for specific
  [`bayesnet()`](https://dcmstan.r-dcm.org/dev/reference/structural-model.md)
  coefficients (e.g., `coefficient = "g2_11"`) are no longer incorrectly
  rejected ([\#31](https://github.com/r-dcm/dcmstan/issues/31)).

- [`bayesnet()`](https://dcmstan.r-dcm.org/dev/reference/structural-model.md)
  without a hierarchy now works when attribute names include characters
  other than letters, numbers, `_`, and `.` (e.g., accented letters)
  ([\#31](https://github.com/r-dcm/dcmstan/issues/31)).

- [`get_parameters()`](https://dcmstan.r-dcm.org/dev/reference/get_parameters.md)
  now gives an error for
  [`bayesnet()`](https://dcmstan.r-dcm.org/dev/reference/structural-model.md)
  models when the attributes in the hierarchy do not match the Q-matrix.
  Because of this change, measr must be reinstalled from source after
  updating dcmstan in order to estimate
  [`bayesnet()`](https://dcmstan.r-dcm.org/dev/reference/structural-model.md)
  models ([\#31](https://github.com/r-dcm/dcmstan/issues/31)).

- Penalty coefficients for
  [`ncrum()`](https://dcmstan.r-dcm.org/dev/reference/measurement-model.md)
  models are now named `rstar_{item}_{attribute}` (e.g., `rstar_1_2`
  instead of `rstar_12`). Previously, two coefficients could have the
  same name when there were 11 or more attributes, and the generated
  ‘Stan’ code would not compile. Because of this change, priors for
  specific penalty coefficients must be updated to use the new names
  ([\#32](https://github.com/r-dcm/dcmstan/issues/32)).

## dcmstan 0.1.1

CRAN release: 2026-11-30

- Model identifiers are read-only after construction, including
  assignment of the existing value.

- Updated documentation for S7 updates.

## dcmstan 0.1.0

CRAN release: 2025-11-24

- Initial CRAN submission.
