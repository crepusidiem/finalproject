# finalproject

This BST 260 project asks whether greater vocal jitter during a
sustained /a/ is associated with higher Parkinson’s disease severity
scores. Jitter measures cycle-to-cycle variation in the period of
vocal-fold vibration. Severity is assessed using the Unified Parkinson’s
Disease Rating Scale (UPDRS).

The site’s **Project** menu contains three articles.

- **Project proposal** defines the research question, population,
  measurements, and adjustment plan.
- **Oxford telemonitoring analysis** summarizes the first month of home
  recordings and estimates the age- and sex-adjusted association with
  interpolated total UPDRS.
- **Istanbul clinic speech analysis** examines the association in a
  second cohort with a physician-assessed UPDRS score and one sustained
  /a/ per participant.

The estimated association was positive in both cohorts, and both
confidence intervals included zero. The public datasets are proposed for
instructor approval under the [BST 260 project
instructions](https://vjcitn.github.io/bst260project-template/articles/instructions.html).

## Reproduce the site

From the package root, use R 4.5 or later with Quarto on `PATH`. Install
`pkgdown`, `quarto`, `knitr`, `rmarkdown`, and `ggplot2`. Run
`R CMD INSTALL .` to make the current package available to Quarto’s R
session. Then run
`pkgdown::build_site(install = FALSE, new_process = FALSE)` in R to
write the site to `docs/`.

The analyses use bundled copies of the public inputs and can run without
downloading observations. The two study vignettes give the original
dataset and report citations, and `inst/extdata/README.md` records the
individual file sources and checksums.

This project used AI assistance for drafting, code, and reproducibility
checks.
