test_that("parse_hierarchy handles chains and edge directions", {
  g <- parse_hierarchy("a -> b -> c")
  expect_identical(g$nodes, c("a", "b", "c"))
  expect_identical(g$edges$from, c("a", "b"))
  expect_identical(g$edges$to, c("b", "c"))
  expect_identical(g$edges$type, c("->", "->"))

  g <- parse_hierarchy("a <- b -> c <- d")
  expect_identical(g$nodes, c("a", "b", "c", "d"))
  expect_identical(g$edges$from, c("b", "b", "d"))
  expect_identical(g$edges$to, c("a", "c", "c"))

  g <- parse_hierarchy("a->b->c")
  expect_identical(g$edges$from, c("a", "b"))
  expect_identical(g$edges$to, c("b", "c"))
})

test_that("parse_hierarchy handles separators, groups, and names", {
  g1 <- parse_hierarchy("a -> b c -> d")
  g2 <- parse_hierarchy("a -> b; c -> d")
  g3 <- parse_hierarchy("a -> b\n  c -> d")
  g4 <- parse_hierarchy("a ; -> b ; c -> ; d")
  expect_identical(g1, g2)
  expect_identical(g1, g3)
  expect_identical(g1$edges$from, c("a", "c"))
  expect_identical(g1$edges$to, c("b", "d"))
  expect_identical(g4$edges$from, c("a", "c"))

  g <- parse_hierarchy("a -> {b c}")
  expect_identical(g$edges$from, c("a", "a"))
  expect_identical(g$edges$to, c("b", "c"))

  g <- parse_hierarchy("{a {b c}} -> d")
  expect_identical(g$edges$from, c("a", "b", "c"))
  expect_identical(g$edges$to, c("d", "d", "d"))

  g <- parse_hierarchy("\"my att\" -> b.1 -> c_2 -> 3")
  expect_identical(g$nodes, c("3", "b.1", "c_2", "my att"))

  # duplicates are removed
  g <- parse_hierarchy("a -> b a -> b b <- a")
  expect_identical(nrow(g$edges), 1L)

  # bare nodes
  g <- parse_hierarchy("a b c")
  expect_identical(g$nodes, c("a", "b", "c"))
  expect_identical(nrow(g$edges), 0L)

  g <- parse_hierarchy("a -> c; b -> c; f")
  expect_identical(g$nodes, c("a", "b", "c", "f"))

  # C-locale ordering
  g <- parse_hierarchy("b1 <- B2 <- B10 Zed -> alpha")
  expect_identical(g$nodes, c("B10", "B2", "Zed", "alpha", "b1"))
  expect_identical(g$edges$from, c("B10", "B2", "Zed"))

  # bidirected and undirected edges are kept for validation
  g <- parse_hierarchy("a <-> b -- c")
  expect_identical(g$edges$type, c("<->", "--"))

  # symmetric edges are stored with sorted endpoints
  g <- parse_hierarchy("y <-> x x <-> y")
  expect_identical(g$edges$from, "x")
  expect_identical(g$edges$to, "y")
})

test_that("parse_hierarchy errors on invalid syntax", {
  err <- rlang::catch_cnd(parse_hierarchy("a [exposure] -> b"))
  expect_s3_class(err, "rlang_error")
  expect_match(err$message, "valid hierarchy syntax")
  expect_match(err$footer, "\\[")

  err <- rlang::catch_cnd(parse_hierarchy("a -> b, b -> c"))
  expect_match(err$message, "valid hierarchy syntax")
  expect_match(err$footer, ",")

  err <- rlang::catch_cnd(parse_hierarchy("a -> "))
  expect_match(err$message, "valid hierarchy syntax")
  expect_match(err$footer, "missing a node")

  err <- rlang::catch_cnd(parse_hierarchy("-> a"))
  expect_match(err$message, "valid hierarchy syntax")

  err <- rlang::catch_cnd(parse_hierarchy("a -> -> b"))
  expect_match(err$message, "valid hierarchy syntax")

  err <- rlang::catch_cnd(parse_hierarchy("a -> {b c"))
  expect_match(err$footer, "Unclosed brace")

  err <- rlang::catch_cnd(parse_hierarchy("a -> {b -> c}"))
  expect_match(err$footer, "inside braces")

  err <- rlang::catch_cnd(parse_hierarchy("a @-> b"))
  expect_match(err$message, "valid hierarchy syntax")

  err <- rlang::catch_cnd(parse_hierarchy("a-b -> c"))
  expect_match(err$message, "valid hierarchy syntax")
})

test_that("hierarchy_tidy matches previous tidy_dagitty structure", {
  expect_identical(
    hierarchy_tidy("zeta -> alpha -> mid"),
    tibble::tibble(
      name = c("alpha", "zeta", "mid"),
      to = c("mid", "alpha", NA),
      direction = c("->", "->", NA)
    )
  )

  expect_identical(
    hierarchy_tidy("red <- blue -> green <- yellow"),
    tibble::tibble(
      name = c("blue", "blue", "yellow", "green", "red"),
      to = c("green", "red", "green", NA, NA),
      direction = c("->", "->", "->", NA, NA)
    )
  )

  # sinks are ordered by first appearance in `to`, not alphabetically
  expect_identical(
    hierarchy_tidy("att6 -> att2; att5 -> Zed; Zed -> m.n"),
    tibble::tibble(
      name = c("Zed", "att5", "att6", "m.n", "att2"),
      to = c("m.n", "Zed", "att2", NA, NA),
      direction = c("->", "->", "->", NA, NA)
    )
  )

  # nodes without edges are not included
  expect_identical(
    hierarchy_tidy("a -> b; f")$name,
    c("a", "b")
  )
})

test_that("graph queries work", {
  g <- parse_hierarchy("a -> b -> d; c -> d -> e; f")

  expect_identical(hierarchy_children(g, "a"), "b")
  expect_identical(hierarchy_children(g, "d"), "e")
  expect_identical(hierarchy_children(g, "e"), character())
  expect_identical(hierarchy_children(g, "f"), character())

  expect_setequal(hierarchy_ancestors(g, "e"), c("a", "b", "c", "d", "e"))
  expect_setequal(hierarchy_ancestors(g, "d"), c("a", "b", "c", "d"))
  expect_identical(hierarchy_ancestors(g, "a"), "a")
  expect_identical(hierarchy_ancestors(g, "f"), "f")

  expect_true(hierarchy_is_acyclic(g))
  expect_true(hierarchy_is_acyclic(parse_hierarchy("a b")))
  expect_false(hierarchy_is_acyclic(parse_hierarchy("a -> b -> a")))
  expect_false(hierarchy_is_acyclic(parse_hierarchy("a -> b -> c -> a")))
  expect_false(
    hierarchy_is_acyclic(parse_hierarchy("a -> b -> c -> d -> b  d -> e"))
  )
})
