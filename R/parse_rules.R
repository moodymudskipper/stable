 
parse_rules <- function(rules, env = parent.frame()) {
  if (rlang::is_formula(rules) || is.function(rules)) rules <- list(rules)
  rules <- Map(
    function(x, nm) {
      if (rlang::is_call(x, "~", 2)) {
        selection <- x[[2]]
        rule_expr <- x[[3]]
        rule <- eval(rule_expr, env)
        nm <- names(rule)[[1]]
        rule <- rule[[1]]
      } else {
        selection <- NULL
        rule <- x
      }
      rules <- list(name = nm, rule = rule, selection = selection)
      rules
    },
    rules,
    rlang::names2(rules)
  )
  rules
}