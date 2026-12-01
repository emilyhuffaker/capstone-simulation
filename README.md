# Capstone Simulation Project

**Author:** Emily Huffaker\
**University:** University of Wisconsin–Madison\
**Program:** M.S. Data Science in Human Behavior\
**Advisor:** Dr. Markus Brauer

---

## Overview

This repository contains code, CHTC submission files, and simulation results from my master's capstone project under the supervision of Dr. Markus Brauer at the University of Wisconsin–Madison.

The broader goal of this project is to investigate the statistical properties of 2-1-1 multilevel mediation models using Monte Carlo simulation in R. The project has progressed from introductory correlation and latent-variable simulations to a completed Part B repeated-sampling study across 480 conditions. The reviewed run attempted 1,000 repetitions per condition, producing 480,000 sampled datasets.

Simulations are run using R and the University of Wisconsin Center for High Throughput Computing (CHTC), which allows computationally intensive simulation conditions to be distributed across separate jobs.

The reviewed Part B scripts and results are in [`multilevel_mediation/`](multilevel_mediation/README.md). The completed [CSV summary](multilevel_mediation/results/simulation_summary_480.csv), [fit diagnostics](multilevel_mediation/results/diagnostics_480.csv), and [results review](multilevel_mediation/results/Part_B_480_Results_Review.md) document substantial bias reduction, with important limitations in low-ICC conditions. Results figures are included below and saved in [`multilevel_mediation/figures/`](multilevel_mediation/figures/).

---

## Project Objectives

The primary objectives of this project are to:

* Develop reproducible Monte Carlo simulation workflows in R.
* Examine parameter recovery across different population and sample conditions.
* Incorporate measurement error and latent-variable concepts into the simulation framework.
* Scale simulations using parallel computing through CHTC.
* Develop a data-generating model for 2-1-1 multilevel mediation.
* Evaluate estimation of the between-classroom mediation effect across simulation conditions.
* Compare classroom-average regression and wide-format SEM estimation approaches.

---

## Current Simulation Work

### 1. Correlation Simulation

The first simulation examines sampling variability in correlation estimates across combinations of population correlation and sample size.

Population correlations of 0.15, 0.25, and 0.35 are crossed with sample sizes of 20, 40, and 60, resulting in nine simulation conditions. For each condition, 10,000 samples are drawn and summarized using the mean estimated correlation, standard deviation of the estimates, and proportion of statistically significant results.

The simulation was run both as a single CHTC job and as nine separate jobs in parallel to develop and test the computational workflow.

---

### 2. Latent-Variable Simulation

The second simulation extends the workflow to constructs measured using multiple observed indicators. Two underlying variables are simulated, with the first having a known causal effect on the second, and each represented by four indicators containing measurement error.

The simulation was expanded across 24 conditions varying:

* Causal effect: 0.3 or 0.5
* Loading for the first construct: 0.6 or 0.8
* Loading for the second construct: 0.6 or 0.8
* Sample size: 100, 200, or 500

For each condition, 500 samples are drawn and the resulting regression coefficients, significance tests, correlations, and inter-item correlations are summarized.

The 24-condition simulation was run both as a single CHTC job and as 24 separate jobs in parallel. This workflow provides the computational foundation for the larger capstone simulation.

---

### 3. Initial 2-1-1 Mediation Framework

The initial framework developed the population-generation, sampling, and individual-sample analysis steps for the 2-1-1 mediation simulation. These earlier scripts remain in the repository.

Each simulated population contains:

* 100,000 classrooms
* 5 students per classroom
* 500,000 total student observations
* A classroom-level experimental condition
* A latent classroom-level mediator
* A latent classroom-level outcome
* Observed student-level mediator scores
* Observed student-level outcome scores

The population-generating process includes parameters for:

* Path `a`: classroom condition → classroom-level mediator
* Path `c'`: direct effect of classroom condition → classroom-level outcome
* Path `b`: classroom-level mediator → classroom-level outcome
* Strength of the classroom-level contribution to student mediator scores
* Strength of the classroom-level contribution to student outcome scores
* Within-classroom mediator → outcome effect

