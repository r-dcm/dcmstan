## R CMD check results

0 errors | 0 warnings | 2 note

* This is a patch release for compatibility with S7 1.0.0.

* This is a resubmission now that S7 1.0.0 binaries are available for Windows r-devel.

* cmdstanr is a suggested package not on CRAN. Its availability is indicated in the Additional_repositories field in DESCRIPTION. The cmdstanr package is only utilized in `tests/`, and relevant tests are skipped when run on CRAN.
