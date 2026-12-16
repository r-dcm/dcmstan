test_that("ncrum script works", {
  ecpe_spec <- dcm_specify(
    qmatrix = dcmdata::ecpe_qmatrix,
    identifier = "item_id",
    measurement_model = ncrum()
  )
  mdm_spec <- dcm_specify(
    qmatrix = dcmdata::mdm_qmatrix,
    identifier = "item",
    measurement_model = ncrum()
  )
  dtmr_spec <- dcm_specify(
    qmatrix = dcmdata::dtmr_qmatrix,
    identifier = "item",
    measurement_model = ncrum()
  )
  expect_snapshot(stan_code(ecpe_spec))
  expect_snapshot(stan_code(mdm_spec))
  expect_snapshot(stan_code(dtmr_spec))

  ecpe_spec2 <- dcm_specify(
    qmatrix = dcmdata::ecpe_qmatrix,
    identifier = "item_id",
    measurement_model = ncrum(),
    structural_model = independent()
  )
  expect_snapshot(stan_code(ecpe_spec2))

  # edge case where all items are simple structure
  dtmr_spec2 <- dcm_specify(
    qmatrix = dcmdata::dtmr_qmatrix |>
      dplyr::filter(
        !(item %in% c("10b", "10c", "13", "14", "15a", "17", "18", "22"))
      ),
    identifier = "item",
    measurement_model = ncrum()
  )
  expect_snapshot(stan_code(dtmr_spec2))
})

test_that("ncrum with hierarchy works", {
  ecpe_ncrum_hdcm <- dcm_specify(
    qmatrix = dcmdata::ecpe_qmatrix,
    identifier = "item_id",
    measurement_model = ncrum(),
    structural_model = hdcm(
      hierarchy = "lexical -> cohesive -> morphosyntactic"
    )
  )
  expect_snapshot(stan_code(ecpe_ncrum_hdcm))
})

test_that("ncrum penalty coefficients are unique (#32)", {
  # item 1/attribute 11 and item 11/attribute 1
  qmatrix <- as.data.frame(diag(11))
  names(qmatrix) <- letters[1:11]
  qmatrix[1, 11] <- 1
  qmatrix[11, 1] <- 1

  spec <- dcm_specify(
    qmatrix = qmatrix,
    measurement_model = ncrum(),
    structural_model = independent(),
    priors = prior("beta(5, 25)", type = "penalty", coefficient = "rstar_1_11")
  )

  params <- get_parameters(spec) |>
    dplyr::filter(.data$type == "penalty")
  expect_identical(anyDuplicated(params$coefficient), 0L)
  expect_identical(
    as.character(params$coefficient[params$item_id == "1"]),
    c("rstar_1_1", "rstar_1_11")
  )
  expect_identical(
    as.character(params$coefficient[params$item_id == "11"]),
    c("rstar_11_1", "rstar_11_11")
  )

  code <- strsplit(as.character(stan_code(spec)), "\n")[[1]] |>
    trimws()
  declared <- grep("^real<lower=0,upper=1> rstar_", code, value = TRUE)
  expect_length(declared, 13)
  expect_identical(anyDuplicated(declared), 0L)

  # a coefficient-level prior applies only to the requested parameter
  expect_true("rstar_1_11 ~ beta(5, 25);" %in% code)
  expect_true("rstar_11_1 ~ beta(2, 2);" %in% code)
})