The primary target of the simulation is the recovery of the between-classroom `b` effect.

The initial population-generating process has been validated by comparing the known population parameters with estimates recovered from the generated data.

This earlier parameter grid contains 160 population conditions:

* `a`: 0.2 or 0.5
* `c'`: 0 or 0.5
* `b`: 0.2 or 0.5
* Mediator loading: 0.4 or 0.8
* Outcome loading: 0.4 or 0.8
* Within-classroom effect: -0.2, 0, 0.2, 0.5, or 0.8

A sampling workflow has also been implemented to draw samples of:

* 50 classrooms
* 100 classrooms
* 200 classrooms

Because each classroom contains five students, these correspond to samples of 250, 500, and 1,000 student observations.

The analysis workflow has now been implemented for individual sampled datasets using both classroom-average regression and a wide-format latent-variable SEM in `lavaan`. The wide-format SEM estimates paths `a`, `b`, and `c'`, along with the indirect effect, and includes equality constraints for the understood loadings, grade loadings, and paired residual covariances.

---

### 4. Completed Part B Repeated-Sampling Study

The latest study retains the fixed within-classroom slope structure and uses a revised grid with both factor loadings fixed at 1. It varies:

| Parameter | Values |
| --- | --- |
| Condition to classroom support, `a` | .2, .5 |
| Classroom support to classroom grades, `b` | .2, .5 |
| Direct condition effect, `c'` | 0, .5 |
| Within-classroom slope, `f` | -.2, 0, .2, .5, .8 |
| Mediator ICC input | .05, .10, .20, .30 |
| Sampled classrooms | 50, 100, 200 |

There are 160 generating populations of 100,000 classrooms, with five students per classroom. Each population is sampled at all three classroom sample sizes. The reviewed run attempted 1,000 repetitions for each of the 480 combinations, producing 480,000 sampled datasets. Each dataset was analyzed with classroom-average regression and a wide-format latent-variable model. The work was distributed across 160 CHTC jobs, each covering one population and all three sample sizes.

The grade equation uses students' deviations from the true classroom support score. The latent model includes paired residual covariances between each student's support and grade scores, equal residual variances within score type, and loadings fixed at 1. Models are fitted with `std.lv = FALSE`; standardized estimates are extracted from the same fits using `Std.all`.

The results include means and empirical SDs for the regression estimate of `b` and for latent-model `a`, `b`, and `ab` in raw and standardized units. Fit counts are published separately in [`diagnostics_480.csv`](multilevel_mediation/results/diagnostics_480.csv). Latent-model averages use only fits that converge, pass the post-fit admissibility check, and return finite estimates. Each condition has 1,000 attempts; the number of accepted coefficients can be smaller.

The ICC inputs describe variation after accounting for experimental condition. Adding the condition effects changes the overall, unconditional ICCs. The completed results do not establish unbiasedness in every condition: some low-ICC settings retain substantial bias and variability.

See [`multilevel_mediation/README.md`](multilevel_mediation/README.md) for the generating equations, fit rules, environment requirements, and run instructions.

#### Reviewed Results: Bias Reduction

For each condition, bias is the difference between its mean estimated unstandardized `b` and the known generating `b`. Mean absolute bias averages the absolute values of these condition-level differences, giving each condition equal weight.

| Mediator ICC | Regression: mean absolute bias | Lavaan: mean absolute bias | Reduction |
| --- | --- | --- | --- |
| 0.05 | 0.262 | 0.071 | 72.9% |
| 0.10 | 0.211 | 0.046 | 78.4% |
| 0.20 | 0.148 | 0.017 | 88.2% |
| 0.30 | 0.106 | 0.008 | 92.1% |
| **All conditions** | **0.182** | **0.036** | **80.4%** |

The reported latent mean was closer to the generating `b` in all 384 conditions where `b` and `f` differed. In the 96 conditions where `b = f`, the aggregation-bias mechanism is absent, and classroom-average regression already has little bias.

