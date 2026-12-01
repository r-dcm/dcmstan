#' Internal tools for attribute hierarchy graphs
#'
#' Attribute hierarchies are specified as strings using a subset of the
#' 'dagitty' graph syntax (e.g., `"A1 -> A2 -> A3"`). These helpers parse that
#' syntax and provide the small set of graph queries needed by dcmstan, without
#' depending on 'dagitty' (and its 'V8' JavaScript engine).
#'
#' Supported syntax:
#' * Node names made of letters, numbers, `_`, and `.`, or any name wrapped in
#'   double quotes (e.g., `"my attribute"`).
#' * Directed edges with `->` or `<-`, which may be chained
#'   (`A1 -> A2 <- A3`).
#' * Groups of nodes in braces, which expand to all pairs
#'   (`A1 -> {A2 A3}`).
#' * Statements separated by whitespace, new lines, or `;`.
#' * Bidirected (`<->`) and undirected (`--`) edges are parsed so that they can
#'   be reported with a helpful error by `check_hierarchy()`.
#'
#' Nodes and edges are sorted using C-locale (radix) ordering, which matches the
#' ordering previously returned by 'dagitty'.
#'
#' @param x A character string containing the quoted attribute hierarchy.
#' @param arg The name of the argument.
#' @param call The call stack.
#'
#' @returns A list with elements `nodes` (a sorted character vector) and
#'   `edges` (a data frame with columns `from`, `to`, and `type`).
#' @noRd
parse_hierarchy <- function(
  x,
  arg = rlang::caller_arg(x),
  call = rlang::caller_env()
) {
  token_pattern <- paste(
    "\"[^\"]*\"",
    "<->",
    "->",
    "<-",
    "--",
    "[A-Za-z0-9_.]+",
    "[{}]",
    "[[:space:];]+",
    ".",
    sep = "|"
  )
  tokens <- regmatches(x, gregexpr(token_pattern, x, perl = TRUE))[[1]]
  tokens <- tokens[!grepl("^[[:space:];]+$", tokens)]

  syntax_error <- function(problem) {
    rdcmchecks::abort_bad_argument(
      arg = arg,
      must = "use valid hierarchy syntax",
      footer = cli::format_message(c(x = problem)),
      call = call
    )
  }

  is_node <- function(tok) grepl("^(\"[^\"]*\"|[A-Za-z0-9_.]+)$", tok)
  node_name <- function(tok) gsub("^\"|\"$", "", tok)
  edge_ops <- c("->", "<-", "<->", "--")

  nodes <- character()
  from <- character()
  to <- character()
  type <- character()

  prev <- NULL
  pending_op <- NULL
  i <- 1L
  while (i <= length(tokens)) {
    tok <- tokens[i]

    if (tok %in% edge_ops) {
      if (is.null(prev) || !is.null(pending_op)) {
        syntax_error("Unexpected {.code {tok}}.")
      }
      pending_op <- tok
      i <- i + 1L
      next
    }

    if (is_node(tok)) {
      term <- node_name(tok)
      i <- i + 1L
    } else if (tok == "{") {
      depth <- 1L
      term <- character()
      i <- i + 1L
      while (depth > 0L) {
        if (i > length(tokens)) {
          syntax_error("Unclosed brace.")
        }
        inner <- tokens[i]
        if (inner == "{") {
          depth <- depth + 1L
        } else if (inner == "}") {
          depth <- depth - 1L
        } else if (is_node(inner)) {
          term <- c(term, node_name(inner))
        } else {
          syntax_error("Unexpected {.code {inner}} inside braces.")
        }
        i <- i + 1L
      }
    } else {
      syntax_error("Unexpected {.code {tok}}.")
    }

    nodes <- c(nodes, term)
    if (!is.null(pending_op)) {
      pairs <- expand.grid(
        prev = prev,
        cur = term,
        stringsAsFactors = FALSE
      )
      if (pending_op == "<-") {
        from <- c(from, pairs$cur)
        to <- c(to, pairs$prev)
        type <- c(type, rep("->", nrow(pairs)))
      } else {
        from <- c(from, pairs$prev)
        to <- c(to, pairs$cur)
        type <- c(type, rep(pending_op, nrow(pairs)))
      }
      pending_op <- NULL
    }
    prev <- term
  }

  if (!is.null(pending_op)) {
    syntax_error("Edge {.code {pending_op}} is missing a node.")
  }

  new_hierarchy_graph(nodes = nodes, from = from, to = to, type = type)
}

