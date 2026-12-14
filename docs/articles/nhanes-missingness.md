# NHANES Option 3: Missing income and systolic blood pressure

## Question and data

How much does the handling of missing income change the estimated
association between income relative to the poverty threshold and
systolic blood pressure among adults aged 40 and older? We use the
2011–2012 cycle of the course’s
[`NHANES::NHANESraw`](https://rdrr.io/pkg/NHANES/man/NHANES.html) data,
version 2.1.4. Each row is one participant. We retain the survey design
variables and use the two-year examination weight because blood pressure
was measured during the examination. The package data are an educational
extract. [NHANES package
data](https://search.r-project.org/CRAN/refmans/NHANES/html/NHANES.html)
· [CDC demographics and
weights](https://wwwn.cdc.gov/Nchs/Data/Nhanes/Public/2011/DataFiles/DEMO_G.htm)
· [CDC blood pressure
measurements](https://wwwn.cdc.gov/Nchs/Data/Nhanes/Public/2011/DataFiles/BPX_G.htm)

The exposure is the ratio of family income to the poverty threshold
(`Poverty`). A value of 1 is the threshold and values at or above 5 are
released as 5. CDC does not calculate the ratio when detailed income is
unavailable, including some responses that only indicate whether income
is above or below \$20,000. The public field does not identify the
reason for each missing ratio. The outcome is recorded average systolic
blood pressure (`BPSysAve`, mm Hg). We adjust for age, recorded sex,
reported race and ethnicity, and education because these variables can
be associated with both the exposure and the outcome. [CDC
income-to-poverty
codebook](https://wwwn.cdc.gov/Nchs/Data/Nhanes/Public/2011/DataFiles/DEMO_G.htm)

## Who has a missing value?

The comparison focuses on missing income in a fixed domain with measured
blood pressure and observed adjustment variables. Survey weights,
strata, and primary sampling units are used in descriptive estimates and
regressions.

``` r

library(ggplot2)
```

    Warning: package 'ggplot2' was built under R version 4.5.3

``` r

cycle <- subset(NHANES::NHANESraw, SurveyYr == "2011_12")
exam <- subset(cycle, is.finite(WTMEC2YR) & WTMEC2YR > 0)
stopifnot(!anyDuplicated(exam$ID))
exam$eligible <- with(exam, Age >= 40 & complete.cases(BPSysAve, Sex, Race1, Education))
exam$missing_income <- as.integer(is.na(exam$Poverty))
exam$age_band <- cut(exam$Age, breaks = c(40, 50, 60, 70, Inf), right = FALSE,
                    labels = c("40–49", "50–59", "60–69", "70+"))

make_design <- function(data) {
  survey::svydesign(ids = ~SDMVPSU, strata = ~SDMVSTRA, weights = ~WTMEC2YR,
                    data = data, nest = TRUE)
}

analytic <- subset(exam, eligible)
design <- subset(make_design(exam), eligible)
flow <- data.frame(
  Stage = c("Cycle participants", "Positive examination weight",
            "Examined, age 40+", "Age 40+ with systolic blood pressure",
            "Also has all adjustment variables", "Also has income ratio"),
  Participants = c(nrow(cycle), nrow(exam), sum(exam$Age >= 40),
                   sum(exam$Age >= 40 & !is.na(exam$BPSysAve)), nrow(analytic),
                   sum(!analytic$missing_income))
)
knitr::kable(flow)
```

| Stage                                | Participants |
|:-------------------------------------|-------------:|
| Cycle participants                   |         9756 |
| Positive examination weight          |         9338 |
| Examined, age 40+                    |         3441 |
| Age 40+ with systolic blood pressure |         3289 |
| Also has all adjustment variables    |         3287 |
| Also has income ratio                |         2997 |

``` r

missing_by <- function(group, name) {
  rates <- survey::svyby(~missing_income, group, design, survey::svymean, vartype = NULL)
  counts <- table(analytic[[all.vars(group)]])
  data.frame(Grouping = name, Group = rates[[1L]],
             Participants = as.integer(counts[as.character(rates[[1L]])]),
             `Missing income (%)` = 100 * rates$missing_income, check.names = FALSE)
}
knitr::kable(rbind(missing_by(~age_band, "Age"), missing_by(~Education, "Education")),
             digits = 1, caption = "Unweighted sample counts and survey-weighted shares missing income")
```

| Grouping  | Group          | Participants | Missing income (%) |
|:----------|:---------------|-------------:|-------------------:|
| Age       | 40–49          |          834 |                5.6 |
| Age       | 50–59          |          831 |                6.3 |
| Age       | 60–69          |          845 |                5.1 |
| Age       | 70+            |          777 |                9.9 |
| Education | 8th Grade      |          406 |               10.9 |
| Education | 9 - 11th Grade |          501 |               11.0 |
| Education | High School    |          718 |                7.4 |
| Education | Some College   |          879 |                5.7 |
| Education | College Grad   |          783 |                4.1 |

Unweighted sample counts and survey-weighted shares missing income

``` r

observed <- survey::svymean(~BPSysAve + Poverty, subset(design, missing_income == 0L))
overall_missing <- survey::svymean(~missing_income, design)
```

Income was missing for 290 of 3287 eligible participants, or 6.5% after
weighting. Among participants with observed income, the weighted means
were 3.11 for the income-to-poverty ratio and 125.7 mm Hg for systolic
blood pressure. In the weighted sample, the share with missing income
was 11.0% among adults with 9–11 years of education and 4.1% among
college graduates. This pattern motivates including education in the
imputation model. We cannot observe how missingness relates to the
unreported income itself.

## Compare assumptions about missing income

We estimate the adjusted difference in systolic blood pressure per
one-unit increase in the income-to-poverty ratio. The complete-case
model uses only participants with recorded income. The
multiple-imputation model uses 40 predictive mean matching draws. This
method fits a model for income and uses observed values from
participants with similar predicted income as donors. Predictors include
blood pressure, the adjustment variables, log examination weight,
sampling stratum, and the primary sampling unit (PSU) indicator. With
just one imputed variable and complete predictors, one iteration per
imputation is sufficient. Under the missing-at-random (MAR) assumption,
two people with the same model predictors have the same probability of
missing income regardless of their income ratio. [Predictive mean
matching
documentation](https://amices.org/mice/reference/mice.impute.pmm.html)

``` r

fit_income <- function(income) {
  records <- exam
  records$Poverty[records$eligible] <- income
  survey::svyglm(BPSysAve ~ Poverty + Age + Sex + Race1 + Education,
                 design = subset(make_design(records), eligible & !is.na(Poverty)))
}

fit_cc <- fit_income(analytic$Poverty)
imp_input <- data.frame(
  analytic[c("Poverty", "BPSysAve", "Age", "Sex", "Race1", "Education")],
  log_weight = log(analytic$WTMEC2YR), stratum = factor(analytic$SDMVSTRA),
  psu = factor(analytic$SDMVPSU)
)
method <- setNames(rep("", ncol(imp_input)), names(imp_input))
method["Poverty"] <- "pmm"
predictors <- mice::make.predictorMatrix(imp_input)
predictors[setdiff(rownames(predictors), "Poverty"), ] <- 0L
imp <- mice::mice(imp_input, m = 40, maxit = 1, method = method,
                  predictorMatrix = predictors, printFlag = FALSE, seed = 260)
```

In the missing-not-at-random (MNAR) sensitivity scenarios, we shift only
imputed income values down or up by one ratio unit and keep them within
the released 0–5 range. The shifts represent hypothetical differences
after accounting for the predictors. Each scenario uses the same
starting imputation draws. We pool the regression coefficients and their
design-based variances using Rubin’s rules, with the complete-data
survey regression degrees of freedom for the small-sample adjustment.
The reported intervals are conditional on the chosen scenario. [Pooling
documentation](https://amices.org/mice/reference/pool.scalar.html)

``` r

imputed <- mice::complete(imp, action = "all")
missing <- analytic$missing_income == 1L
stopifnot(is.null(imp$loggedEvents), all(vapply(imputed, function(record) {
  !anyNA(record$Poverty) && identical(record$Poverty[!missing], analytic$Poverty[!missing])
}, logical(1))))

estimate_row <- function(label, estimate, variance, df, n) {
  half_width <- qt(0.975, df = df) * sqrt(variance)
  data.frame(Approach = label, Participants = n, Estimate = unname(estimate),
             Lower = unname(estimate - half_width), Upper = unname(estimate + half_width))
}

pool_shift <- function(shift, label) {
  fits <- lapply(imputed, function(completed) {
    income <- completed$Poverty
    income[missing] <- pmax(0, pmin(5, income[missing] + shift))
    fit_income(income)
  })
  estimates <- vapply(fits, function(fit) coef(fit)[["Poverty"]], numeric(1))
  variances <- vapply(fits, function(fit) vcov(fit)["Poverty", "Poverty"], numeric(1))
  complete_df <- df.residual(fits[[1L]])
  pooled <- mice::pool.scalar(estimates, variances, n = complete_df + 1L, k = 1L)
  estimate_row(label, pooled$qbar, pooled$t, pooled$df, nrow(analytic))
}

results <- rbind(
  estimate_row("Complete cases", coef(fit_cc)["Poverty"], vcov(fit_cc)["Poverty", "Poverty"],
               df.residual(fit_cc), sum(!missing)),
  pool_shift(0, "Multiple imputation"),
  pool_shift(-1, "Imputed income lower"),
  pool_shift(1, "Imputed income higher")
)
knitr::kable(results, digits = 2,
             col.names = c("Approach", "Participants", "Difference (mm Hg)", "95% CI lower", "95% CI upper"))
```

| Approach | Participants | Difference (mm Hg) | 95% CI lower | 95% CI upper |
|:---|---:|---:|---:|---:|
| Complete cases | 2997 | -0.64 | -1.26 | -0.01 |
| Multiple imputation | 3287 | -0.62 | -1.34 | 0.10 |
| Imputed income lower | 3287 | -0.60 | -1.30 | 0.11 |
| Imputed income higher | 3287 | -0.63 | -1.32 | 0.05 |

``` r

results$Approach <- factor(results$Approach, levels = rev(results$Approach))
ggplot(results, aes(Estimate, Approach)) +
  geom_vline(xintercept = 0, linetype = "dashed", color = "#738088") +
  geom_errorbar(aes(xmin = Lower, xmax = Upper), orientation = "y", width = .16,
                color = "#1D6572") +
  geom_point(size = 2.8, color = "#1D6572") +
  labs(x = "Adjusted systolic BP difference per one-unit higher income ratio (mm Hg)", y = NULL) +
  theme_minimal(base_size = 12)
```

![Four estimates of the income to systolic blood pressure association,
with confidence intervals, under different missing income
assumptions.](nhanes-missingness_files/figure-html/unnamed-chunk-5-1.png)

## Interpretation

The complete-case estimate was -0.64 mm Hg per one-unit higher
income-to-poverty ratio. The multiple-imputation estimate was -0.62 mm
Hg. The four point estimates are close. After imputation, all three
intervals include zero, so the data leave the direction of this modest
association uncertain under the imputation assumptions considered.

### Limitations

The analysis concerns examined adults with an observed outcome and
adjustment variables. It leaves out adults missing those fields and
cannot assess selection related to their absence. A cross-sectional
association may also reflect treatment, chronic conditions, or other
factors unavailable in the model. The released ratio’s top code limits
comparisons at the high end of the income distribution.
