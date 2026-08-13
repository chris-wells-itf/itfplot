#' Read and access ITF design tokens
#'
#' These functions load the YAML configuration file that defines
#' ITF's visual identity and make the design tokens available
#' to the rest of the package.
#'
#' @name itf_config
#' @keywords internal
NULL

# Package-level environment to cache the loaded config
# so we only read the YAML file once per session.
.itf_env <- new.env(parent = emptyenv())

#' Load the ITF design token configuration
#'
#' Reads the YAML file from the package's inst/config directory
#' and caches the result. Subsequent calls return the cached
#' version unless \code{reload = TRUE}.
#'
#' @param config_path Optional path to a custom YAML file.
#'   If NULL (the default), uses the bundled itf_theme.yaml.
#' @param reload Force re-reading the YAML file even if
#'   a cached version exists.
#' @return A nested list of design tokens.
#' @export
#' @examples
#' tokens <- itf_load_config()
#' tokens$colours$qualitative
itf_load_config <- function(config_path = NULL, reload = FALSE) {


  # Return cached config if available and reload not requested
if (!reload && exists("config", envir = .itf_env)) {
    return(get("config", envir = .itf_env))
  }

  # Find the YAML file
  if (is.null(config_path)) {
    config_path <- system.file(
      "config", "itf_theme.yaml",
      package = "itfplot"
    )
    if (config_path == "") {
      stop(
        "Could not find itf_theme.yaml. ",
        "Make sure it is in inst/config/ inside the package.",
        call. = FALSE
      )
    }
  }

  if (!file.exists(config_path)) {
    stop("Config file not found: ", config_path, call. = FALSE)
  }

  # Read and parse
  config <- yaml::read_yaml(config_path)

  # Cache it
  assign("config", config, envir = .itf_env)

  invisible(config)
}


#' Get a specific design token value
#'
#' Retrieve a single value from the design token tree using
#' a dot-separated path. This is a convenience wrapper so you
#' don't have to navigate nested lists manually.
#'
#' @param path A dot-separated string, e.g.
#'   \code{"typography.title.size"} or
#'   \code{"colours.qualitative"}.
#' @param config Optional config list. If NULL, uses the
#'   cached config (loading it if necessary).
#' @return The value at the specified path, or NULL if not found.
#' @export
#' @examples
#' itf_token("typography.graph_title.colour")
#' itf_token("spacing.base_unit")
#' itf_token("colours.qualitative")
itf_token <- function(path, config = NULL) {

  if (is.null(config)) {
    config <- itf_load_config()
  }

  # Split the dot-separated path and walk the list
  keys <- strsplit(path, ".", fixed = TRUE)[[1]]
  value <- config

  for (key in keys) {
    if (is.list(value) && key %in% names(value)) {
      value <- value[[key]]
    } else {
      return(NULL)
    }
  }

  value
}


#' Get the ITF qualitative colour palette
#'
#' Returns the ordered vector of hex colours for qualitative
#' (categorical) data series. Optionally returns only the
#' first \code{n} colours.
#'
#' @param n Number of colours to return. If NULL, returns all.
#' @return A character vector of hex colour codes.
#' @export
#' @examples
#' itf_colours()
#' itf_colours(3)
itf_colours <- function(n = NULL) {
  cols <- itf_token("colours.qualitative")
  if (is.null(cols)) {
    stop("No qualitative palette found in config.", call. = FALSE)
  }
  cols <- unlist(cols)
  if (!is.null(n)) {
    if (n > length(cols)) {
      warning(
        "Requested ", n, " colours but only ", length(cols),
        " are defined. Colours will recycle.",
        call. = FALSE
      )
      cols <- rep_len(cols, n)
    } else {
      cols <- cols[seq_len(n)]
    }
  }
  cols
}


#' Get the ITF neutral palette
#'
#' Returns a named vector of the neutral grey scale from
#' the design system.
#'
#' @return A named character vector of hex colour codes.
#' @export
itf_neutrals <- function() {
  neutrals <- itf_token("colours.neutrals")
  if (is.null(neutrals)) {
    stop("No neutral palette found in config.", call. = FALSE)
  }
  unlist(neutrals)
}


#' Resolve a colour reference from the config
#'
#' Internal helper. If a colour value starts with "#", it's
#' returned as-is. Otherwise it's looked up as a named token
#' in the colour sections of the config.
#'
#' @param colour_ref A hex string or a token name like
#'   "neutral_160" or "axis_baseline".
#' @param config The config list.
#' @return A hex colour string.
#' @keywords internal
resolve_colour <- function(colour_ref, config = NULL) {

  if (is.null(config)) config <- itf_load_config()

  # Already a hex code

  if (grepl("^#", colour_ref)) return(colour_ref)

  # Search through colour sub-sections
  colour_sections <- config$colours
  for (section in colour_sections) {
    if (is.list(section) && colour_ref %in% names(section)) {
      return(section[[colour_ref]])
    }
  }

  # Not found — return as-is with a warning
  warning(
    "Colour reference '", colour_ref,
    "' not found in config. Using as literal value.",
    call. = FALSE
  )
  colour_ref
}
