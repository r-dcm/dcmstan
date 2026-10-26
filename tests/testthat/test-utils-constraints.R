test_that("check_constraint_data", {

  expect_error(
    check_constraint_data(
      constraints = tibble::tibble()
    ),
    "`constraints` must be a non-empty data frame; not list"
  )

  expect_error(
    check_constraint_data(
      constraints = tibble::tribble(
        ~attribute , ~classification, ~item_1 , ~item_2 , ~item_3 , ~item_4 ,
        NA         , 1L             , 1L      , 1L      , 0L      , 0L      ,
        "att1"     , 0L             , 0L      , 0L      , 0L      , 0L      ,
        "att2"     , 1L             , 0L      , 0L      , 1L      , 1L      ,
        "att2"     , 0L             , 0L      , 0L      , 0L      , 0L
      )
    ),
    "`attribute` must contain only character strings"
  )

  expect_error(
    check_constraint_data(
      constraints = tibble::tribble(
        ~attribute , ~classification, ~item_1 , ~item_2 , ~item_3 , ~item_4 ,
        "att1"     , NA             , 1L      , 1L      , 0L      , 0L      ,
        "att1"     , 0L             , 0L      , 0L      , 0L      , 0L      ,
        "att2"     , 1L             , 0L      , 0L      , 1L      , 1L      ,
        "att2"     , 0L             , 0L      , 0L      , 0L      , 0L
      )
    ),
    "`classification` must contain only numeric values of 0 or 1"
  )

  expect_error(
    check_constraint_data(
      constraints = tibble::tribble(
        ~classification, ~item_1 , ~item_2 , ~item_3 , ~item_4 ,
        1L             , 1L      , 1L      , 0L      , 0L      ,
        0L             , 0L      , 0L      , 0L      , 0L      ,
        1L             , 0L      , 0L      , 1L      , 1L      ,
        0L             , 0L      , 0L      , 0L      , 0L
      )
    ),
    "`attribute` must be included in `constraints`"
  )

  test_constraints2 <- tibble::tribble(
    ~attribute , ~item_1 , ~item_2 , ~item_3 , ~item_4 ,
    "att1"     , 1L      , 1L      , 0L      , 0L      ,
    "att1"     , 0L      , 0L      , 0L      , 0L      ,
    "att2"     , 0L      , 0L      , 1L      , 1L      ,
    "att2"     , 0L      , 0L      , 0L      , 0L
  )

  expect_error(
    check_constraint_data(
      constraints = tibble::tribble(
        ~attribute , ~item_1 , ~item_2 , ~item_3 , ~item_4 ,
        "att1"     , 1L      , 1L      , 0L      , 0L      ,
        "att1"     , 0L      , 0L      , 0L      , 0L      ,
        "att2"     , 0L      , 0L      , 1L      , 1L      ,
        "att2"     , 0L      , 0L      , 0L      , 0L
      )
    ),
    "`classification` must be included in `constraints`"
  )

})

test_that("check_threshold_data", {

  expect_error(
    check_threshold_data(
      thresholds = tibble::tribble(
        ~classification , ~tau ,
        NA              , 0.70       ,
        0L              , 0.30
      )
    ),
    "`classification` must contain only numeric values of 0 or 1"
  )

  expect_error(
    check_threshold_data(
      thresholds = tibble::tribble(
        ~classification , ~tau ,
        1L              , 1.10       ,
        0L              , 0.30
      )
    ),
    "`tau` must contain only numeric values between 0 and 1"
  )

  expect_error(
    check_threshold_data(
      thresholds = tibble::tribble(
        ~classification , ~tau ,
        1L              , 0.70       ,
        1L              , 0.60       ,
        0L              , 0.30
      )
    ),
    "`thresholds` must contain only one tau value per classification"
  )

  expect_error(
    check_threshold_data(
      thresholds = tibble::tribble(
        ~classification , ~tau ,
        1L              , 0.30 ,
        0L              , 0.70
      )
    ),
    paste(
      "`thresholds` must contain tau values that are non-decreasing",
      "with increasing classification values"
    )
  )

})

test_that("check_constraints", {

  test_constraints <- tibble::tribble(
    ~attribute , ~classification, ~item_1 , ~item_2 , ~item_3 , ~item_4 ,
    "att1"     , 1L             , 1L      , 1L      , 0L      , 0L      ,
    "att1"     , 0L             , 0L      , 0L      , 0L      , 0L      ,
    "att2"     , 1L             , 0L      , 0L      , 1L      , 1L      ,
    "att2"     , 0L             , 0L      , 0L      , 0L      , 0L
  )
  test_constraints2 <- tibble::tribble(
    ~attribute , ~classification, ~item_1 , ~item_2 , ~item_3 , ~item_4 ,
    "att1"     , 1L             , 1L      , 1L      , 0L      , 0L      ,
    "att1"     , 0L             , 0L      , 0L      , 0L      , 0L      ,
    "att2"     , 1L             , 0L      , 0L      , 1L      , 1L      ,
    "att2"     , 0L             , 0L      , 0L      , 0L      , 0L
  )
  test_thresholds <- tibble::tribble(
    ~classification , ~tau ,
    1L              , 0.70 ,
    0L              , 0.30
  )
  test_thresholds2 <- tibble::tribble(
    ~classification , ~tau ,
    1L              , 0.70
  )
  test_thresholds3 <- tibble::tribble(
    ~classification , ~tau ,
    2L              , 0.90 ,
    1L              , 0.70 ,
    0L              , 0.30
  )

  expect_error(
    clean_constraints(
      constraints = test_constraints2,
      thresholds = test_thresholds2
    ),
    "`thresholds` must include all classifications present in `constraints`"
  )

  expect_error(
    clean_constraints(
      constraints = test_constraints2,
      thresholds = test_thresholds3
    ),
    "`thresholds` must only include classifications present in `constraints`"
  )

  cleaned_constraints <- clean_constraints(
    constraints = test_constraints,
    thresholds = test_thresholds
  )
  expect_equal(names(cleaned_constraints),
               c("patterns", "constraints"))
  expect_equal(names(cleaned_constraints$patterns),
               c("pattern", "item_1", "item_2", "item_3", "item_4"))
  expect_equal(names(cleaned_constraints$constraints),
               c("pattern", "attribute", "classification", "tau"))
})
