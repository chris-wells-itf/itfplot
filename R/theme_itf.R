#' ITF ggplot2 theme
#'
#' A complete ggplot2 theme that applies the ITF visual identity
#' to any chart. All values are read from the YAML design token
#' configuration, so updating the YAML file updates every chart.
#'
#' @param mode Either \code{"light"} (default) or \code{"dark"}.
#'   Light mode uses a white/light grey canvas; dark mode uses
#'   the deep navy background from the ITF neutral palette.
#' @param base_size Base font size in points. Defaults to the
#'   value in the config file (typically 7pt for body text).
#' @param config_path Optional path to a custom YAML config.
#'   If NULL, uses the bundled itf_theme.yaml.
#' @return A ggplot2 theme object.
#' @export
#' @examples
#' library(ggplot2)
#' ggplot(mtcars, aes(wt, mpg)) +
#'   geom_point() +
#'   theme_itf()
#'
#' # Dark mode
#' ggplot(mtcars, aes(wt, mpg)) +
#'   geom_point(colour = "#2e6ae7") +
#'   theme_itf(mode = "dark")
theme_itf <- function(mode = "light", base_size = NULL, config_path = NULL) {

  # Load design tokens
  cfg <- itf_load_config(config_path = config_path)

  typo  <- cfg$typography
  cols  <- cfg$colours
  lines <- cfg$lines
  sp    <- cfg$spacing

  # Base size fallback
  if (is.null(base_size)) {
    base_size <- typo$labels$size %||% 7
  }

  # Font family — try the light variant first, fall back to regular
  family       <- typo$family %||% "Noto Sans"
  family_light <- typo$family_light %||% family

  # ---- Mode-dependent colours ----
  if (mode == "dark") {
    bg_colour      <- cols$neutrals$neutral_110 %||% "#0b1529"
    panel_bg       <- cols$neutrals$neutral_120 %||% "#1e2738"
    text_colour    <- "#ffffff"
    subtitle_col   <- cols$neutrals$neutral_170 %||% "#b1b5bd"
    axis_text_col  <- cols$neutrals$neutral_170 %||% "#b1b5bd"
    axis_title_col <- cols$neutrals$neutral_180 %||% "#c7cad0"
    grid_colour    <- cols$neutrals$neutral_130 %||% "#424d5c"
    axis_line_col  <- cols$neutrals$neutral_140 %||% "#5c6575"
  } else {
    bg_colour      <- "#ffffff"
    panel_bg       <- cols$area$figure_canvas %||% "#f5f7fa"
    text_colour    <- cols$text$chart_title %||% "#000000"
    subtitle_col   <- typo$subtitle$colour %||% "#6f7685"
    axis_text_col  <- typo$axis_value$colour %||% "#4c5465"
    axis_title_col <- typo$axis_title$colour %||% "#4c5465"
    grid_colour    <- lines$gridline$colour %||% "#e7e9ee"
    axis_line_col  <- lines$axis$colour %||% "#e7e9ee"
  }

  # ---- Spacing helpers ----
  # Precise values from redline overlay diagrams
  sp_small  <- sp$tiers$small %||% 6
  sp_medium <- sp$tiers$medium %||% 12
  sp_large  <- sp$tiers$large %||% 18

  ts <- sp$title_stack %||% list()     # title stack spacing
  bp <- sp$below_panel %||% list()     # below-panel spacing
  mg <- sp$margins %||% list()         # outer margins

  # ---- Build the theme ----
  ggplot2::theme_minimal(
    base_size   = base_size,
    base_family = family_light
  ) %+replace%

  ggplot2::theme(

    # ---- Plot-level ----
    plot.background = ggplot2::element_rect(
      fill   = bg_colour,
      colour = NA
    ),
    plot.title = ggplot2::element_text(
      family    = family,
      face      = "bold",
      size      = typo$graph_title$size %||% 9,
      colour    = if (mode == "dark") "#ffffff" else typo$graph_title$colour %||% "#1b3c80",
      hjust     = 0,
      lineheight = (ts$title_line_height %||% 24) / (typo$graph_title$size %||% 9),
      margin    = ggplot2::margin(
        t = ts$figure_marker_to_title %||% 3,
        b = ts$title_to_subtitle %||% 6
      )
    ),
    plot.subtitle = ggplot2::element_text(
      family = family_light,
      face   = "plain",
      size   = typo$subtitle$size %||% 7,
      colour = subtitle_col,
      hjust  = 0,
      margin = ggplot2::margin(b = ts$subtitle_to_legend %||% 12)
    ),
    plot.caption = ggplot2::element_text(
      family = family_light,
      face   = "plain",
      size   = typo$note$size %||% 7,
      colour = typo$note$colour %||% "#6f7685",
      hjust  = 0,
      margin = ggplot2::margin(t = bp$axis_title_to_note_gap %||% 6)
    ),
    plot.title.position = "plot",
    plot.caption.position = "plot",
    plot.margin = ggplot2::margin(
      t = mg$top %||% 6,
      r = mg$right %||% 6,
      b = mg$bottom %||% 12,
      l = mg$left %||% 6
    ),

    # ---- Panel ----
    panel.background = ggplot2::element_rect(
      fill   = panel_bg,
      colour = NA
    ),
    panel.grid.major = ggplot2::element_line(
      colour    = grid_colour,
      linewidth = lines$gridline$linewidth %||% 0.3
    ),
    panel.grid.minor = ggplot2::element_blank(),
    panel.border     = ggplot2::element_blank(),
    panel.spacing    = ggplot2::unit(
      sp$panel$facet_gutter %||% 6, "pt"
    ),

    # ---- Axes ----
    axis.title = ggplot2::element_text(
      family = family_light,
      face   = typo$axis_title$face %||% "plain",
      size   = typo$axis_title$size %||% 9,
      colour = axis_title_col
    ),
    axis.title.x = ggplot2::element_text(
      margin = ggplot2::margin(
        t = bp$axis_labels_to_axis_title %||% 3
      )
    ),
    axis.title.y = ggplot2::element_text(
      margin = ggplot2::margin(
        r = bp$axis_labels_to_axis_title %||% 3
      ),
      angle  = 90
    ),
    axis.text = ggplot2::element_text(
      family = family_light,
      face   = "plain",
      size   = typo$axis_value$size %||% 7,
      colour = axis_text_col
    ),
    axis.text.x = ggplot2::element_text(
      margin = ggplot2::margin(
        t = bp$panel_to_axis_labels %||% 6
      )
    ),
    axis.text.y = ggplot2::element_text(
      hjust = 1,
      margin = ggplot2::margin(
        r = bp$panel_to_axis_labels %||% 6
      )
    ),
    axis.line = ggplot2::element_blank(),
    axis.ticks = ggplot2::element_line(
      colour    = axis_line_col,
      linewidth = lines$ticks$linewidth %||% 0.3
    ),
    axis.ticks.length = ggplot2::unit(
      lines$ticks$length %||% 4, "pt"
    ),

    # ---- Legend ----
    legend.position  = "top",
    legend.justification = "left",
    legend.direction = "horizontal",
    legend.background = ggplot2::element_rect(
      fill   = "transparent",
      colour = NA
    ),
    legend.key = ggplot2::element_rect(
      fill   = "transparent",
      colour = NA
    ),
    legend.title = ggplot2::element_blank(),
    legend.text = ggplot2::element_text(
      family = family_light,
      face   = "plain",
      size   = typo$labels$size %||% 7,
      colour = if (mode == "dark") "#ffffff" else typo$labels$colour %||% "#4c5465"
    ),
    legend.key.size  = ggplot2::unit(sp_medium, "pt"),
    legend.spacing.x = ggplot2::unit(
      sp$legend$entry_spacing_horizontal %||% 24, "pt"
    ),
    legend.margin = ggplot2::margin(
      b = ts$legend_to_panel %||% 6
    ),

    # ---- Strip (facet labels) ----
    strip.background = ggplot2::element_rect(
      fill   = "transparent",
      colour = NA
    ),
    strip.text = ggplot2::element_text(
      family = family,
      face   = "bold",
      size   = typo$graph_title$size %||% 7,
      colour = if (mode == "dark") "#ffffff" else typo$graph_title$colour %||% "#1b3c80",
      hjust  = 0,
      margin = ggplot2::margin(b = sp_small)
    ),

    # ---- Complete theme flag ----
    complete = TRUE
  )
}


