
#' @export
transform.stable <- function(`_data`, ...) {
  new <- NextMethod()
  new <- check_rules(old = `_data`, new)
  new
}