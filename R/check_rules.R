check_rules <- function(old, new) {
  # FIXME: once we have a nice rules dataframe this should be a slit to Reduce
  for (rule in attr(old, "rules")) {
    new <- rule$rule(old, new, rule$selection)
  }
  new
}

#' @export
`$<-.stable` <- function(e1, e2, value) {
  new <- NextMethod()
  # we output `new` in case rules are used not only for checks but also coercion
  new <- check_rules(old = e1, new)
  new
}

#' @export
`[<-.stable` <- function(e1, e2, value) {
  new <- NextMethod()
  # we output `new` in case rules are used not only for checks but also coercion
  new <- check_rules(old = e1, new)
  new
}

#' @export
`[[<-.stable` <- function(e1, e2, value) {
  new <- NextMethod()
  # we output `new` in case rules are used not only for checks but also coercion
  new <- check_rules(old = e1, new)
  new
}



