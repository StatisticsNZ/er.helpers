
#' write_gpkg
#'
#' Can't write gpkg directly to network server
#' This function takes an sf object, or named list of sf objects and filepath to write to
#' Writes a temp file to local home drive and then moves it to the filepath
#' Dependencies: sf, magrittr
#'
#' @param .data
#' @param .filepath_to_write
#'
#' @returns
#' @export
#'
#'
#' @examples
write_gpkg <- function(
    .data,
    .filepath_to_write,
    layer_name = "",
    .append = FALSE
) {

  tmp_gpkg <- tempfile(fileext = ".gpkg")
  on.exit(unlink(tmp_gpkg, force = TRUE), add = TRUE)

  if (inherits(.data, "sf")) {

    if (layer_name == "") {
      stop("please supply a feature layer name")
    }

    # single layer
    sf::st_write(
      obj = .data,
      dsn = tmp_gpkg,
      layer = layer_name,
      append = .append,
      quiet = TRUE
    )

  } else if (is.list(.data)) {

    if (is.null(names(.data)) || any(names(.data) == "")) {
      stop("If .data is a list, it must be a named list of sf objects.")
    }

    if (!all(vapply(.data, inherits, logical(1), what = "sf"))) {
      stop("All elements of .data must be sf objects.")
    }

    purrr::iwalk(
      .data,
      ~ sf::st_write(
        obj = .x,
        dsn = tmp_gpkg,
        layer = .y,
        append = TRUE,
        quiet = TRUE
      )
    )

  } else {

    stop(".data must be an sf object or a named list of sf objects.")

  }

  dest_path <- normalizePath(.filepath_to_write, mustWork = FALSE)
  dest_dir <- dirname(dest_path)

  if (!dir.exists(dest_dir)) {
    dir.create(dest_dir, recursive = TRUE)
  }

  success <- file.copy(
    from = tmp_gpkg,
    to = dest_path,
    overwrite = TRUE
  )

  if (!success) {
    stop(
      "Failed to copy GeoPackage to network location: ", dest_path,
      "\nCheck permissions or whether the file is currently locked open in ArcGIS Pro."
    )
  }

  invisible(dest_path)
}