#' Chart-type style adjustments
#'
#' Applies chart-type-specific overrides on top of the base
#' ITF theme. Call this \emph{after} \code{theme_itf()} to
#' fine-tune gridlines, axis expansion, and other per-chart
#' settings.
#'
#' @param style One of \code{"bar"}, \code{"stacked_bar"},
#'   \code{"time_series"}, \code{"area"}, \code{"scatter"}.
#' @return A list of ggplot2 theme and scale adjustments that
#'   can be added to a plot with \code{+}.
#' @export
#' @examples
#' library(ggplot2)
#' ggplot(mtcars, aes(x = factor(cyl))) +
#'   geom_bar() +
#'   theme_itf() +
#'   itf_style("bar")
itf_style <- function(style = "bar") {

  cfg <- itf_load_config()
  grid_colour <- cfg$lines$gridline$colour %||% "#e7e9ee"
  grid_lw     <- cfg$lines$gridline$linewidth %||% 0.3

  switch(style,

    "bar" = , "stacked_bar" = list(
      # Vertical gridlines only (value axis is x for horizontal bars,
      # y for vertical bars — we handle the common vertical-bar case
      # here; for coord_flip, the researcher adds the flip)
      ggplot2::theme(
        panel.grid.major.x = ggplot2::element_line(
          colour    = grid_colour,
          linewidth = grid_lw
        ),
        panel.grid.major.y = ggplot2::element_blank()
      ),
      # Remove the gap between bars and axis
      ggplot2::scale_y_continuous(expand = ggplot2::expansion(mult = c(0, 0.05)))
    ),

    "time_series" = list(
      # Horizontal gridlines only
      ggplot2::theme(
        panel.grid.major.x = ggplot2::element_blank(),
        panel.grid.major.y = ggplot2::element_line(
          colour    = grid_colour,
          linewidth = grid_lw
        )
      )
    ),

    "area" = list(
      # Horizontal gridlines only, data starts at zero
      ggplot2::theme(
        panel.grid.major.x = ggplot2::element_blank(),
        panel.grid.major.y = ggplot2::element_line(
          colour    = grid_colour,
          linewidth = grid_lw
        )
      ),
      ggplot2::scale_y_continuous(expand = ggplot2::expansion(mult = c(0, 0.05)))
    ),

    "scatter" = list(
      # Both axis gridlines for scatter
      ggplot2::theme(
        panel.grid.major.x = ggplot2::element_line(
          colour    = grid_colour,
          linewidth = grid_lw
        ),
        panel.grid.major.y = ggplot2::element_line(
          colour    = grid_colour,
          linewidth = grid_lw
        )
      )
    ),

    # Default: return nothing if style not recognised
    {
      warning("Unknown style: '", style, "'. No adjustments applied.",
              call. = FALSE)
      list()
    }
  )
}


