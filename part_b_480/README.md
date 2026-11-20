# Part B: fixed within-classroom slope study

This folder contains the scripts and submit files used for the completed 480-condition CHTC study. The combined results are in [`../results/part_b_480/`](../results/part_b_480/). The earlier loading-varying workflow remains in the [`../mediation_211/`](../mediation_211/) folder.

## Design

| Setting | Values |
| --- | --- |
| `a` | .2, .5 |
| `b` | .2, .5 |
| `cprime` | 0, .5 |
| Fixed within-classroom slope `f` | -.2, 0, .2, .5, .8 |
| Conditional mediator ICC input | .05, .10, .20, .30 |
| Conditional outcome ICC input | .20 |
| Generating and fitted loadings | 1 |
| Students per classroom | 5 |
| Classrooms per generating population | 100,000 |
| Classrooms per sample | 50, 100, 200 |
| Repetitions per population/sample-size condition | 5,000 |

The 160 populations are the combinations of `a`, `b`, `cprime`, `f`, and the mediator ICC input, in the `expand.grid()` order in `part_b_functions.R`. Each population is generated once and reused for repeated sampling. A sample keeps all five students from each selected classroom together. Each of 160 CHTC jobs processes all three sample sizes, for 480 conditions and 2,400,000 sampled datasets in total.

The within-classroom slope is fixed within a population. It changes across simulation conditions; there are no classroom-specific random slopes in this run. Experimental condition is balanced across the generating population and coded -1/+1. Consequently, the support difference between the condition groups is `2*a`, while `a` is the regression slope per unit of condition.

## Data generation

The equations are:

```text
class_u_score = a*cond + class_error_u
class_g_score = cprime*cond + b*class_u_score + class_error_g
st_u_score = class_u_score + st_u_error
st_g_score = class_g_score + f*st_u_error + st_g_error
```

The student deviation `st_u_error` enters both observed scores. It is the deviation from the true classroom support score. The grade equation does not use deviations from the observed five-student mean.

The original ICC-based error formulas are retained:

```text
Var(class_error_u) = ICC_u
Var(st_u_error) = 1 - ICC_u
Var(class_error_g) = .20 - b^2*ICC_u
Var(st_g_error) = .80 - f^2*(1 - ICC_u)
```

These inputs set ICCs after accounting for condition. They do not set the overall ICCs after condition effects are added. With balanced -1/+1 condition coding, the theoretical overall support ICC is `(a^2 + ICC_u)/(1 + a^2)`, and the overall grade ICC is `((cprime + a*b)^2 + .20)/(1 + (cprime + a*b)^2)`.

## Analyses and fit rules

Each sampled dataset is fitted once per method:

* Classroom-average regression: `lm(g_total ~ u_total + cond)`.
* Latent model: five support and five grade indicators, all loadings fixed at 1; equal residual variances within each score type; a common same-student residual covariance; support regressed on condition; grades regressed on condition and latent support.

The latent model is fitted with `std.lv = FALSE` and `se = "none"`. `Std.all` estimates are extracted after fitting. Requesting standardized output does not fix latent variances to 1.

A latent fit enters the summaries only if it converges, passes `lavInspect(fit, "post.check")`, and returns finite raw and standardized estimates. The same retained repetitions contribute to all six latent summaries. Unusable repetitions remain `NA` in the stored estimate matrices. This fit rule can affect the interpretation of averages and must be considered alongside the usable-fit counts.

For each repetition, `ab` is calculated as that repetition's `a*b`; it is then averaged across repetitions. The SD columns describe the empirical variability of estimates across repetitions. They are not standard errors or Monte Carlo standard errors. Raw `b` is expressed in the generating `b` units because both loadings are 1.

The observed-average regression is generally biased for the true classroom `b` when the within- and between-classroom slopes differ. The latent model targets the true classroom relationship, but the returned small-sample results do not establish unbiasedness in every condition. Remaining bias and variability, especially at low ICCs, are under review.

## Files

