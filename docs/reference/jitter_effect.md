# Summarize the UPDRS difference per doubling of jitter

Summarize the UPDRS difference per doubling of jitter

## Usage

``` r
jitter_effect(model)
```

## Arguments

- model:

  An `lm` model that uses `log2_jitter` as an untransformed main effect,
  with one observation per participant.

## Value

A one-row data frame with the sample size, slope, and 95 percent
model-based confidence interval. The slope is on the original UPDRS
scale.
