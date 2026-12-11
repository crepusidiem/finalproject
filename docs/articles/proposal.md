# Project proposal: Missing data in public health

**To the BST260 Teaching Team, Fall 2026**

The project follows the course’s NHANES Option 3 and uses the CDC
outbreak data bundled with the course template. The two analyses examine
how incomplete reporting changes a public-health estimate. [Course
project
examples](https://vjcitn.github.io/bst260project-template/articles/stubs.html)

## NHANES Option 3

Among adults aged 40 and older in NHANES 2011–2012 with a recorded
systolic blood pressure, how sensitive is the estimated association
between family income relative to the poverty threshold and systolic
blood pressure to the way we handle missing income?

The unit of analysis is one examined participant. The exposure is
`Poverty`, the reported family income-to-poverty ratio on its released
0–5 scale. A ratio of 1 means income at the poverty threshold. The
outcome is continuous average systolic blood pressure in mm Hg. I will
adjust for age, recorded sex, reported race and ethnicity, and education
because these characteristics can be associated with both income and
blood pressure. I will use the examination weights, sampling strata, and
primary sampling units supplied with `NHANESraw`. [NHANES package
documentation](https://search.r-project.org/CRAN/refmans/NHANES/html/NHANES.html)
· [CDC demographics and sample
weights](https://wwwn.cdc.gov/Nchs/Data/Nhanes/Public/2011/DataFiles/DEMO_G.htm)

I will count missing blood pressure, covariates, and income separately.
Among eligible participants with a measured outcome and recorded
covariates, I will compare available-case regression with multiple
imputation of missing income by predictive mean matching. I will also
move only imputed income values down or up by one ratio unit, within the
released scale, to check sensitivity to departures from the imputation
assumption.

## CDC waterborne disease outbreaks

Among reported waterborne outbreaks with illness onset in 2009–2023, how
does the recorded proportion of primary cases hospitalized vary across
water-exposure categories, and how sensitive are those proportions to
unknown hospitalization status?

The unit of observation is a reported outbreak. I will use the course
template’s CDC National Outbreak Reporting System (NORS) snapshot and
restrict it to primary transmission mode `Water`. The exposure is the
reported water category. I will summarize drinking water, treated
recreational water, untreated recreational water, and a combined other,
undetermined, or multiple category. The outcome is hospitalization among
an outbreak’s reported primary cases. I will use the explicitly
documented denominator for hospitalization status where it is available,
preserve a recorded zero, and count unknown statuses separately. [CDC
NORS data
dictionary](https://data.cdc.gov/Foodborne-Waterborne-and-Related-Diseases/NORS/5xkq-dg7x/about_data)

I will report the proportion hospitalized among cases with known status
and calculate the range implied by assigning all unknown statuses first
to no hospitalization and then to hospitalization. I will describe onset
year because ascertainment and reporting can change over time. The
exposure comparisons will be descriptive. Investigations and reporting
practices differ across outbreaks, and the snapshot supplies no
denominator for everyone exposed to each water source.