#' ITF colour scale for discrete/categorical data
#'
#' Applies the ITF qualitative colour palette to fill or
#' colour aesthetics.
#'
#' @param ... Additional arguments passed to
#'   \code{\link[ggplot2]{discrete_scale}}.
#' @return A ggplot2 scale object.
#' @export
#' @examples
#' library(ggplot2)
#' ggplot(mtcars, aes(factor(cyl), fill = factor(cyl))) +
#'   geom_bar() +
#'   scale_fill_itf()
scale_fill_itf <- function(...) {
  pal <- itf_colours()
  ggplot2::scale_fill_manual(values = pal, ...)
}


#' @rdname scale_fill_itf
#' @export
scale_colour_itf <- function(...) {
  pal <- itf_colours()
  ggplot2::scale_colour_manual(values = pal, ...)
}

#' @rdname scale_fill_itf
#' @export
scale_color_itf <- scale_colour_itf


#' Set ITF geom defaults
#'
#' Updates ggplot2's global geom defaults to use ITF colours
#' and styling. Called automatically when the package loads,
#' but can also be called manually to reset defaults.
#'
#' @param mode Either \code{"light"} or \code{"dark"}.
#' @export
itf_set_geom_defaults <- function(mode = "light") {

  cfg <- itf_load_config()
  pal <- itf_colours()

  primary_col <- pal[1]  # highlight_1 blue

  if (mode == "dark") {
    text_col <- "#ffffff"
  } else {
    text_col <- cfg$typography$callout$colour %||% "#1b3c80"
  }

  # Points
  ggplot2::update_geom_defaults("point", list(
    colour = primary_col,
    size   = 2.5
  ))

  # Lines
  ggplot2::update_geom_defaults("line", list(
    colour    = primary_col,
    linewidth = cfg$lines$data_line$linewidth %||% 1.0
  ))

  # Bars / columns
  ggplot2::update_geom_defaults("bar", list(
    fill = primary_col
  ))

  ggplot2::update_geom_defaults("col", list(
    fill = primary_col
  ))

  # Text labels (data annotations)
  ggplot2::update_geom_defaults("text", list(
    family = cfg$typography$family_light %||% "Noto Sans",
    size   = cfg$typography$callout$size %||% 9,
    colour = text_col
  ))

  invisible(NULL)
}


