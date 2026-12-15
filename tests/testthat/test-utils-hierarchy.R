test_that("check_hierarchy", {
  err <- rlang::catch_cnd(check_hierarchy(2))
  expect_s3_class(err, "rlang_error")
  expect_match(err$message, "a single string")

  err <- rlang::catch_cnd(check_hierarchy(c("x -> y", "y -> z")))
  expect_s3_class(err, "rlang_error")
  expect_match(err$message, "a single string")

  err <- rlang::catch_cnd(check_hierarchy("x <-> y -> z"))
  expect_s3_class(err, "rlang_error")
  expect_match(err$message, "not be cyclical")

  err <- rlang::catch_cnd(check_hierarchy("a -> b -> c -> d -> b  d -> e"))
  expect_s3_class(err, "rlang_error")
  expect_match(err$message, "not be cyclical")

  err <- rlang::catch_cnd(check_hierarchy("x -- y -> z"))
  expect_s3_class(err, "rlang_error")
  expect_match(err$message, "only include directed edges")

  err <- rlang::catch_cnd(check_hierarchy("x -> y, y -> z"))
  expect_s3_class(err, "rlang_error")
  expect_match(err$message, "valid hierarchy syntax")

  err <- rlang::catch_cnd(hdcm("x -> y -> "))
  expect_s3_class(err, "rlang_error")
  expect_match(err$message, "`hierarchy` must use valid hierarchy syntax")

  expect_null(check_hierarchy("x -> y -> z"))
  expect_null(check_hierarchy(x = NULL, allow_null = TRUE))
  expect_null(check_hierarchy(x = "a ; b"))
})

test_that("determine_hierarchy_type", {
  expect_null(determine_hierarchy_type(x = NULL, allow_null = TRUE))
  expect_null(determine_hierarchy_type(x = "a ; b"))

  hier1 <- determine_hierarchy_type(x = "a -> c; b -> c; c -> d; c -> e; f")
  expect_equal(hier1$attribute, c("a", "b", "c", "d", "e"))
  expect_equal(hier1$type, c("origin", "origin", "complex", "end", "end"))
  expect_equal(
    tidyr::unnest(hier1, converging_peers)$converging_peers,
    c("b", "a", NA, NA, NA)
  )
  expect_equal(
    tidyr::unnest(hier1, diverging_peers)$diverging_peers,
    c(NA, NA, NA, "e", "d")
  )
  expect_equal(
    tidyr::unnest(hier1, parents)$parents,
    c(NA, NA, "a", "b", "c", "c")
  )
  expect_equal(
    tidyr::unnest(hier1, children)$children,
    c("c", "c", "d", "e", rep(NA, 2))
  )

  hier2 <- determine_hierarchy_type(x = "a -> b -> c -> d -> e")
  expect_equal(hier2$attribute, c("a", "b", "c", "d", "e"))
  expect_equal(hier2$type, c("origin", "linear", "linear", "linear", "end"))
  expect_equal(
    tidyr::unnest(hier2, converging_peers)$converging_peers,
    rep(NA_character_, 5)
  )
  expect_equal(
    tidyr::unnest(hier2, diverging_peers)$diverging_peers,
    rep(NA_character_, 5)
  )
  expect_equal(tidyr::unnest(hier2, parents)$parents, c(NA, "a", "b", "c", "d"))
  expect_equal(
    tidyr::unnest(hier2, children)$children,
    c("b", "c", "d", "e", NA)
  )

  hier3 <- determine_hierarchy_type(x = "a -> e; b -> e; c -> e; d -> e")
  expect_equal(hier3$attribute, c("a", "b", "c", "d", "e"))
  expect_equal(
    hier3$type,
    c("origin", "origin", "origin", "origin", "converging")
  )
  expect_equal(
    tidyr::unnest(hier3, converging_peers)$converging_peers,
    c("b", "c", "d", "a", "c", "d", "a", "b", "d", "a", "b", "c", NA)
  )
  expect_equal(
    tidyr::unnest(hier3, diverging_peers)$diverging_peers,
    rep(NA_character_, 5)
  )
  expect_equal(
    tidyr::unnest(hier3, parents)$parents,
    c(rep(NA, 4), "a", "b", "c", "d")
  )
  expect_equal(tidyr::unnest(hier3, children)$children, c(rep("e", 4), NA))

  hier4 <- determine_hierarchy_type(x = "a -> b; a -> c; a -> d; a -> e")
  expect_equal(hier4$attribute, c("a", "b", "c", "d", "e"))
  expect_equal(hier4$type, c("diverging", "end", "end", "end", "end"))
  expect_equal(
    tidyr::unnest(hier4, converging_peers)$converging_peers,
    rep(NA_character_, 5)
  )
  expect_equal(
    tidyr::unnest(hier4, diverging_peers)$diverging_peers,
    c(NA, "c", "d", "e", "b", "d", "e", "b", "c", "e", "b", "c", "d")
  )
  expect_equal(tidyr::unnest(hier4, parents)$parents, c(NA, rep("a", 4)))
  expect_equal(
    tidyr::unnest(hier4, children)$children,
    c("b", "c", "d", "e", rep(NA, 4))
  )
})

