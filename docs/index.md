# finalproject

How can incomplete health records change an estimate? This BST 260
project uses two classroom datasets to examine what happens when
respondents do not report income and when outbreak reports lack
hospitalization follow-up.

Start with the proposal for the two research questions, or go straight
to the results.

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

In NHANES, handling missing income changed the point estimate little,
while the multiple-imputation interval included zero. In the outbreak
reports, 28.8% of primary cases lacked documented hospitalization
status. Allowing those outcomes to vary made several exposure
comparisons uncertain.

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

AI assistance was used to develop the analysis code, draft and revise
the text, and verify reproducibility.
