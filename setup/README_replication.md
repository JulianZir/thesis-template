# {{TITLE}}

Replication package for the {{TYPE}} of {{NAME}} ({{UNIVERSITY}}).

## Abstract

{{ABSTRACT}}

## Data availability

{{Where the data come from, who can get access, what is included in `data/public/`.}}

## Folder structure

```
data/public/   small data files from public sources
data/raw/      original data (not included)
data/fake/     synthetic data with the same structure (created by the code)
code/          R pipeline, scripts numbered in the order they run
output/        output of runs on synthetic data
paper/         LaTeX source; tables, figures and numbers come from runs on the real data
tools/         helper scripts for writing (not needed for the replication)
```

## Requirements

R and the packages in `renv.lock`; install them with `renv::restore()`.

## How to run

1. `source("code/make_fake_data.R")` creates invented data.
2. `source("code/00_run_all.R")` runs everything on them. The results in `output/fake/` only show that the code runs.
3. Real data: copy `.Renviron.example` to `.Renviron`, set `DATA_DIR` and `USE_FAKE_DATA=FALSE`, restart R, repeat step 2.

## Code overview

| Script | Purpose |
|---|---|
| `00_run_all.R` | Runs all scripts |
| `00_setup.R` | Switch between synthetic and real data; general functions |
| `01_prepare_data.R` | Data set of the analysis |
| `02_estimate.R` | Main regressions |
| `03_results.R` | Tables, figures and numbers of the text |
| `make_fake_data.R` | Synthetic data |
