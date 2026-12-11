#' Tidy the waterborne records in the course's CDC outbreak snapshot
#'
#' @param records The list returned by `data(waterborne, package = "finalproject")`.
#'
#' @return A data frame with one row per outbreak whose primary transmission
#'   mode is `Water`. `onset_month` records the month of earliest illness onset
#'   using the first day as a placeholder. The case counts preserve missing
#'   quantities and recorded zeroes. `known_status` is the released number of
#'   primary cases with known hospitalization status.
#' @export
tidy_water_outbreaks <- function(records) {
  field <- function(rows, name) {
    vapply(rows, function(row) {
      value <- row[[name]]
      if (length(value) == 0L) NA_character_ else as.character(value)
    }, character(1L))
  }

  water <- records[field(records, "primary_mode") %in% "Water"]
  year <- as.integer(field(water, "year"))
  month <- as.integer(field(water, "month"))
  data.frame(
    id = field(water, ":id"),
    year = year,
    onset_month = as.Date(sprintf("%04d-%02d-01", year, month), format = "%Y-%m-%d"),
    state = field(water, "state"),
    water_exposure = field(water, "water_exposure"),
    etiology = field(water, "etiology"),
    illnesses = as.integer(field(water, "illnesses")),
    hospitalizations = as.integer(field(water, "hospitalizations")),
    known_status = as.integer(field(water, "info_on_hospitalizations"))
  )
}
