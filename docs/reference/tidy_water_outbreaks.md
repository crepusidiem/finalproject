# Tidy the waterborne records in the course's CDC outbreak snapshot

Tidy the waterborne records in the course's CDC outbreak snapshot

## Usage

``` r
tidy_water_outbreaks(records)
```

## Arguments

- records:

  The list returned by `data(waterborne, package = "finalproject")`.

## Value

A data frame with one row per outbreak whose primary transmission mode
is `Water`. `onset_month` records the month of earliest illness onset
using the first day as a placeholder. The case counts preserve missing
quantities and recorded zeroes. `known_status` is the released number of
primary cases with known hospitalization status.