| File | Purpose |
| --- | --- |
| `part_b_functions.R` | Population grid, generator, reshape function, and latent model |
| `part_b_run.R` | Runs one population at all three sample sizes |
| `run_part_b.sh` | Extracts the R library archive and starts R inside the container |
| `part_b_test.sub` | One population with 10 repetitions per sample size |
| `part_b_full.sub` | All 160 populations with 5,000 repetitions per sample size |
| `populations.txt` | Population IDs 1 through 160 |
| `combine_results.R` | Validates and combines the 160 returned CSVs locally |

## Environment

The submit files retain the paths from the completed run:

* Container: `/home/ehuffaker/capstone_simulation/latentvariable_across_24cond_parallel/latentvariable_across_24cond_parallel.sif`.
* R-library bundle: `/home/ehuffaker/part_b_chtc/part_b_Rlibs.tar.gz`, containing `r_libs/` with lavaan and its dependencies.

The container and library archive are external dependencies, not GitHub files. This workflow reused the working R 4.3.1 container and its installed lavaan archive. Each job writes a session-information file for its actual R and package versions. Local verification used R 4.5.0 and lavaan 0.6-19. Update the submit-file paths when using another account or environment.

## Run on CHTC

From the `part_b_480` directory on the access point:

```bash
mkdir -p logs
chmod +x run_part_b.sh
condor_submit part_b_test.sub
condor_q
```

After the test finishes, `test_summary_001.csv` should have three rows, one for each sample size, with `attempted_fits = 10`. Once the execution test succeeds, submit the full run once:

```bash
condor_submit part_b_full.sub
```

The completed full batch was cluster `8884134`; the small test was `8883959`. Job IDs change on a new submission. The completed results were returned in November 2026.

Every population produces a uniquely named summary CSV, population RDS, three per-repetition estimate RDS files, and session information. Keep the RDS files on CHTC or in a separate backup; they are not included in GitHub. To count returned full summaries:

```bash
find . -maxdepth 1 -type f -name 'full_summary_*.csv' | wc -l
```

The expected count is 160. Download those CSVs to a local copy of this folder, then run the combiner in R:

```r
source("combine_results.R")
```

The combiner verifies the 160 files, requested settings, sample sizes, simulation IDs, and 5,000 attempted repetitions. It writes `simulation_summary_480.csv`, `sheet2_results.csv`, and a header-free `sheet2_paste.tsv`. The first 22 columns follow the Excel template's column order. The eighth column is reserved for the blank Excel spacer and is stored as `NA` in the full CSV. The completed CSV retains the population ID and attempted/usable-fit counts after those columns.

## Existing results

* [Full summary with fit counts](../results/part_b_480/simulation_summary_480.csv): 480 condition summaries.
* [Completed Excel overview](../results/part_b_480/Simulation_Overview_480_completed.xlsx): all 480 rows in the advisor's second-sheet template. The first sheet and existing headers are preserved.

The Excel file displays estimates to three decimal places while preserving the full numeric precision. It includes the requested columns; the additional fit counts are available in the CSV.

## Checks completed

* All 480 requested condition combinations were present in the returned data, each with 5,000 attempted repetitions.
* The new generator and the original Part B condition-extension block produced identical score columns at matching settings with the same random inputs across all 160 populations.
* The original Part B latent model, with condition added, and the CHTC model have the same free/fixed structure and residual equality constraints.
* In exact population-covariance checks for all 160 settings, the latent model recovered the generating raw `a`, `b`, `cprime`, and `ab` within numerical tolerance. This verifies population-model compatibility; it does not establish unbiased finite-sample performance.
* Local test summaries were checked against their stored repetition-level estimates, including the SDs and within-repetition indirect effects.
* Missing-file and test-only combiner inputs were rejected in synthetic validation fixtures. Those fixtures are not study results and are not included here.
* Every numeric cell in the completed Excel overview was checked against the returned CSV.

## References

* [Lüdtke et al. (2008), The Multilevel Latent Covariate Model](https://www.statmodel.com/bmuthen/articles/Article_127.pdf). This study is an extension using a wide-format latent model, not an exact reproduction of the paper's implementation.
* [lavaan: extracting estimates](https://lavaan.ugent.be/tutorial/inspect.html).
* [CHTC: running R jobs](https://chtc.wisc.edu/uw-research-computing/r-jobs/).
