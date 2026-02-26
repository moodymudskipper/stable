# FIXME: rather than hack it into the formals, output something like
# structure(list(name = "immutable", rule = fun, args = list(required = TRUE)) and we make sure to pass them
# to the function.

#' Rule: Required elements
#' 
#' Prevents removal of selected elements.
#' 
#' @export
rule_required <- function() {
  fun <- function(old, new, selection) {
    if (is.null(selection)) {
      cli::cli_abort("{.fn rule_required()} requires a selection. e.g. {.code everything() ~ rule_required()}")
    }
    # in case of removal the comparison is not great, we should have a special case 
    selection <- tidyselect::eval_select(selection, old)

    if (rlang::is_named(old)) {
      old_selected <- old[selection]
      named_removed <- setdiff(names(old_selected), names(new))
      if (length(named_removed)) {
        cli::cli_abort(
          "Can't remove element{?s} {.var {named_removed}}, {?it is/they are} required."
        )
      }
    } else {
      # for unnamed we consider that required elements were removed when their indices don't exist anymore
      unnamed_removed <- max(selection) - length(new)
      if (unnamed_removed > 0) {
        cli::cli_abort(
          "{qty(unnamed_removed)} Can't remove required element{?s}."
        )
      }
    }
    new
  }
  environment(fun) <- asNamespace("stable")
  structure(list(required = fun), class = c("stable.rules"))
}

#' Rule: Immutable elements
#' 
#' Prevents modification of selected elements.
#' 
#' @param required Whether to also apply the required rule
#' @export
rule_immutable <- function(required = TRUE) {
  fun <- function(old, new, selection, required) {
    if (required) {
      rule_required()$required(old, new, selection)
    }
    if (is.null(selection)) {
      cli::cli_abort("{.fn rule_immutable()} requires a selection. e.g. {.code everything() ~ rule_required()}")
    }
    selection <- tidyselect::eval_select(selection, old)

    if (rlang::is_named(old)) {
      nms <- intersect(names(old[selection]), names(new))
      if (!identical(old[nms], new[nms])) {
        changed <- !mapply(identical, old[nms], new[nms])
        nms <- nms[changed]
        cli::cli_abort(
          "Can't modify element `{.var {nms}}`, it is immutable"
        )
      }
    } else {
      if (!identical(old[selection], new[selection])) {
        changed <- !mapply(identical, old[selection], new[selection])
        ind <- selection[changed]
        cli::cli_abort(
          "Can't modify element `{.code {ind}}`, it is immutable"
        )
      }
    }
    new
  }
  formals(fun)$required <- required
  environment(fun) <- asNamespace("stable")
  structure(list(immutable = fun), class = c("stable.rules"))
}

#' Rule: Bounded object
#' 
#' Prevents addition of new elements to the object.
#' 
#' @export
rule_bounded <- function() {
  fun <- function(old, new, selection) {
    if (!is.null(selection)) {
      cli::cli_abort("{.fn rule_bounded()} must not be used with a selection, it applies to the full object.")
    }

    if (rlang::is_named(old)) {
      names_new <- setdiff(names(new), names(old))
      if (length(names_new)) {
        cli::cli_abort(
          "Can't create element{?s} {.var {names_new}}, the object is bounded."
        )
      }
    } else {
      # for unnamed we consider that required elements were removed when their indices don't exist anymore
      if (length(new) > length(old)) {
        ind <- (length(old) + 1):length(new)
        cli::cli_abort(
          "{qty(ind)} Can't create new element{?s}, the object is bounded."
        )
      }
    }
    new
  }
  environment(fun) <- asNamespace("stable")
  structure(list(bounded = fun), class = c("stable.rules"))
}


#' Rule: Predicate validation
#' 
#' Applies a predicate function to validate elements.
#' 
#' @param predicate A predicate function to apply
#' @param nm Name for error messages
#' @export
rule_predicate <- function(predicate, nm = as.character(substitute(predicate))) {
  fun <- function(old, new, selection, predicate, nm) {
    if (is.null(selection)) {
      if (!predicate(new)) {
        cli::cli_abort("The object must satisfy to {.code {nm}}")
      }
    } else {
      # in case of removal the comparison is not great, we should have a special case 
      # FIXME: fail elegantly when new data doesn't allow selection
      selection_new <- tidyselect::eval_select(selection, new)
      ok <- vapply(new[selection_new], predicate, logical(1))
      if (any(!ok)) {
        if (rlang::is_named(new)) {
          nms <- names(new[selection_new])[!ok]
          cli::cli_abort("The object must satisfy to {.code {nm}} at {toString(nms)}")
        } else {
          cli::cli_abort("The object must satisfy to {.code {nm}} at {toString(which(!ok))}")
        }
      }
    }
    new
  }
  formals(fun)$predicate <- predicate
  formals(fun)$nm <- nm
  environment(fun) <- asNamespace("stable")
  structure(list(predicate = fun), class = c("stable.rules"))
}

#' Rule: Stable prototype
#' 
#' Ensures elements maintain their vector prototype (ptype).
#' 
#' @param check_size Whether to also check vector size
#' @export
rule_stable_ptype <- function(check_size = FALSE) {
  fun <- function(old, new, selection, check_size) {
    if (check_size) {
      size <- vctrs::vec_size(old)
    } else {
      size <- NULL
    }
    if (is.null(selection)) {
      selection <- seq_along(old)
    } else {
      selection <- tidyselect::eval_select(selection, old)
    }
    if (rlang::is_named(old)) {
      old_selected <- old[selection]
      nms <- intersect(names(old[selection]), names(new))
      vctrs::vec_assert(new[nms], old[nms])
    } else {
      # cli::cli_abort("{.fun rule_stable_ptype()} doesn't suppot unnamed objects")
      # TODO: this would be basically applied to list_of
      # not sure if we need to invest here
    }
    new
  }
  formals(fun)$check_size <- check_size
  environment(fun) <- asNamespace("stable")
  structure(list(stable_ptype = fun), class = c("stable.rules"))
}

#' Rule: Stable prototype
#' 
#' Ensures elements maintain their vector prototype (ptype).
#' 
#' @export
rule_cast <- function() {
  fun <- function(old, new, selection) {
    if (is.null(selection)) {
      new <- vctrs::vec_cast(new, old)
      return(new)
    } 
    if (rlang::is_named(old)) {
      nms <- names(old[tidyselect::eval_select(selection, old)])
      nms <- intersect(nms, names(new))
      new <- vctrs::vec_cast(
        new[nms],
        old[nms]
      )
    } else {
      # TODO
    }
    new
  }
  environment(fun) <- asNamespace("stable")
  structure(list(cast = fun), class = c("stable.rules"))
}