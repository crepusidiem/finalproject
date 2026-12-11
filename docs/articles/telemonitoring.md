# Voice jitter and severity in the Oxford telemonitoring study

## Objective and source

Among people with early Parkinson’s disease, is greater vocal jitter
during a sustained /a/ associated with a higher total Unified
Parkinson’s Disease Rating Scale (UPDRS) score? Jitter measures how much
the period of vocal-fold vibration varies from cycle to cycle. A higher
UPDRS score indicates greater symptom severity.

The Oxford telemonitoring study collected repeated sustained phonations
at home from people with early-stage Parkinson’s disease recruited
through six US centers. The published analytic cohort remained
unmedicated over six months. Clinicians assessed severity at baseline,
three months, and six months. The public dataset contains linearly
interpolated scores aligned to each recording. The bundled
`parkinsons_updrs.data` is the original data file from the UCI 189
archive, licensed CC BY 4.0. [UCI dataset, Tsanas and Little
(2009)](https://doi.org/10.24432/C5ZS3N) · [Study report, Tsanas et
al. (2010)](https://doi.org/10.1109/TBME.2009.2036000)

## Analytic cohort

The primary window includes days 0 through just before day 30 after
recruitment. We exclude rows with non-finite or nonpositive jitter,
missing scores, or missing covariates. Each participant contributes one
row with their median jitter and median interpolated total UPDRS from
the same eligible recordings. This gives the same model weight to
participants with different numbers of recordings. We adjust for age and
recorded sex because they can affect voice characteristics and may be
associated with motor or functional severity.

``` r

library(finalproject)
library(ggplot2)
```

    Warning: package 'ggplot2' was built under R version 4.5.3

``` r

recordings <- read_voice_data("telemonitoring")
eligible_recording <- with(recordings,
  complete.cases(id, day, age, sex, jitter, updrs) &
    is.finite(day) & is.finite(age) & is.finite(jitter) & jitter > 0 & is.finite(updrs)
)

summarize_window <- function(days) {
  selected <- subset(recordings, eligible_recording & day >= 0 & day < days)
  people <- lapply(split(selected, selected$id), function(person) {
    stopifnot(length(unique(person$age)) == 1L, length(unique(person$sex)) == 1L)
    data.frame(id = person$id[1L], age = person$age[1L], sex = person$sex[1L],
               jitter = median(person$jitter), updrs = median(person$updrs),
               recordings = nrow(person))
  })
  people <- do.call(rbind, people)
  people$log2_jitter <- log2(people$jitter)
  people
}

people <- summarize_window(30)
stopifnot(!anyDuplicated(people$id))
flow <- data.frame(
  Stage = c("Released data", "Recorded on days 0 to <30", "Eligible in days 0 to <30"),
  Recordings = c(nrow(recordings), sum(recordings$day >= 0 & recordings$day < 30, na.rm = TRUE),
                 sum(people$recordings)),
  Participants = c(length(unique(recordings$id)),
                   length(unique(subset(recordings, day >= 0 & day < 30)$id)), nrow(people))
)
knitr::kable(flow)
```

| Stage                      | Recordings | Participants |
|:---------------------------|-----------:|-------------:|
| Released data              |       5875 |           42 |
| Recorded on days 0 to \<30 |        907 |           42 |
| Eligible in days 0 to \<30 |        907 |           42 |

The source has 0 recording rows with missing or invalid analysis fields
and 12 rows dated before recruitment. The 30-day analysis includes 14
participants recorded as female and 28 recorded as male.

``` r

descriptive <- vapply(people[c("age", "jitter", "updrs", "recordings")],
                      quantile, numeric(3), probs = c(.25, .5, .75))
knitr::kable(t(descriptive), digits = 2, col.names = c("Q1", "Median", "Q3"),
             row.names = TRUE, caption = "Participant-level distributions")
```

|            |    Q1 | Median |    Q3 |
|:-----------|------:|-------:|------:|
| age        | 58.00 |  65.00 | 72.00 |
| jitter     |  0.39 |   0.52 |  0.63 |
| updrs      | 18.40 |  26.55 | 34.21 |
| recordings | 18.00 |  23.00 | 24.00 |

Participant-level distributions

## Association with total UPDRS

The model uses log base 2 jitter. The slope estimates the mean
difference in total UPDRS points for a doubling of jitter. The table
includes the unadjusted estimate for comparison and age- and
sex-adjusted estimates for the primary and alternate windows. The 95%
intervals are model-based.

``` r

fit_adjusted <- function(data) lm(updrs ~ log2_jitter + age + sex, data = data)
adjusted <- fit_adjusted(people)
results <- rbind(
  "30 days, unadjusted" = jitter_effect(lm(updrs ~ log2_jitter, data = people)),
  "30 days, adjusted" = jitter_effect(adjusted),
  "14 days, adjusted" = jitter_effect(fit_adjusted(summarize_window(14))),
  "60 days, adjusted" = jitter_effect(fit_adjusted(summarize_window(60)))
)
knitr::kable(results, digits = 2, row.names = TRUE,
             col.names = c("Participants", "UPDRS difference", "95% CI lower", "95% CI upper"))
```

|                     | Participants | UPDRS difference | 95% CI lower | 95% CI upper |
|:--------------------|-------------:|-----------------:|-------------:|-------------:|
| 30 days, unadjusted |           42 |             4.51 |        -0.68 |         9.71 |
| 30 days, adjusted   |           42 |             3.75 |        -1.46 |         8.96 |
| 14 days, adjusted   |           39 |             1.92 |        -3.29 |         7.13 |
| 60 days, adjusted   |           42 |             3.53 |        -2.29 |         9.35 |

``` r

ggplot(people, aes(log2_jitter, updrs)) +
  geom_smooth(method = "lm", formula = y ~ x, color = "#21556B", fill = "#C7DDE5") +
  geom_point(color = "#21556B", alpha = .8, size = 2.5) +
  scale_x_continuous(labels = function(x) format(2^x, trim = TRUE)) +
  labs(x = "Median local jitter (%) on a doubling scale", y = "Median total UPDRS",
       caption = "One point per participant. The line shows the unadjusted fit.") +
  theme_minimal(base_size = 13)
```

![Scatterplot of each Oxford participant's median local jitter and
median total UPDRS, with an unadjusted fitted line and confidence
band.](telemonitoring_files/figure-html/unnamed-chunk-4-1.png)

## Interpretation and limitations

In the 30-day analysis, doubling jitter was associated with an adjusted
difference of **+3.7 points (95% CI -1.5 to 9.0)**. The positive
estimate suggests that participants with greater jitter tended to have
higher severity scores. The interval includes zero, so these data leave
both the size and the direction of the association uncertain.

The 14- and 60-day windows also gave positive estimates with intervals
spanning zero. Only 39 people contributed a recording in the 14-day
window, so that estimate also reflects a change in cohort composition.

The outcome summarizes scores produced by interpolation. Total UPDRS
also includes speech-related items, which may account for some
association between jitter and the clinical score. These data support a
comparison of symptom levels across participants near recruitment.
Evaluation of symptom tracking within the same person would require
repeated observed clinical ratings and a design that accounts for time
and treatment. Generalizability is limited by recruitment of people with
early disease who completed sufficient home testing.
