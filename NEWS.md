# dcmstan (development version)

## Bug fixes

* Generated quantities now use `softmax()` to calculate class probabilities for posterior predictive model checks (`ppmc = TRUE`) and respondent class probabilities (`probabilities = TRUE`), instead of `exp(x) / exp(log_sum_exp(x))`. The previous code failed to compile with 'rstan' when using RcppEigen >= 0.5.0 on platforms with AVX instructions (stan-dev/rstan#1204). `softmax()` is mathematically equivalent and is also more numerically stable, avoiding `NaN` probabilities when the log joint probabilities for a respondent are very small.

# dcmstan 0.1.2

## Breaking changes

* Penalty coefficients for `ncrum()` models are now named `rstar_{item}_{attribute}` (e.g., `rstar_1_2` instead of `rstar_12`). Previously, two coefficients could have the same name when there were 11 or more attributes, and the generated 'Stan' code would not compile. Because of this change, priors for specific penalty coefficients must be updated to use the new names (#32).

* `get_parameters()` now gives an error for `bayesnet()` models when the attributes in the hierarchy do not match the Q-matrix. Because of this change, measr must be reinstalled from source after updating dcmstan in order to estimate `bayesnet()` models (#31).

* Attribute hierarchies with undirected edges (`--`) now give an informative error, rather than being silently accepted. Hierarchies with invalid syntax also give an informative error.

## Bug fixes that change estimated models

Models affected by any of these fixes should be re-estimated.

* Priors defined with `type = "structural"` are no longer ignored for `unconstrained()` and `hdcm()` structural models in favor of the default prior. The default prior is now defined for the `structural` type, rather than for the `Vc` coefficient. The generated 'Stan' code is unchanged when using the default, but saved measr models that used the default prior will be re-estimated the next time they are requested (#31).

* `bayesnet()` models now match the specified hierarchy when there are 10 or more attributes, or when an attribute name appears inside another attribute name or inside `"att"` (e.g., `a` or `t`) (#31).

* LCDM and C-RUM models with `hdcm()` and 10 or more attributes no longer omit item parameters or use the wrong ones (#31).

## Other improvements and bug fixes

* dcmstan no longer depends on 'dagitty' or 'ggdag' (and therefore 'V8'). Attribute hierarchies are now parsed internally, using the same syntax as before (#18, #20).

* `bayesnet()` without a hierarchy now works when attribute names include characters other than letters, numbers, `_`, and `.` (e.g., accented letters) (#31).

* `get_parameters()` now returns the correct attribute names when there are 10 or more attributes, or when the attribute names look like generic names (e.g., `att1`, `att2`) (#31).

* Priors for specific `bayesnet()` coefficients (e.g., `coefficient = "g2_11"`) are no longer incorrectly rejected (#31).

* `stan_code()` no longer fails with "Can't convert a character vector to a symbol" for LCDM and C-RUM models with `hdcm()` when attributes in the hierarchy have unequal numbers of parents or children (e.g., an attribute that is both converging and diverging) (#28).

# dcmstan 0.1.1

* Model identifiers are read-only after construction, including assignment of the existing value.

* Updated documentation for S7 updates.

# dcmstan 0.1.0

* Initial CRAN submission.
