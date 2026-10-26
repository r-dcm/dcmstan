#' Clean user-supplied constraint data for S7 class constraint specification
#'
#' @param constraints A data frame specifying the expected attribute mastery
#'   classifications for item response patterns. Each row defines a constraint
#'   for a single attribute mastery classification.
#' @param thresholds A data frame specifying the posterior mastery probability
#'   thresholds associated with the expected attribute mastery classifications.
#' @param call The call stack.
#'
#' @returns A list object.
clean_constraints <- function(
    constraints,
    thresholds,
    call = rlang::caller_env()
) {

  constraints <- check_constraint_data(constraints = constraints)
  thresholds <- check_threshold_data(thresholds = thresholds)

  cnst_class_entries <- constraints |>
    dplyr::distinct(.data$classification) |>
    dplyr::pull(.data$classification)
  thrs_class_entries <- thresholds |>
    dplyr::distinct(.data$classification) |>
    dplyr::pull(.data$classification)

  extr_class <- setdiff(thrs_class_entries, cnst_class_entries)
  miss_class <- setdiff(cnst_class_entries, thrs_class_entries)

  if (length(extr_class)) {
    rdcmchecks::abort_bad_argument(
      arg = "thresholds",
      must = "only include classifications present in `constraints`",
      call = call
    )
  }
  if (length(miss_class)) {
    rdcmchecks::abort_bad_argument(
      arg = "thresholds",
      must = "include all classifications present in `constraints`",
      call = call
    )
  }

  response_cols <- setdiff(names(constraints), c("attribute", "classification"))
  lookup <- constraints |>
    dplyr::group_by(dplyr::across(dplyr::all_of(response_cols))) |>
    dplyr::mutate(pattern = dplyr::cur_group_id(), .before = 1) |>
    dplyr::ungroup() |>
    dplyr::arrange(.data$pattern) |>
    dplyr::left_join(thresholds,
                     by = c("classification"))

  patt_data <- lookup |>
    dplyr::select(.data$pattern, response_cols) |>
    dplyr::distinct()

  cnst_data <- lookup |>
    dplyr::select(.data$pattern, .data$attribute, .data$classification,
                  .data$tau)

  list(
    patterns = patt_data,
    constraints = cnst_data
  )

}

check_constraint_data <- function(
    constraints,
    call = rlang::caller_env()
) {

  attribute_identifier = "attribute"
  classification_identifier = "classification"

  if (!inherits(constraints, "data.frame")) {
    rdcmchecks::abort_bad_argument(
      arg = "constraints",
      must = "be a data frame",
      not = typeof(constraints),
      call = call
    )
  }
  if (nrow(constraints) == 0) {
    rdcmchecks::abort_bad_argument(
      arg = "constraints",
      must = "be a non-empty data frame",
      not = typeof(constraints),
      call = call
    )
  }
  if (!attribute_identifier %in% names(constraints)) {
    rdcmchecks::abort_bad_argument(
      arg = "attribute",
      must = "be included in `constraints`",
      call = call
    )
  }
  if (!classification_identifier %in% names(constraints)) {
    rdcmchecks::abort_bad_argument(
      arg = "classification",
      must = "be included in `constraints`",
      call = call
    )
  }

  attribute_values <- dplyr::pull(constraints, {{ attribute_identifier }})
  if (!is.character(attribute_values) | anyNA(attribute_values)) {
    rdcmchecks::abort_bad_argument(
      arg = "attribute",
      must = "contain only character strings",
      call = rlang::caller_env()
    )
  }
  constraints <- constraints |>
    dplyr::mutate(dplyr::across({{ attribute_identifier }}, as.character))

  classification_values <- dplyr::pull(constraints,
                                       {{ classification_identifier }})
  if (!is.integer(classification_values) | anyNA(classification_values)) {
    rdcmchecks::abort_bad_argument(
      arg = "classification",
      must = "contain only numeric values of 0 or 1 ",
      call = call
    )
  }
  constraints <- constraints |>
    dplyr::mutate(dplyr::across({{ classification_identifier }}, as.integer))

  constraints

}

check_threshold_data <- function(
    thresholds,
    call = rlang::caller_env()
) {

  classification_identifier = "classification"
  threshold_identifier = "tau"

  if (!inherits(thresholds, "data.frame")) {
    rdcmchecks::abort_bad_argument(
      arg = "thresholds",
      must = "be a data frame",
      not = typeof(thresholds),
      call = call
    )
  }
  if (nrow(thresholds) == 0) {
    rdcmchecks::abort_bad_argument(
      arg = "thresholds",
      must = "be a non-empty data frame",
      not = typeof(thresholds),
      call = call
    )
  }
  if (!classification_identifier %in% names(thresholds)) {
    rdcmchecks::abort_bad_argument(
      arg = "classification",
      must = "be included in `thresholds`",
      call = call
    )
  }
  if (!threshold_identifier %in% names(thresholds)) {
    rdcmchecks::abort_bad_argument(
      arg = "tau",
      must = "be included in `thresholds`",
      call = call
    )
  }

  classification_values <- dplyr::pull(thresholds,
                                       {{ classification_identifier }})
  if (!is.integer(classification_values) | anyNA(classification_values)) {
    rdcmchecks::abort_bad_argument(
      arg = "classification",
      must = "contain only numeric values of 0 or 1 ",
      call = call
    )
  }
  thresholds <- dplyr::mutate(thresholds,
                              dplyr::across({{ classification_identifier }},
                                            as.integer))

  threshold_values <- dplyr::pull(thresholds, {{ threshold_identifier }})
  if (!is.numeric(threshold_values) | anyNA(threshold_values) |
      !all(dplyr::between(threshold_values, left = 0, right = 1))) {
    rdcmchecks::abort_bad_argument(
      arg = "tau",
      must = "contain only numeric values between 0 and 1 ",
      call = call
    )
  }

  classification_count <- thresholds |>
    dplyr::select({{ classification_identifier }}) |>
    dplyr::summarize(n = dplyr::n(),
                     .by = {{ classification_identifier }})

  if (any(classification_count$n > 1)) {
    rdcmchecks::abort_bad_argument(
      arg = "thresholds",
      must = "contain only one tau value per classification",
      call = call
    )
  }

  thresholds <- thresholds |>
    dplyr::arrange({{ classification_identifier }})

  if (any(diff(thresholds$tau) > 0)) {
    rdcmchecks::abort_bad_argument(
      arg = "thresholds",
      must = paste(
        "contain tau values that are non-decreasing",
        "with increasing classification values"
        ),
      call = call
    )
  }

  thresholds
}

check_constrained_attributes <- function(
    x,
    attribute_names,
    arg = rlang::caller_arg(x),
    call = rlang::caller_env()
) {
  check_character(attribute_names)

  cnst_att_names <- x |>
    dplyr::distinct(.data$attribute) |>
    dplyr::pull(.data$attribute)

  extr_att <- setdiff(cnst_att_names, names(attribute_names))

  if (length(extr_att)) {
    rdcmchecks::abort_bad_argument(
      arg = arg,
      must = "only include attributes present in the Q-matrix",
      footer = cli::format_message(
        c(i = "Extra items: {.val {extr_att}}")
      ),
      call = call
    )
  }


  attribute_names
}
