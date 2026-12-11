# Voice jitter and clinician-assessed severity in the Istanbul speech study

## Objective and source

This analysis asks whether greater local jitter during a sustained /a/
is associated with higher physician-assessed Unified Parkinson’s Disease
Rating Scale (UPDRS) scores among patients with Parkinson’s disease in
Istanbul. Local jitter measures cycle-to-cycle variation in the period
of vocal-fold vibration.

The study recruited patients and healthy controls at the Cerrahpaşa
Faculty of Medicine, Istanbul University. Its labeled training file
contains 26 vocal tasks per participant, including three sustained
vowels, numbers, sentences, and words. A physician assessed UPDRS during
the clinical examination. The bundled `parkinson_istanbul_train.txt` is
the original `train_data.txt` from the UCI 301 archive, licensed CC BY
4.0. [UCI dataset, Kursun et
al. (2013)](https://doi.org/10.24432/C5NC8M) · [Study report, Sakar et
al. (2013)](https://doi.org/10.1109/JBHI.2013.2245674)

## Analytic cohort

We use the first recording per patient, which the source documents as
sustained /a/. The cohort is restricted to people with Parkinson’s
disease, and each patient contributes one recorded jitter and one UPDRS
score. The separate test file has no UPDRS column. The labeled public
file provides no participant-level age or sex for adjustment.

``` r

library(finalproject)
library(ggplot2)
```

    Warning: package 'ggplot2' was built under R version 4.5.3

``` r

recordings <- read_voice_data("istanbul")
stopifnot(all(tapply(recordings$pd, recordings$id, function(x) length(unique(x))) == 1L))
vowels <- subset(recordings, pd & recording == 1L)
people <- subset(vowels, complete.cases(jitter, updrs) &
                   is.finite(jitter) & jitter > 0 & is.finite(updrs))
people$log2_jitter <- log2(people$jitter)
stopifnot(!anyDuplicated(people$id))

flow <- data.frame(
  Stage = c("Labeled training file", "Parkinson's disease cases", "Sustained /a/, complete"),
  Recordings = c(nrow(recordings), sum(recordings$pd), nrow(people)),
  Participants = c(length(unique(recordings$id)), nrow(vowels), nrow(people))
)
knitr::kable(flow)
```

| Stage                     | Recordings | Participants |
|:--------------------------|-----------:|-------------:|
| Labeled training file     |       1040 |           40 |
| Parkinson’s disease cases |        520 |           20 |
| Sustained /a/, complete   |         20 |           20 |

Of the sustained /a/ recordings from patients with Parkinson’s disease,
0 were excluded for missing or invalid jitter or UPDRS.

``` r

descriptive <- vapply(people[c("jitter", "updrs")],
                      quantile, numeric(3), probs = c(.25, .5, .75))
knitr::kable(t(descriptive), digits = 2, col.names = c("Q1", "Median", "Q3"),
             row.names = TRUE, caption = "Participant-level distributions")
```

|        |    Q1 | Median |    Q3 |
|:-------|------:|-------:|------:|
| jitter |  0.42 |   0.62 |  0.93 |
| updrs  | 11.75 |  23.50 | 34.00 |

Participant-level distributions

## Association with physician-assessed UPDRS

We report the estimated difference in UPDRS points per doubling of
jitter from an unadjusted linear regression. To assess whether any one
participant drives the estimate, we repeat the analysis after leaving
out each participant in turn.

``` r

fit <- lm(updrs ~ log2_jitter, data = people)
result <- jitter_effect(fit)
knitr::kable(result, digits = 2,
             col.names = c("Participants", "UPDRS difference", "95% CI lower", "95% CI upper"))
```

| Participants | UPDRS difference | 95% CI lower | 95% CI upper |
|-------------:|-----------------:|-------------:|-------------:|
|           20 |             5.67 |        -2.61 |        13.96 |

``` r

omission_estimates <- vapply(seq_len(nrow(people)), function(i) {
  jitter_effect(lm(updrs ~ log2_jitter, data = people[-i, ]))$Estimate
}, numeric(1))
```

``` r

ggplot(people, aes(log2_jitter, updrs)) +
  geom_smooth(method = "lm", formula = y ~ x, color = "#21556B", fill = "#C7DDE5") +
  geom_point(color = "#21556B", alpha = .8, size = 2.5) +
  scale_x_continuous(labels = function(x) format(2^x, trim = TRUE)) +
  labs(x = "Local jitter (%) on a doubling scale", y = "Physician-assessed UPDRS",
       caption = "One sustained /a/ recording per participant.") +
  theme_minimal(base_size = 13)
```

![Scatterplot of local jitter and physician-assessed UPDRS for the
Istanbul participants, with a fitted line and model-based confidence
band.](istanbul_files/figure-html/unnamed-chunk-4-1.png)

## Interpretation and limitations

Doubling jitter was associated with an unadjusted difference of **+5.7
points (95% CI -2.6 to 14.0)**. Across the single-participant omissions,
the point estimate ranged from **4.4 to 7.2 points**. The full-sample
confidence interval includes zero. The small sample limits precision,
and unavailable participant-level demographics leave potential
confounding by age and sex.

The Oxford and Istanbul analyses ask a similar question in different
recording settings. The Istanbul file provides a score from the clinical
examination and labels it as UPDRS. Oxford documents its endpoint as
interpolated total UPDRS. Differences in the outcome documentation,
recording protocol, and available covariates limit comparability, so the
estimates are reported by cohort. This clinic dataset is cross-sectional
and cannot show how an individual’s voice changes as Parkinson’s disease
progresses.