test_that("check hierarchy names", {
  err <- rlang::catch_cnd(check_hierarchy_names(3, paste0("att", 1:3)))
  expect_s3_class(err, "rlang_error")
  expect_match(err$message, "a single string")

  err <- rlang::catch_cnd(check_hierarchy_names("1 -> 2 -> 3", 1:3))
  expect_s3_class(err, "rlang_error")
  expect_match(err$message, "a character vector")

  err <- rlang::catch_cnd(
    check_hierarchy_names(
      "red -> yellow -> blue",
      attribute_names = c("red", "yellow")
    )
  )
  expect_s3_class(err, "rlang_error")
  expect_match(err$message, "only include attributes present in `qmatrix`")
  expect_match(err$footer, "blue")

  err <- rlang::catch_cnd(
    check_hierarchy_names(
      "red -> yellow -> blue",
      attribute_names = c("red", "yellow", "blue", "green")
    )
  )
  expect_s3_class(err, "rlang_error")
  expect_match(err$message, "include all attributes present in `qmatrix`")
  expect_match(err$footer, "green")

  err <- rlang::catch_cnd(
    check_hierarchy_names(
      "first -> second <- third",
      attribute_names = paste0("att", 1:3),
      present_in = "attributes"
    )
  )
  expect_s3_class(err, "rlang_error")
  expect_match(err$message, "only include attributes present in `attributes`")
  expect_match(err$footer, ".*first.*, .*second.*, .*third.*")

  expect_null(
    check_hierarchy_names(
      "red -> yellow -> blue",
      attribute_names = c("blue", "red", "yellow")
    )
  )
})

test_that("check hierarchy names in specification", {
  err <- rlang::catch_cnd(
    dcm_specify(
      qmatrix = dcmdata::ecpe_qmatrix,
      identifier = "item_id",
      structural_model = hdcm("lexcial -> cohesive -> morphosyntactic")
    )
  )
  expect_s3_class(err, "rlang_error")
  expect_match(err$message, "only include attributes")
  expect_match(err$footer, "lexcial")

  err <- rlang::catch_cnd(
    dcm_specify(
      qmatrix = dcmdata::mdm_qmatrix,
      identifier = "item",
      structural_model = hdcm("division")
    )
  )
  expect_s3_class(err, "rlang_error")
  expect_match(err$message, "only include attributes")
  expect_match(err$footer, "division")

  err <- rlang::catch_cnd(
    dcm_specify(
      qmatrix = dcmdata::dtmr_qmatrix,
      identifier = "item",
      structural_model = hdcm(
        "referent_units -> partitioning_iterating <- appropriateness"
      )
    )
  )
  expect_s3_class(err, "rlang_error")
  expect_match(err$message, "include all attributes")
  expect_match(err$footer, "multiplicative_comparison")

  expect_true(S7::S7_inherits(
    dcm_specify(
      qmatrix = dcmdata::ecpe_qmatrix,
      identifier = "item_id",
      structural_model = hdcm("lexical -> cohesive -> morphosyntactic")
    ),
    dcm_specification
  ))
})