![Mean absolute bias in unstandardized b for classroom-average regression and lavaan across four mediator ICC settings.](multilevel_mediation/figures/bias_by_icc.png)

*Figure 1. Each ICC summarizes 120 conditions across classroom sample sizes of 50, 100, and 200. Latent means are conditional on fit acceptance; classroom-average regression uses all 1,000 samples per condition.*

Recovery was strongest at higher ICCs and larger classroom samples. With 200 classrooms, latent mean absolute bias was .008 at ICC = .20 and .005 at ICC = .30. Improvement was not uniform: at ICC = .05, mean absolute bias was .059, .062, and .092 for 50, 100, and 200 classrooms, respectively. Some individual low-ICC conditions retained substantial discrepancies from the generating `b`.

#### Reviewed Results: Fit Acceptance and Variability

Of the 480,000 attempted latent fits, 457,154 (95.2%) were accepted. The exclusions comprised 2,965 nonconverged fits and 19,881 converged fits that failed the post-fit admissibility check. The diagnostics recorded zero caught fitting errors.

| Sampled classrooms | Accepted latent fits / attempts | Retained |
| --- | --- | --- |
| 50 | 144,484 / 160,000 | 90.3% |
| 100 | 154,155 / 160,000 | 96.3% |
| 200 | 158,515 / 160,000 | 99.1% |

Only 157 of the 480 conditions retained all 1,000 coefficients. The remaining 323 conditions use fewer accepted estimates, with a minimum of 696. These rows should be interpreted as conditional summaries, with their fit counts reported alongside the parameter estimates.

![Heatmaps of accepted latent fits and the ratio of latent to classroom-average regression RMSE across ICC and sample-size settings.](multilevel_mediation/figures/fit_acceptance_and_error.png)

*Figure 2. Each cell summarizes 40 conditions. Panel A shows the proportion of attempted latent fits retained. Panel B divides the mean condition-level RMSE for lavaan by the corresponding mean for regression: ratios below 1 favor lavaan, and ratios above 1 favor regression. RMSE includes bias and variability. Latent summaries use accepted fits; regression uses all samples.*

Bias reduction came with greater variability, especially at low ICCs. Across all conditions, the mean condition-level RMSE was .469 for the retained latent estimates and .226 for classroom-average regression. With 200 classrooms, RMSE favored lavaan at ICC = .20 (.133 versus .171) and ICC = .30 (.092 versus .129). These comparisons inherit the methods' different fit-retention subsets.

The completed run supports substantial bias reduction, with the strongest recovery in higher-ICC settings. It does not establish unbiasedness in every condition. This mediation study extends the latent-covariate principle of Lüdtke et al. (2008); its `b` results are not a literal numerical replication of their contextual-effect table.

---

## Repository Structure

| Location | Contents |
| --- | --- |
| [`early_exercises/`](early_exercises/) | Introductory correlation and latent-variable scripts, notebooks, and CHTC configuration files |
| [`mediation_211/`](mediation_211/) | Earlier population-generation, sampling, and individual-sample mediation analysis |
| [`part_b_480/`](part_b_480/README.md) | Earlier Part B study files retained for reference |
| [`multilevel_mediation/`](multilevel_mediation/README.md) | Scripts, CHTC configuration, validation notebook, and saved-results analysis for the reviewed 480-condition run |
| [`results/early_exercises/`](results/early_exercises/) | Saved correlation and latent-variable summaries |
| [`results/mediation_211/`](results/mediation_211/) | Earlier mediation previews, validation files, and analysis results |
| [`results/part_b_480/`](results/part_b_480/) | Earlier Part B outputs, including the previous Excel overview |
| [`multilevel_mediation/results/`](multilevel_mediation/results/) | Reviewed CSV summary, fit diagnostics, and results interpretation |
| [`multilevel_mediation/figures/`](multilevel_mediation/figures/) | Results figures for this README and the capstone presentation |

Open `Capstone-Simulation.Rproj` from the repository root for local work.

---

