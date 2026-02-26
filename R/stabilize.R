stabilize <- function(
  x, 
  ...,
  rules = c(
    rule_bounded(), # we can't expand with new element
    everything() ~ rule_required(), # we can't remove elements
    everything() ~ rule_stable_ptype() # elements can be modified only if the ptype is respected
  )) {
  nms <- names(x)
  if (!is.null(nms) && any(nms == "") && any(nms != "") ) {
    cli::cli_abort("stable objects must not be partially named")
  }
  parsed_rules <- parse_rules(rules, env = parent.frame())
  x <- new_stable(x, rules = parsed_rules)
  x
}

# no checks and expects parsed rules
new_stable <- function(x, rules) {
  x <- structure(x, class = c("stable", class(x)), rules = rules)
  x
}

#' Create a stable tibble
#' 
#' Creates a tibble with type stability rules applied.
#' 
#' @param ... Arguments passed to tibble::tibble()
#' @param .rules Rules to apply for type stability
#' @return A stable tibble object
#' @export
stable_tibble <- function(
  ..., 
  .rules = c(
    rule_bounded(), # we can't expand with new element
    everything() ~ rule_required(), # we can't remove elements
    everything() ~ rule_stable_ptype() # elements can be modified only if the ptype is respected
  )) {
  stabilize(tibble::tibble(...), rules = .rules)
}

#' Create a stable list
#' 
#' Creates a list with type stability rules applied.
#' 
#' @param ... Arguments passed to rlang::list2()
#' @param .rules Rules to apply for type stability
#' @return A stable list object
#' @export
stable_list <- function(
  ...,
   .rules = c(
    rule_bounded(), # we can't expand with new element
    everything() ~ rule_required(), # we can't remove elements
    everything() ~ rule_stable_ptype() # elements can be modified only if the ptype is respected
  )) {
  stabilize(rlang::list2(...), rules = .rules)
}