test_that("constraints work with converging and diverging hierarchies", {
  # `c` is both converging (parents a, b) and diverging (children d, e), and
  # attributes have unequal numbers of children/parents (f has 3 parents).
  hier <- "a -> c; b -> c; c -> d; c -> e; a -> f; b -> f; e -> f"
  qmatrix <- tibble::tibble(
    item = paste0("item", 1:12),
    a = c(1, 0, 0, 0, 0, 0, 0, 0, 1, 1, 1, 0),
    b = c(0, 1, 0, 0, 0, 0, 0, 0, 1, 1, 0, 0),
    c = c(0, 0, 1, 0, 0, 0, 1, 0, 0, 0, 1, 1),
    d = c(0, 0, 0, 1, 0, 0, 0, 1, 0, 0, 0, 1),
    e = c(0, 0, 0, 0, 1, 0, 0, 1, 0, 1, 0, 1),
    f = c(0, 0, 0, 0, 0, 1, 1, 0, 0, 0, 0, 0)
  )

  hier_type <- determine_hierarchy_type(hier)
  expect_equal(
    hier_type$type[match(c("a", "b", "c", "f"), hier_type$attribute)],
    c("diverging", "diverging", "complex", "converging")
  )

  spec <- dcm_specify(
    qmatrix,
    identifier = "item",
    measurement_model = lcdm(),
    structural_model = hdcm(hier)
  )
  att_names <- spec@qmatrix_meta$attribute_names

  # items measuring all children of a diverging/complex attribute:
  # {c, f} for a and b, {d, e} for c
  expect_identical(
    hierarchy_peer_items(
      hier_type,
      types = c("diverging", "complex"),
      relatives = "children",
      qmatrix = spec@qmatrix,
      att_names = att_names
    ),
    c(7L, 8L, 12L)
  )
  # items measuring all parents of a converging/complex attribute:
  # {a, b} for c, {a, b, e} for f
  expect_identical(
    hierarchy_peer_items(
      hier_type,
      types = c("converging", "complex"),
      relatives = "parents",
      qmatrix = spec@qmatrix,
      att_names = att_names
    ),
    c(9L, 10L)
  )

  for (meas in list(lcdm(), crum())) {
    spec <- dcm_specify(
      qmatrix,
      identifier = "item",
      measurement_model = meas,
      structural_model = hdcm(hier)
    )
    code <- expect_no_error(stan_code(spec))
    params <- grep("^\\s*real", strsplit(code, "\n")[[1]], value = TRUE)
    expect_false(anyDuplicated(params) > 0)

    interactions <- grep("l\\d+_[2-9]", params, value = TRUE)
    if (S7::S7_inherits(meas, LCDM)) {
      expect_gt(length(interactions), 0)
    }
  }
})

test_that("constraints work with uneven numbers of children or parents", {
  # Hierarchies from a randomized parity run where LCDM and C-RUM `stan_code()`
  # errored ("Can't convert a character vector to a symbol.") because
  # attributes had unequal numbers of children or parents.
  make_qmatrix <- function(atts, multi) {
    rows <- c(as.list(atts), multi)
    q <- t(vapply(rows, \(r) as.integer(atts %in% r), integer(length(atts))))
    colnames(q) <- atts
    tibble::add_column(
      tibble::as_tibble(q),
      item = paste0("item", seq_len(nrow(q))),
      .before = 1
    )
  }

  cases <- list(
    # att2 has 3 children, att1 has 2
    list(
      hierarchy = paste(
        "att1 -> att6; att1 <- att2; beta2 -> att6; att1 -> att5;",
        "m.n <- att2; beta2 <- att2"
      ),
      atts = c("att1", "att2", "att5", "att6", "beta2", "m.n"),
      multi = list(
        c("att1", "m.n", "beta2"),
        c("att5", "att6"),
        c("att1", "beta2"),
        c("att2", "att5")
      )
    ),
    # m.n has 3 parents, alpha and att2 have 2
    list(
      hierarchy = paste(
        "m.n <- Zed; att4 -> alpha; att2 <- att4; alpha -> m.n;",
        "att5 -> alpha; att2 <- Zed; m.n <- att5"
      ),
      atts = c("Zed", "alpha", "att2", "att4", "att5", "m.n"),
      multi = list(
        c("Zed", "alpha", "att5"),
        c("att4", "att5"),
        c("att4", "Zed"),
        c("m.n", "att2")
      )
    ),
    # att2 has 3 parents, att1 has 2
    list(
      hierarchy = paste0(
        "beta2 -> att2\natt1 -> att2\nZed -> att1\n",
        "att3 -> att2\natt5 -> att1"
      ),
      atts = c("Zed", "att1", "att2", "att3", "att5", "beta2"),
      multi = list(
        c("beta2", "att1", "att3"),
        c("Zed", "att5"),
        c("att2", "att3")
      )
    )
  )

  for (case in cases) {
    qmatrix <- make_qmatrix(case$atts, case$multi)
    for (meas in list(lcdm(), crum())) {
      spec <- dcm_specify(
        qmatrix,
        identifier = "item",
        measurement_model = meas,
        structural_model = hdcm(case$hierarchy)
      )
      code <- expect_no_error(stan_code(spec))
      params <- grep("^\\s*real", strsplit(code, "\n")[[1]], value = TRUE)
      expect_false(anyDuplicated(params) > 0)
    }
  }

  # diverging side with uneven children (first hierarchy):
  # att2 -> {att1, m.n, beta2} is item 7, att1 -> {att5, att6} is item 8
  case <- cases[[1]]
  spec <- dcm_specify(
    make_qmatrix(case$atts, case$multi),
    identifier = "item",
    measurement_model = lcdm(),
    structural_model = hdcm(case$hierarchy)
  )
  hier_type <- determine_hierarchy_type(case$hierarchy)
  expect_identical(
    hierarchy_peer_items(
      hier_type,
      types = c("diverging", "complex"),
      relatives = "children",
      qmatrix = spec@qmatrix,
      att_names = spec@qmatrix_meta$attribute_names
    ),
    c(7L, 8L)
  )
  # converging: att6 -> {att1, beta2} is measured by items 7 and 9
  expect_identical(
    hierarchy_peer_items(
      hier_type,
      types = c("converging", "complex"),
      relatives = "parents",
      qmatrix = spec@qmatrix,
      att_names = spec@qmatrix_meta$attribute_names
    ),
    c(7L, 9L)
  )
})