#' Construct an internal hierarchy graph
#'
#' @param nodes A character vector of node names.
#' @param from,to Character vectors of the start and end node of each edge.
#' @param type Character vector of edge types (e.g., `"->"`).
#'
#' @returns A list with elements `nodes` and `edges`.
#' @noRd
new_hierarchy_graph <- function(
  nodes = character(),
  from = character(),
  to = character(),
  type = rep("->", length(from))
) {
  from <- as.character(from)
  to <- as.character(to)
  type <- as.character(type)

  # symmetric edges are stored with sorted endpoints
  swap <- type != "->" &
    vapply(
      seq_along(from),
      \(i) order(c(from[i], to[i]), method = "radix")[1] == 2L,
      logical(1)
    )
  swapped_from <- from[swap]
  from[swap] <- to[swap]
  to[swap] <- swapped_from

  edges <- unique(data.frame(
    from = from,
    to = to,
    type = type,
    stringsAsFactors = FALSE
  ))
  edges <- edges[order(edges$from, edges$to, method = "radix"), , drop = FALSE]
  rownames(edges) <- NULL

  nodes <- unique(c(as.character(nodes), edges$from, edges$to))

  list(nodes = sort(nodes, method = "radix"), edges = edges)
}

#' Tidy edge list for an attribute hierarchy
#'
#' Returns one row for each edge (`name` -> `to`), followed by one row for each
#' node that has incoming, but no outgoing, edges (with `to` and `direction`
#' set to `NA`), in the order they first appear in the `to` column. Nodes with
#' no edges are not included. This structure and ordering matches the output of
#' `ggdag::tidy_dagitty()`, which was previously used by dcmstan. The ordering
#' is user-visible (e.g., the column order of `create_profiles()` for an HDCM),
#' so it should not be changed.
#'
#' @param x A character string containing the quoted attribute hierarchy, or a
#'   graph returned by `parse_hierarchy()`.
#'
#' @returns A tibble with columns `name`, `to`, and `direction`.
#' @noRd
hierarchy_tidy <- function(x) {
  g <- if (is.character(x)) parse_hierarchy(x) else x

  sinks <- setdiff(g$edges$to, g$edges$from)

  tibble::tibble(
    name = c(g$edges$from, sinks),
    to = c(g$edges$to, rep(NA_character_, length(sinks))),
    direction = c(g$edges$type, rep(NA_character_, length(sinks)))
  )
}

#' Graph queries for attribute hierarchies
#'
#' @param g A graph returned by `parse_hierarchy()` or `new_hierarchy_graph()`.
#' @param node A single node name.
#'
#' @returns `hierarchy_children()` and `hierarchy_ancestors()` return a
#'   character vector of node names. Ancestors include `node` itself.
#'   `hierarchy_is_acyclic()` returns a logical value.
#' @noRd
hierarchy_children <- function(g, node) {
  directed <- g$edges$type == "->"
  unique(g$edges$to[directed & g$edges$from == node])
}

#' @rdname hierarchy_children
#' @noRd
hierarchy_ancestors <- function(g, node) {
  directed <- g$edges[g$edges$type == "->", , drop = FALSE]
  ancestors <- node
  frontier <- node
  while (length(frontier)) {
    parents <- directed$from[directed$to %in% frontier]
    frontier <- setdiff(parents, ancestors)
    ancestors <- c(ancestors, frontier)
  }
  ancestors
}

#' @rdname hierarchy_children
#' @noRd
hierarchy_is_acyclic <- function(g) {
  directed <- g$edges[g$edges$type == "->", , drop = FALSE]
  remaining <- g$nodes
  repeat {
    active <- directed[
      directed$from %in% remaining & directed$to %in% remaining,
      ,
      drop = FALSE
    ]
    roots <- setdiff(remaining, active$to)
    if (!length(roots)) {
      break
    }
    remaining <- setdiff(remaining, roots)
  }
  length(remaining) == 0L
}
