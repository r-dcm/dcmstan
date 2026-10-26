test_that("scoring class works", {
  expect_true(S7::S7_inherits(scoring))

  expect_true(S7::S7_inherits(scoring(), scoring))
  expect_true(S7::S7_inherits(none(), scoring))
  expect_true(
    S7::S7_inherits(
      posterior(
        constraints = tibble::tribble(
          ~attribute , ~classification, ~item_1 , ~item_2 , ~item_3 , ~item_4 ,
          "att1"     , 1L             , 1L      , 1L      , 0L      , 0L      ,
          "att1"     , 0L             , 0L      , 0L      , 0L      , 0L      ,
          "att2"     , 1L             , 0L      , 0L      , 1L      , 1L      ,
          "att2"     , 0L             , 0L      , 0L      , 0L      , 0L
        ),
        thresholds = tibble::tribble(
          ~classification , ~tau ,
          1L              , 0.70       ,
          0L              , 0.30
        )
      ),
      scoring)
  )

  expect_true(S7::S7_inherits(none(), NONE))
  expect_true(
    S7::S7_inherits(
      posterior(
        constraints = tibble::tribble(
          ~attribute , ~classification, ~item_1 , ~item_2 , ~item_3 , ~item_4 ,
          "att1"     , 1L             , 1L      , 1L      , 0L      , 0L      ,
          "att1"     , 0L             , 0L      , 0L      , 0L      , 0L      ,
          "att2"     , 1L             , 0L      , 0L      , 1L      , 1L      ,
          "att2"     , 0L             , 0L      , 0L      , 0L      , 0L
        ),
        thresholds = tibble::tribble(
          ~classification , ~tau ,
          1L              , 0.70       ,
          0L              , 0.30
        )
      ),
      POSTERIOR)
  )
})

test_that("scoring class errors", {
  expect_error(
    scoring(
      constraint = "taylor"
    ),
    "@constraint must be one of"
  )
  expect_error(
    scoring(
      constraint = "none",
      constraint_args = list(taylor = 13)
    ),
    "@constraint_args contains unknown arguments"
  )
})

test_that("constraint_property cannot be overwritten", {
  score_cnst <- none()
  expect_error(
    score_cnst@constraint <- "posterior",
    "@constraint is read-only"
  )
})
