
#' write_gpkg
#'
#' Can't write gpkg to network server
#' This function takes an sf object and filepath to write 
#' Writes a temp file to local home drive and then moves it to the filepath
#' Dependencies: sf, magrittr
#'
#' @param .data (sf object - preferably wide data)
#' @param .filepath_to_write (file path and file name with ".gpkg" extension)
#'
#' @returns
#' @export writes geopackage to destination, returns new file address silently
#'
#'
#' @examples
write_gpkg <- function(.data, .filepath_to_write, .layer_name = "sites"){

  tmp_gpkg <- tempfile(fileext = ".gpkg")
  on.exit(unlink(tmp_gpkg, force = TRUE), add = TRUE)

  st_write(
    obj = .data,
    dsn = tmp_gpkg,
    layer = .layer_name,
    append = FALSE,
    quiet = TRUE
  )

  dest_path <- normalizePath(.filepath_to_write, mustWork = FALSE)
  dest_dir <- dirname(dest_path)
  if (!dir.exists(dest_dir)) {
    dir.create(dest_dir, recursive = TRUE)
  }

  # Catches file-lock errors if someone has the .gpkg open in ArcGIS Pro
  success <- file.copy(from = tmp_gpkg, to = dest_path, overwrite = TRUE)

  if (!success) {
    stop(
      "Failed to copy GeoPackage to network location: ", dest_path,
      "\nCheck permissions or whether the file is currently locked open in ArcGIS Pro."
    )
  }

  # returns destination path silently incase it nees to be captured in a pipe
  invisible(dest_path)
}