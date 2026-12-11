#' Read a public Parkinson's disease voice dataset
#'
#' @param study Either `"telemonitoring"` for UCI 189 or `"istanbul"` for the
#'   labeled training file from UCI 301.
#'
#' @return A data frame with one row per released recording. Both studies have
#'   `id`, `jitter` (local jitter, in percent), and `updrs`. Oxford additionally
#'   has `age`, `sex`, and recruitment `day`. Istanbul additionally has `pd`
#'   (case status) and `recording` (the documented within-person task order).
#' @export
read_voice_data <- function(study = c("telemonitoring", "istanbul")) {
  study <- match.arg(study)
  if (study == "telemonitoring") {
    path <- system.file("extdata", "parkinsons_updrs.data", package = "finalproject",
                        mustWork = TRUE)
    recordings <- utils::read.csv(path, check.names = FALSE)
    return(data.frame(
      id = recordings[["subject#"]],
      day = recordings$test_time,
      age = recordings$age,
      sex = factor(recordings$sex, levels = c(0, 1), labels = c("Male", "Female")),
      jitter = 100 * recordings[["Jitter(%)"]],
      updrs = recordings$total_UPDRS
    ))
  }

  path <- system.file("extdata", "parkinson_istanbul_train.txt", package = "finalproject",
                      mustWork = TRUE)
  recordings <- utils::read.csv(path, header = FALSE)
  blocks <- rle(recordings[[1L]])
  stopifnot(ncol(recordings) == 29L, !anyDuplicated(blocks$values),
            all(blocks$lengths == 26L), all(recordings[[29L]] %in% 0:1))
  data.frame(
    id = recordings[[1L]],
    recording = sequence(blocks$lengths),
    jitter = recordings[[2L]],
    updrs = recordings[[28L]],
    pd = recordings[[29L]] == 1L
  )
}

#' Summarize the UPDRS difference per doubling of jitter
#'
#' @param model An `lm` model that uses `log2_jitter` as an untransformed main
#'   effect, with one observation per participant.
#'
#' @return A one-row data frame with the sample size, slope, and 95 percent
#'   model-based confidence interval. The slope is on the original UPDRS scale.
#' @export
jitter_effect <- function(model) {
  interval <- stats::confint(model, parm = "log2_jitter")
  data.frame(
    Participants = stats::nobs(model),
    Estimate = unname(stats::coef(model)["log2_jitter"]),
    Lower = interval[1, 1],
    Upper = interval[1, 2]
  )
}
