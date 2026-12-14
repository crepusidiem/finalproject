# CDC waterborne outbreaks: Incomplete hospitalization reporting

## Question and source

Among reported waterborne outbreaks, how do hospitalization proportions
vary across water exposures, and how much could missing hospitalization
status change those proportions?

We use `data/waterborne.rda` from the BST 260 template, a fixed snapshot
of the CDC’s National Outbreak Reporting System (NORS) dataset
`5xkq-dg7x`. The bundled API response stores one list element per
outbreak report. CDC’s catalog lists December 20, 2024 as the data
update date. The analysis uses the bundled file so later changes to the
public API do not alter the results. CDC defines the fields as earliest
reported illness onset year and month, primary mode of transmission,
estimated total primary cases (`illnesses`), hospitalized primary cases,
and the number of primary cases with information on hospitalization. We
retain outbreaks with `primary_mode == "Water"` and onset during
2009–2023. NORS expanded reporting in 2009, and 2023 is the last onset
year in this snapshot. [Course data
documentation](https://vjcitn.github.io/bst260project-template/reference/waterborne.html)
· [CDC NORS data
dictionary](https://data.cdc.gov/Foodborne-Waterborne-and-Related-Diseases/NORS/5xkq-dg7x/about_data)
· [CDC reporting and
limitations](https://www.cdc.gov/nors/data/index.html)

## Prepare the outbreak reports

We distinguish drinking water, treated recreational water, and untreated
recreational water. Reports classified as other or environmental,
undetermined, or multiple exposures form a separate group. Each outbreak
appears once. For the few reports with a recorded hospitalization count
and a missing follow-up denominator, the reported hospitalized cases
supply a minimum number of cases with known status. Missing
hospitalization counts can contribute zero documented hospitalizations
when the known-status count is zero or missing. Their unobserved
statuses remain unknown. We exclude reports with conflicting counts or
an unusable total from hospitalization summaries and show the number
excluded.

``` r

library(finalproject)
library(ggplot2)
```

    Warning: package 'ggplot2' was built under R version 4.5.3

``` r

data(waterborne, package = "finalproject")
events <- tidy_water_outbreaks(waterborne)
stopifnot(!anyNA(events$id), !anyDuplicated(events$id))
analysis <- subset(events, year >= 2009 & year <= 2023)
exposures <- c("Drinking water", "Recreational water -- treated",
               "Recreational water -- untreated")
analysis$exposure <- factor(
  ifelse(analysis$water_exposure %in% exposures, analysis$water_exposure, "Other"),
  levels = c(exposures, "Other"),
  labels = c("Drinking water", "Treated recreational", "Untreated recreational",
             "Other, undetermined, or multiple")
)
analysis$documented_hospitalized <- ifelse(is.na(analysis$hospitalizations), 0L,
                                           analysis$hospitalizations)
analysis$documented_status <- ifelse(is.na(analysis$known_status),
                                      analysis$documented_hospitalized, analysis$known_status)
analysis$eligible <- with(analysis,
  !is.na(illnesses) & illnesses > 0 & documented_hospitalized >= 0 &
    documented_hospitalized <= documented_status & documented_status <= illnesses &
    !(documented_status > 0 & is.na(hospitalizations))
)
reports <- subset(analysis, eligible)
reports$unknown <- with(reports, illnesses - documented_status)

flow <- data.frame(
  Stage = c("All outbreak reports in snapshot", "Water is the primary transmission mode",
            "Waterborne with onset 2009–2023", "Usable for hospitalization summaries"),
  Reports = c(length(waterborne), nrow(events), nrow(analysis), nrow(reports))
)
knitr::kable(flow)
```

| Stage                                  | Reports |
|:---------------------------------------|--------:|
| All outbreak reports in snapshot       |   66713 |
| Water is the primary transmission mode |    3106 |
| Waterborne with onset 2009–2023        |    1458 |
| Usable for hospitalization summaries   |    1457 |

The month field is stored as a date using the first day as a placeholder
for an unknown day. Of the in-period waterborne reports, 28 have no
explicit hospitalization-status count and 35 have no explicit
hospitalization count. The counts can overlap. We exclude 1 internally
inconsistent or unusable reports from the calculations below.

## Hospitalizations and unknown status

Each percentage pools cases within an exposure group. We divide
documented hospitalizations by cases with known status for the
observed-status proportion. To describe how lack of follow-up might
change the result, we divide documented hospitalizations by all primary
cases for the lower bound. For the upper bound we count all unknown
statuses as hospitalized. These bounds reflect missing status among
cases in the reports.

``` r

report_summary <- function(groups) {
  totals <- lapply(groups, function(data) {
    data.frame(Outbreaks = nrow(data), Cases = sum(data$illnesses),
               `Median cases per outbreak` = median(data$illnesses),
               Hospitalized = sum(data$documented_hospitalized),
               Unknown = sum(data$unknown), check.names = FALSE)
  })
  totals <- do.call(rbind, totals)
  transform(totals,
            Coverage = (Cases - Unknown) / Cases,
            Observed = Hospitalized / (Cases - Unknown),
            Lower = Hospitalized / Cases,
            Upper = (Hospitalized + Unknown) / Cases)
}

percent <- function(x) sprintf("%.1f%%", 100 * x)
by_exposure <- report_summary(split(reports, reports$exposure))
overall <- report_summary(list(Overall = reports))
table_data <- rbind(overall, by_exposure)
display <- data.frame(
  table_data[c("Outbreaks", "Cases", "Median cases per outbreak", "Hospitalized", "Unknown")],
  `Status known` = percent(table_data$Coverage),
  `Hospitalized among known` = percent(table_data$Observed),
  `Hospitalized among all, bounds` = paste(percent(table_data$Lower), "to", percent(table_data$Upper)),
  check.names = FALSE
)
knitr::kable(display, row.names = TRUE, caption = "Hospitalization reporting by water exposure")
```

|  | Outbreaks | Cases | Median cases per outbreak | Hospitalized | Unknown | Status known | Hospitalized among known | Hospitalized among all, bounds |
|:---|---:|---:|---:|---:|---:|:---|:---|:---|
| Overall | 1457 | 21926 | 4 | 2980 | 6307 | 71.2% | 19.1% | 13.6% to 42.4% |
| Drinking water | 438 | 5251 | 3 | 1253 | 1257 | 76.1% | 31.4% | 23.9% to 47.8% |
| Treated recreational | 560 | 8539 | 5 | 689 | 1852 | 78.3% | 10.3% | 8.1% to 29.8% |
| Untreated recreational | 176 | 5744 | 7 | 102 | 2805 | 51.2% | 3.5% | 1.8% to 50.6% |
| Other, undetermined, or multiple | 283 | 2392 | 3 | 936 | 393 | 83.6% | 46.8% | 39.1% to 55.6% |

Hospitalization reporting by water exposure

``` r

by_exposure$Exposure <- factor(rownames(by_exposure), levels = rev(rownames(by_exposure)))
ggplot(by_exposure, aes(Observed, Exposure)) +
  geom_errorbar(aes(xmin = Lower, xmax = Upper), orientation = "y", width = .16,
                color = "#1D6572") +
  geom_point(size = 3, color = "#1D6572") +
  scale_x_continuous(labels = function(x) paste0(round(100 * x), "%")) +
  labs(x = "Hospitalization proportion", y = NULL,
       caption = "Dots use known statuses. Bars span the two assignments of unknown statuses.") +
  theme_minimal(base_size = 12)
```

![Water-exposure groups with dots for hospitalization among cases of
known status and bars spanning the extreme assumptions for cases with
unknown
status.](waterborne-outbreaks_files/figure-html/unnamed-chunk-3-1.png)

## Changes in reporting completeness

``` r

annual <- report_summary(split(reports, reports$year))
annual$Year <- as.integer(rownames(annual))
ggplot(annual, aes(Year, Coverage)) +
  geom_line(color = "#1D6572", linewidth = .65) +
  geom_point(color = "#1D6572", size = 2) +
  scale_x_continuous(breaks = seq(2009, 2023, 2)) +
  scale_y_continuous(limits = c(0, 1), labels = function(x) paste0(round(100 * x), "%")) +
  labs(x = "Earliest onset year", y = "Cases with known status") +
  theme_minimal(base_size = 12)
```

![The yearly proportion of reported cases with documented
hospitalization status across all water exposures, 2009 through
2023.](waterborne-outbreaks_files/figure-html/unnamed-chunk-4-1.png)

## Sensitivity to the largest outbreaks

The exposure estimates weight every reported case equally. To see
whether a single large report drives a comparison, we recalculate each
group after omitting its largest outbreak. If several reports have the
same number of cases, we omit the first one in the source file.

``` r

groups <- split(reports, reports$exposure)
without_largest <- report_summary(lapply(groups, function(group) {
  group[-which.max(group$illnesses), ]
}))
largest <- vapply(groups, function(group) max(group$illnesses), integer(1L))
outbreak_check <- data.frame(
  `Largest outbreak (cases)` = largest,
  `Share of cases in that outbreak` = percent(largest / by_exposure$Cases),
  `Known-status proportion, all outbreaks` = percent(by_exposure$Observed),
  `Known-status proportion, excluding largest` = percent(without_largest$Observed),
  check.names = FALSE
)
knitr::kable(outbreak_check, row.names = TRUE, caption = "Influence of the largest report in each exposure group")
```

|  | Largest outbreak (cases) | Share of cases in that outbreak | Known-status proportion, all outbreaks | Known-status proportion, excluding largest |
|:---|---:|:---|:---|:---|
| Drinking water | 693 | 13.2% | 31.4% | 37.7% |
| Treated recreational | 638 | 7.5% | 10.3% | 10.3% |
| Untreated recreational | 1341 | 23.3% | 3.5% | 3.5% |
| Other, undetermined, or multiple | 121 | 5.1% | 46.8% | 49.7% |

Influence of the largest report in each exposure group

## Interpretation

Hospitalization status was known for 71.2% of reported primary cases in
the usable reports. Among cases with known status, 19.1% were
hospitalized. Across all cases in these reports, the extreme assignments
give a range from 13.6% to 42.4%.

Untreated recreational water had the lowest known-status hospitalization
proportion of the three named exposures, at 3.5%. It also had the lowest
reporting coverage. Its bounds overlap those for drinking water and
treated recreational water, so the available data leave the ordering of
these groups uncertain.

Omitting the largest drinking-water outbreak raised the known-status
proportion from 31.4% to 37.7%. The recreational estimates changed
little. The drinking-water estimate was more sensitive to individual
large reports in this check. The uncertainty from unknown
hospitalization status remains in all groups.

### Limitations

Outbreak reporting is voluntary. Case mix, outbreak size, investigation
practices, and whether hospitalized patients are more likely to be
documented can all differ by exposure. Large outbreaks contribute more
cases to a case-level percentage. These estimates describe reported
outbreak-associated primary cases and leave unobserved outbreaks,
sporadic illnesses, and the population exposed to each water source
outside the study. [CDC NORS
limitations](https://www.cdc.gov/nors/data/index.html)