## Current Progress

* ✅ Correlation simulation completed across nine conditions
* ✅ Single-job and parallel CHTC workflows completed
* ✅ Latent-variable simulation framework completed
* ✅ Latent-variable simulation expanded across 24 conditions
* ✅ 24-condition simulation successfully run as 24 parallel CHTC jobs
* ✅ Initial 2-1-1 mediation population-generating process completed
* ✅ Population parameters validated
* ✅ Initial 160-condition population parameter grid created
* ✅ Sampling workflow completed for 50, 100, and 200 classrooms
* ✅ Classroom-average regression analysis implemented
* ✅ Wide-format latent-variable SEM implemented in `lavaan`
* ✅ Initial N = 200 diagnostic model successfully converged
* ✅ Part B repeated-sampling workflow completed across 480 conditions
* ✅ Reviewed CHTC run completed with 1,000 attempted repetitions per condition
* ✅ Combined 480-row results and fit diagnostics reviewed
* ✅ Bias, variability, and fit-acceptance findings summarized
* ✅ Results figures prepared for the README and presentation

---

## Reproducing the Simulations

### Earlier Correlation and Latent-Variable Exercises

Run these scripts from `early_exercises/`; their original local output filenames are retained. The saved summaries are organized separately under `results/early_exercises/`.

```bash
cd early_exercises
Rscript correlation_simulation.R
Rscript latent_variable_simulation.R
Rscript latentvariable_across_24cond.R
cd ..
```

The parallel correlation submit file and combiner also run from `early_exercises/`. CHTC execution requires the external container images. The historical single-job correlation submit file references `exercise_06_chtc_simulation.R`, a filename not tracked in this repository; it needs adjustment to use the tracked script before reuse. Submit files and combiners for the historical latent-variable runs are not all tracked here.

### Earlier 2-1-1 Mediation Framework

Run these commands from the repository root. The sampling script sources the population script, so running it also generates the population.

```bash
Rscript mediation_211/mediation_211_pop.R
Rscript mediation_211/mediation_211_populations.R
Rscript mediation_211/mediation_211_sampling.R
```

The analysis notebook is [`mediation_211/mediation_211_analysis.qmd`](mediation_211/mediation_211_analysis.qmd). It reads and writes files under `results/mediation_211/` and can be rendered from the root with:

```bash
quarto render mediation_211/mediation_211_analysis.qmd
```

These earlier scripts generate large populations; reorganizing the repository does not require rerunning them. Their statistical calculations are unchanged.

### Completed Part B Study

Use the files in [`multilevel_mediation/`](multilevel_mediation/README.md), which preserve the scripts and submit settings used for the reviewed run. The CHTC configuration uses the working container and an external R-library archive; those dependencies are documented in that folder. The complete simulation is intended for CHTC; reviewing the saved results locally does not require rerunning it.

To inspect the existing combined results locally in R:

```r
results <- read.csv("multilevel_mediation/results/simulation_summary_480.csv",
                    check.names = FALSE)
diagnostics <- read.csv("multilevel_mediation/results/diagnostics_480.csv")
head(results)
```

To recalculate the reported summaries from the saved CSVs, without fitting any models:

```bash
Rscript multilevel_mediation/analyze_results.R
```

The figures can be regenerated from those same CSVs with Python, NumPy, and Matplotlib:

```bash
python3 multilevel_mediation/plot_results.py
```

---

## Software and Tools

* R
* tidyverse
* lavaan
* MASS
* HTCondor
* Apptainer
* Quarto
* Git
* GitHub
* Python, NumPy, and Matplotlib (results figures)

---

## Next Steps

The Part B population-generation, repeated-sampling, CHTC execution, and review of the reported results are complete for the 1,000-repetition run.

The next steps are to:

* Complete the capstone presentation using the reviewed results and figures.
* Develop the Methods and Results sections for the capstone manuscript.
* Present fit-acceptance rates, estimator variability, and low-ICC limitations alongside bias reduction.
* Finalize the interpretation and discussion with the advisor.
