# Multilevel mediation simulation

This study evaluates recovery of the unstandardized between-classroom mediation
path **b** using a paired-residual latent model in lavaan, compared with
regression on observed classroom averages. It extends the latent-covariate
principle discussed by [Luedtke et al. (2008)](https://www.statmodel.com/bmuthen/articles/Article_127.pdf)
to an experimental mediation model.

## Completed run

The CHTC run attempted **1,000 simulations in each of 480 conditions**.
Across the reported condition means, mean absolute bias was .182 for regression
on classroom averages and .036 for the latent model, an **80.4% reduction**.
The latent mean was closer to the generating b in all 384 conditions where
b and f differed. Low-ICC settings retained substantial limitations, including
some large biases and greater variability.

Of 480,000 attempted fits, **457,154 (95.2%)** latent b estimates were retained.
In **323 conditions**, means use fewer than 1,000 coefficients. The minimum is
696. The acceptance rule requires convergence and a successful lavaan
`post.check`. Consequently, latent summaries are conditional on accepted fits.
Classroom-average regression uses all 1,000 samples in each condition.

The full interpretation, limitations, and a draft Results paragraph are in
[the results review](results/Part_B_480_Results_Review.md).

## Files

| File | Purpose |
|---|---|
| `Part_B_480.R` | Data generation, lavaan model, 480-condition loop, and combining results |
| `run_job.sh` | CHTC worker, software check, and combine wrapper |
| `part_b.sub` | HTCondor submission settings |
| `analyze_results.R` | Recalculate reported summaries from the saved CSVs using base R |
| `results/simulation_summary_480.csv` | Completed results, 480 rows and 22 columns |
| `results/diagnostics_480.csv` | Attempts, accepted-fit counts, failures, bias, and Monte Carlo SE |
| `results/Part_B_480_Results_Review.md` | Interpretation and writing draft |
| `notebooks/part_b_validation.qmd` | Original exploratory Part B notebook, preserved unchanged |
| `.gitignore` | Excludes runtime software, raw simulation archives, and logs from Git |

The three run files are unchanged from the package used for the completed CHTC
run. The summary CSV was renamed to remove the download suffix `(1)`; its
contents are unchanged. The notebook includes historical demonstrations and
model comparisons. The executable study uses the `lavaan_model` from its
existing sampling section.
Rendering the exploratory notebook executes its historical simulation chunks.
Use `analyze_results.R` for a quick review of the completed run.

## Simulation design

| Quantity | Values |
|---|---|
| Path a | .20, .50 |
| Path b | .20, .50 |
| Direct effect cprime | 0, .50 |
| Within-classroom slope f | -.20, 0, .20, .50, .80 |
| Mediator ICC setting | .05, .10, .20, .30 |
| Sampled classrooms N | 50, 100, 200 |
| Students per classroom | 5 |
| Grade ICC setting | .20 |
| Loadings d and e | 1 |
| Population size | 100,000 classrooms per population setting |
| Simulations per condition | 1,000 attempted |

There are 160 population settings and three classroom sample sizes, yielding
480 conditions. Each population is generated once with seed `2026 + i`, where
`i` is its population ID from 1 to 160. Each simulation samples whole classrooms
without replacement within that sample, retaining all five students. Different
simulations can sample the same classroom again. The condition variable is
balanced at -1 and +1 in each population. The ICC settings describe the residual
variance split before adding condition effects; unconditional ICCs can differ.

The lavaan model fixes all indicator loadings to 1, uses equal residual
variances within each indicator set, and includes equal paired residual
covariances for each student's two scores. Condition predicts both latent
variables. Fits use `std.lv=FALSE` and `se="none"`. The b comparison uses
unstandardized coefficients. Standardized coefficients are also exported, but
their generating targets differ from the unstandardized b values.

## Review the existing results locally

From this folder, run:

```bash
Rscript analyze_results.R
```

This reads the two saved CSVs and prints the bias and fit-count summaries. It
uses base R and does not require lavaan or run any new simulations. From the
repository root, the equivalent command is:

```bash
Rscript multilevel_mediation/analyze_results.R
```

`Part_B_480.R` is the full simulation entrypoint. Sourcing it in an interactive
RStudio session starts the full study. Use the CHTC instructions below for the
full computation.

## Run the full study on CHTC

The existing setup uses Apptainer and an R-library archive containing lavaan
and its dependencies. The container image and package archive are external
runtime dependencies; they are not included in Git.

The run scripts currently reference this image:

```text
/home/ehuffaker/capstone_simulation/latentvariable_across_24cond_parallel/latentvariable_across_24cond_parallel.sif
```

The package archive used in the completed setup is:

```text
/home/ehuffaker/part_b_chtc/part_b_Rlibs.tar.gz
```

For a different account or image location, update `container_image` in
`part_b.sub` and `container_path` in `run_job.sh` together. Provide a compatible
Linux R-library archive named `part_b_Rlibs.tar.gz` in the working folder.

In this folder on the CHTC submit server:

```bash
mkdir -p logs
chmod +x run_job.sh
cp /home/ehuffaker/part_b_chtc/part_b_Rlibs.tar.gz .
condor_submit part_b.sub -append "arguments = 0 check" -queue 1
```

After that job finishes, confirm the software-check marker:

```bash
grep -H CHTC_CHECK_OK logs/*.out
```

Then submit the full study:

```bash
condor_submit part_b.sub -queue 160
```

HTCondor Process IDs 0-159 map to population IDs 1-160. Each job fits 1,000
samples at each of N=50, 100, and 200. Jobs return `result_<Process>.tar.gz`.
When every job finishes successfully:

```bash
bash run_job.sh combine
```

Newly generated summaries are written to `part_b_480/`. The committed,
reviewed snapshot is in `results/`. Review new outputs before replacing that
snapshot.

## Provenance and interpretation

The committed CSVs are from the completed CHTC run reviewed on November 30,
2026. The combine output reported lavaan 0.7-3. Per-population `.rds` files
record R/lavaan versions, seeds, settings, coefficients, and warnings. Those
raw files and their returned archives remain in the original CHTC working
folder, `/home/ehuffaker/Part_B_480_CHTC/`. The CSVs alone do not contain the
R version, exact container digest, or every replication's coefficients.

Preserve that runtime archive for a fuller audit. Exact numerical replay
depends on the original R, lavaan, dependencies, and container. This folder is
a versionable code-and-results snapshot, not a self-contained container image.

Mean absolute bias is the unweighted average of each condition's
`abs(mean_estimated_b - true_b)`. The 80.4% reduction is calculated from those
condition-level summaries. It does not imply that every estimate has 80.4%
less error. Fit acceptance and variability should be reported alongside bias.

This mediation study is an extension of Luedtke's approach. Its numerical
results are not a literal replication of the paper's contextual-effect table.
