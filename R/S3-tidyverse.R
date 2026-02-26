

mutate.stable <- function(.data, ...) {
  new <- NextMethod()
  new <- check_rules(old = .data, new)
  new
}

left_join.stable <- function(x, y, by = NULL, copy = FALSE, suffix = c(".x", ".y"), 
..., keep = NULL) {
  new <- NextMethod()
  new <- check_rules(old = x, new)
  new
}