test_that("incidence matrix uses exact names and attribute order (#31)", {
  # each case is a Q-matrix column order and a hierarchy between the attributes
  expect_parent <- function(atts, hierarchy, child, parent) {
    att_names <- rlang::set_names(paste0("att", seq_along(atts)), atts)
    expected <- matrix(
      0L,
      nrow = length(atts),
      ncol = length(atts),
      dimnames = list(unname(att_names), unname(att_names))
    )
    expected[cbind(match(child, atts), match(parent, atts))] <- 1L
    expect_equal(
      as.matrix(calculate_imatrix(hierarchy, att_names = att_names)),
      expected
    )
  }

  # names that are part of "att" or of each other
  expect_parent(c("a", "t"), "a -> t", "t", "a")
  expect_parent(c("x", "xy"), "xy -> x", "x", "xy")
  expect_parent(c("att2", "att1"), "att2 -> att1", "att1", "att2")
  # columns are not in alphabetical order
  expect_parent(c("b", "a"), "b -> a", "a", "b")
  # special characters, and attributes with no edges
  expect_parent(
    c("my att", "m.n", "mxn"),
    "\"my att\" -> m.n; mxn",
    "m.n",
    "my att"
  )
  # 10 or more attributes
  expect_parent(
    letters[1:11],
    paste(letters[1:11], collapse = " -> "),
    letters[2:11],
    letters[1:10]
  )
})

test_that("bayesnet generates the specified structural model (#31)", {
  qmatrix <- data.frame(a = c(1, 0, 1), t = c(0, 1, 1))
  spec <- dcm_specify(
    qmatrix,
    measurement_model = dina(),
    structural_model = bayesnet("a -> t")
  )
  code <- trimws(strsplit(stan_code(spec), "\n")[[1]])
  expect_true("real<lower=0> g2_11;" %in% code)
  expect_identical(
    grep("^Vc\\[", code, value = TRUE),
    c(
      "Vc[1] = (1 - inv_logit(g1_0)) * (1 - inv_logit(g2_0));",
      "Vc[2] = inv_logit(g1_0) * (1 - inv_logit(g2_0 + g2_11));",
      "Vc[3] = (1 - inv_logit(g1_0)) * inv_logit(g2_0);",
      "Vc[4] = inv_logit(g1_0) * inv_logit(g2_0 + g2_11);"
    )
  )

  qmatrix <- as.data.frame(diag(10))
  names(qmatrix) <- letters[1:10]
  spec <- dcm_specify(
    qmatrix,
    measurement_model = dina(),
    structural_model = bayesnet(paste(letters[1:10], collapse = " -> "))
  )
  code <- trimws(strsplit(stan_code(spec), "\n")[[1]])
  expect_identical(
    grep("^real<lower=0> g", code, value = TRUE),
    paste0("real<lower=0> g", 2:10, "_1", 1:9, ";")
  )
})

test_that("saturated hierarchies quote names when needed (#31)", {
  att_names <- rlang::set_names(
    paste0("att", 1:3),
    c("my att", "m.n", "\u00e9t\u00e9")
  )
  hierarchy <- saturated_bn(att_names)
  expect_identical(
    hierarchy,
    paste(
      "\"my att\" -> m.n",
      "\"my att\" -> \"\u00e9t\u00e9\"",
      "m.n -> \"\u00e9t\u00e9\"",
      sep = "  "
    )
  )
  expect_null(check_hierarchy_names(hierarchy, names(att_names)))

  qmatrix <- as.data.frame(diag(3))
  names(qmatrix) <- names(att_names)
  spec <- dcm_specify(
    qmatrix,
    measurement_model = dina(),
    structural_model = bayesnet()
  )
  expect_match(stan_code(spec), "g3_212;", fixed = TRUE)
})