#' ITF save function
#'
#' Saves a ggplot to file using ITF standard dimensions
#' and resolution. Wraps \code{\link[ggplot2]{ggsave}} with
#' sensible defaults from the config.
#'
#' @param plot A ggplot2 plot object.
#' @param filename Output filename (including extension).
#' @param frame One of the named frame sizes from the config:
#'   \code{"portrait"}, \code{"square"}, \code{"landscape_l"},
#'   \code{"landscape_m"}, \code{"landscape_s"}, \code{"landscape_xs"}.
#'   If NULL, uses the default chart dimensions from the config.
#' @param width Width in mm. Overrides frame if provided.
#' @param height Height in mm. Overrides frame if provided.
#' @param dpi Resolution. Defaults to config value (300).
#' @param device Output format. Defaults to config value ("png").
#' @param bg Background colour. Defaults to config value.
#' @param ... Additional arguments passed to \code{ggsave}.
#' @export
itf_save <- function(plot,
                     filename,
                     frame = NULL,
                     width = NULL,
                     height = NULL,
                     dpi = NULL,
                     device = NULL,
                     bg = NULL,
                     ...) {

  cfg_export <- itf_token("export")

  # Resolve dimensions
  if (!is.null(frame)) {
    frames <- cfg_export$frame_sizes
    if (!frame %in% names(frames)) {
      stop(
        "Unknown frame: '", frame, "'. Choose from: ",
        paste(names(frames), collapse = ", "),
        call. = FALSE
      )
    }
    f <- frames[[frame]]
    width  <- width %||% f$width
    height <- height %||% f$height
  }

  width  <- width %||% cfg_export$chart_width %||% 163
  height <- height %||% cfg_export$chart_height %||% 100
  dpi    <- dpi %||% cfg_export$dpi %||% 300
  device <- device %||% cfg_export$device %||% "png"
  bg     <- bg %||% cfg_export$bg %||% "#FFFFFF"

  ggplot2::ggsave(
    filename = filename,
    plot     = plot,
    width    = width,
    height   = height,
    dpi      = dpi,
    device   = device,
    bg       = bg,
    units    = "mm",
    ...
  )
}


# ---- Null-coalescing operator ----
# (Used throughout for safe fallback values)
`%||%` <- function(a, b) if (!is.null(a)) a else b
