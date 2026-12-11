# Read a public Parkinson's disease voice dataset

Read a public Parkinson's disease voice dataset

## Usage

``` r
read_voice_data(study = c("telemonitoring", "istanbul"))
```

## Arguments

- study:

  Either `"telemonitoring"` for UCI 189 or `"istanbul"` for the labeled
  training file from UCI 301.

## Value

A data frame with one row per released recording. Both studies have
`id`, `jitter` (local jitter, in percent), and `updrs`. Oxford
additionally has `age`, `sex`, and recruitment `day`. Istanbul
additionally has `pd` (case status) and `recording` (the documented
within-person task order).
