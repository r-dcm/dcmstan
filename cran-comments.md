## Submission summary

* This is a patch release. We are submitting soon after version 0.1.1 (published 2026-11-30) because it fixes bugs that caused some models to be silently misspecified (e.g., user-specified priors that were ignored), so affected users would get incorrect results without a warning or error.

* This release also removes the dependencies on 'dagitty' and 'ggdag' (and therefore 'V8').

## R CMD check results

0 errors | 0 warnings | 1 note

* cmdstanr is a suggested package not on CRAN. Its availability is indicated in the Additional_repositories field in DESCRIPTION. The cmdstanr package is only utilized in `tests/`, and relevant tests are skipped when run on CRAN.

## Reverse dependencies

We checked the 1 reverse dependency on CRAN (measr 2.1.0) by running R CMD check with this version of dcmstan. There were no new problems.
