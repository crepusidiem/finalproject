# Project proposal: Voice jitter and Parkinson’s disease severity

**To the BST260 Teaching Team, Fall 2026**

## Research question

Among adults with Parkinson’s disease, is greater cycle-to-cycle
variation in vocal pitch during a sustained /a/ associated with higher
Unified Parkinson’s Disease Rating Scale (UPDRS) scores?

## Population and unit of analysis

Each row in the regression will represent one participant with
Parkinson’s disease. I propose using two public UCI datasets and request
approval to use them for the final project.

- **Oxford telemonitoring study.** Adults with early-stage Parkinson’s
  disease recorded sustained vowels at home. I will summarize their
  available recordings in the first 30 days after recruitment. [UCI
  dataset](https://doi.org/10.24432/C5ZS3N) · [Study
  report](https://doi.org/10.1109/TBME.2009.2036000)
- **Istanbul speech study.** Adults with Parkinson’s disease recorded
  speech at a clinic. I will use the documented sustained /a/ recording
  and corresponding clinical score from the labeled training file. The
  other participants and recording tasks serve different research
  questions. [UCI dataset](https://doi.org/10.24432/C5NC8M) · [Study
  report](https://doi.org/10.1109/JBHI.2013.2245674)

## Exposure, outcome, and adjustment

The exposure is **local jitter**, a measure of how much the period of
vocal-fold vibration varies between successive cycles. I will use the
participant’s median jitter among eligible recordings in Oxford and the
recorded local jitter for the sustained /a/ in Istanbul. I will model
jitter on a log base 2 scale so that a one-unit increase corresponds to
a doubling. I will count and exclude missing, non-finite, or nonpositive
jitter values before taking logarithms. I will also count missing scores
and covariates and use complete cases for each model.

The continuous outcome in Oxford is the median of the released total
UPDRS values paired with eligible recordings. The released scores were
linearly interpolated between clinical visits. In Istanbul the outcome
is the physician-assessed UPDRS score supplied in the public file. The
Istanbul documentation labels this variable as UPDRS without specifying
the same subscore definition as Oxford. I will report the estimates for
each cohort in its own scale.

I will adjust the Oxford model for age and recorded sex, because both
can affect voice characteristics and may also be associated with
clinical severity. The early recording window limits variation in time
since recruitment. Disease duration, laryngeal disorders, and recording
conditions could also affect the association. The public Istanbul file
lacks participant-level age and sex, so its estimate will be an
unadjusted cross-sectional comparison.

## Analysis and interpretation

Each vignette will describe its source files, participant counts,
missingness, and the distributions of jitter and UPDRS. I will use
scatterplots and linear regression to report the mean difference in
UPDRS points per doubling of jitter, with 95% confidence intervals. I
will assess sensitivity to the Oxford recording window and to individual
participants in Istanbul. The two studies can show how the same acoustic
question behaves across a home and a clinic setting. The estimates
describe between-participant associations. A study with repeated
observed clinical assessments would be needed to evaluate whether
within-person changes in jitter can track clinical progression.
