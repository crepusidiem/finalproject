# finalproject

How much can missing information change a public health conclusion? In
2011–2012 NHANES, I examine whether missing family income changes the
estimated association between the income-to-poverty ratio and systolic
blood pressure among examined adults aged 40 and older. Complete-case
analysis and multiple imputation give similar estimates, while the
imputed confidence interval includes zero.

In CDC reports of waterborne outbreaks, I compare hospitalization
reporting across water exposures and ask what can be concluded when some
outcomes are unknown. Hospitalization status was missing for 28.8% of
reported cases in the analysis. The bounds under extreme assumptions
about those unknown outcomes overlap for the three named water
exposures, leaving their ordering uncertain.

## Explore the project

- The proposal defines the populations, outcomes, and analysis choices.
  [Project
  proposal](https://crepusidiem.github.io/finalproject/articles/proposal.html)
- The survey analysis compares complete-case analysis, multiple
  imputation, and sensitivity analyses for missing family income.
  [NHANES Option
  3](https://crepusidiem.github.io/finalproject/articles/nhanes-missingness.html)
- The outbreak analysis compares hospitalization reporting across water
  exposures and shows how unknown outcomes could change the proportions.
  [CDC waterborne
  outbreaks](https://crepusidiem.github.io/finalproject/articles/waterborne-outbreaks.html)

![Four adjusted estimates of the association between the
income-to-poverty ratio and systolic blood pressure. The point estimates
are close, and all three imputation intervals cross
zero.](reference/figures/nhanes-missing-income.png)

Four adjusted estimates of the association between the income-to-poverty
ratio and systolic blood pressure. The point estimates are close, and
all three imputation intervals cross zero.

![Hospitalization proportions by reported water exposure. Dots show
cases with known status, and bars show the bounds under extreme
assignments of unknown
status.](reference/figures/waterborne-hospitalization-bounds.png)

Hospitalization proportions by reported water exposure. Dots show cases
with known status, and bars show the bounds under extreme assignments of
unknown status.

**Data sources.** [NHANES 2011–2012 data and
documentation](https://wwwn.cdc.gov/nchs/nhanes/continuousnhanes/default.aspx?BeginYear=2011)
and [CDC National Outbreak Reporting System data
dictionary](https://data.cdc.gov/Foodborne-Waterborne-and-Related-Diseases/NORS/5xkq-dg7x/about_data).

## Reproduce the site

Use R 4.5 or later with Quarto on `PATH`. Install `ggplot2`, `knitr`,
`mice`, `NHANES`, `pkgdown`, `quarto`, `rmarkdown`, and `survey`. Run
`R CMD INSTALL .` in a terminal from the package root, then run
`pkgdown::build_site(install = FALSE, new_process = FALSE)` in R. The
site is written to `docs/`.

The NHANES analysis uses the 2011–2012 cycle of
[`NHANES::NHANESraw`](https://rdrr.io/pkg/NHANES/man/NHANES.html). The
waterborne analysis uses the `waterborne` snapshot bundled with the BST
260 template. Both analyses run without downloading observations after
the packages are installed. [Course
instructions](https://vjcitn.github.io/bst260project-template/articles/instructions.html)

AI assistance was used to verify reproducibility.
