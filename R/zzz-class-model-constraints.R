#' Scoring model constraint definitions for diagnostic classification models
#'
#' The scoring model constraint defines the expected attribute mastery
#' classifications for certain item response patterns. The currently supported
#' options for scoring model constraints are:
#' `r print_choices(names(cnst_choices()), sep = "; ", last = "; and ")`.
#' See details for additional information on each constraint.
#'
#' @param constraints A data frame specifying the expected attribute mastery
#'   classifications for item response patterns. Each row defines a constraint
#'   for a single attribute mastery classification and must contain the
#'   following columns:
#'   \describe{
#'    \item{attribute}{A character column identifying the attribute for which
#'    the classification is specified (e.g., "att1").}
#'    \item{classification}{An integer column specifying the expected mastery
#'    classification for the attribute. A value of 1L indicates mastery, whereas
#'    0L indicates non-mastery.}
#'    \item{item columns}{One column for each item response included in the
#'    response pattern. Each column contains integer values indicating the item
#'    response (e.g., 0L or 1L), and missing values must be denoted using NA.
#'    These columns identify the item response pattern associated with the
#'    expected attribute mastery classification. The item column names must
#'    match those listed in the Q-matrix.}
#'   }
#'   The `attribute` and `classification` columns specify the expected mastery
#'   classification status for the corresponding attribute and item response
#'   pattern. For example, a row with `attribute = 1L` and `classification = 1L`
#'   indicates that the item response pattern specified in that row is expected
#'   to yield a mastery of attribute 1.
#'
#' @param thresholds A data frame specifying the posterior mastery probability
#'   thresholds associated with the expected attribute mastery classifications.
#'   The data frame must contain the following columns:
#'   \describe{
#'    \item{classification}{An integer column specifying the expected mastery
#'    classification for the attribute. A value of 1L indicates mastery, whereas
#'    0L indicates non-mastery.}
#'    \item{tau}{A numeric column specifying the posterior mastery
#'    probability threshold associated with the classification. Values must lie
#'    between 0 and 1.}
#'   }
#'   The `classification` values associate each threshold with the corresponding
#'   expected mastery status in the `constraints` data frame. For example,
#'   setting `tau=0.7` for `classification=1L` indicates that the
#'   posterior mastery probability is expected to exceed 0.8 for response
#'   patterns associated with mastery. Setting `tau=0.3` for
#'   `classification=0L` indicates that the posterior mastery probability is
#'   expected to fall below 0.3 for response patterns associated with
#'   non-mastery.
#'
#' @returns A scoring model constraint object.
#'
#' @details
#' The posterior space constraints method estimates attribute mastery
#' probabilities for all combinations of model parameter values. The method
#' down weights unexpected attribute mastery classifications so the posterior
#' space is limited to attribute mastery classifications that are consistent
#' with a classifications expected for certain item response patterns.
#'
#' The default specification does not constrain attribute mastery
#' classifications.
#'
#' @name scoring-constraint
#' @seealso [Scoring constraints][scoring-constraint].
#' @export
#'
#' @examples
#' none()
#'
#' posterior(
#'   constraints = tibble::tibble(
#'     attribute = c("att1", "att1"),
#'     classification = c(1L, 0L),
#'     item1 = c(1L, 0L),
#'     item2 = c(1L, 0L),
#'     item3 = c(1L, 0L)
#'   ),
#'   thresholds = tibble::tibble(
#'     classification = c(1L, 0L),
#'     tau = c(0.70, 0.30)
#'   )
#' )
#'
#' @rdname scoring-constraint
#' @export
none <- function() {
  NONE(constraint = "none")
}
#' @rdname scoring-constraint
#' @export
posterior <- function(
    constraints,
    thresholds
) {

  cleaned_constraints <- clean_constraints(
    constraints = constraints,
    thresholds = thresholds
  )

  POSTERIOR(constraint = "posterior",
            constraint_args = list(
              patterns = cleaned_constraints$patterns,
              constraints = cleaned_constraints$constraints
            ))

}


# Define scoring model constraint classes --------------------------------------
#' S7 class for scoring model constraints
#'
#' @param constraint The type of scoring model constraint to be used. Must be
#'   one of `r print_choices(cnst_choices())`.
#' @param constraint_args A named list of arguments to be passed on to helper
#'   functions corresponding to stan_data() and stan_code() functions.
#'
#' @noRd
scoring <- S7::new_class(
  "scoring",
  package = "dcmstan",
  properties = list(
    constraint = S7::new_property(
      class = S7::class_character,
      validator = function(value) {
        opts <- cli::cli_vec(cnst_choices(), style = list("vec-last" = ", or "))
        err <- cli::cli_fmt(cli::cli_text(
          "must be one of {.val {opts}}, ",
          "not {.val {value}}"
        ))
        if (!(value %in% cnst_choices())) {
          err
        }
      },
      default = "none"
    ),
    constraint_args = S7::new_property(
      class = S7::class_list,
      default = list()
    )
  ),
  validator = function(self) {
    provided <- names(self@constraint_args)
    opts <- c("patterns", "constraints")
    diff <- setdiff(provided, opts)
    err <- cli::cli_fmt(
      cli::cli_text(
        "@constraint_args contains unknown arguments for ",
        "{.fun {self@constraint}}: ",
        "{.var {diff}}"
      )
    )
    if (!all(provided %in% opts)) err
  }
)

# Define child classes for scoring model constraints ---------------------------
constraint_property <- S7::new_property(
  class = S7::class_character,
  setter = function(self, value) {
    if (!is.null(self@constraint)) {
      stop("@constraint is read-only", call. = FALSE)
    }
  }
)

## Measurement models -----
NONE <- S7::new_class(
  "NONE",
  parent = scoring,
  properties = list(constraint = constraint_property)
)

POSTERIOR <- S7::new_class(
  "POSTERIOR",
  parent = scoring,
  properties = list(constraint = constraint_property)
)
