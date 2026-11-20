# Capstone Simulation Project

**Author:** Emily Huffaker\
**University:** University of Wisconsin–Madison\
**Program:** M.S. Data Science in Human Behavior\
**Advisor:** Dr. Markus Brauer

---

## Overview

This repository contains code, CHTC submission files, and simulation results from my master's capstone project under the supervision of Dr. Markus Brauer at the University of Wisconsin–Madison.

The broader goal of this project is to investigate the statistical properties of 2-1-1 multilevel mediation models using Monte Carlo simulation in R. The project has progressed from introductory correlation and latent-variable simulations to a completed Part B repeated-sampling study across 480 conditions, with 5,000 repetitions per condition.

Simulations are run using R and the University of Wisconsin Center for High Throughput Computing (CHTC), which allows computationally intensive simulation conditions to be distributed across separate jobs.

The latest Part B scripts are in [`part_b_480/`](part_b_480/README.md). The completed [CSV summary](results/part_b_480/simulation_summary_480.csv) and [Excel overview](results/part_b_480/Simulation_Overview_480_completed.xlsx) are in `results/part_b_480/`. Interpretation is under review, including bias and variability in the low-ICC conditions.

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

There are 160 generating populations of 100,000 classrooms, with five students per classroom. Each population is sampled at all three classroom sample sizes. The completed run used 5,000 repetitions for each of the 480 combinations, producing 2,400,000 sampled datasets. Each dataset was analyzed with classroom-average regression and a wide-format latent-variable model.

The grade equation uses students' deviations from the true classroom support score. The latent model includes paired residual covariances between each student's support and grade scores, equal residual variances within score type, and loadings fixed at 1. Models are fitted with `std.lv = FALSE`; standardized estimates are extracted from the same fits using `Std.all`.

The results include means and empirical SDs for the regression estimate of `b` and for latent-model `a`, `b`, and `ab` in raw and standardized units. Fit counts are retained in the CSV. Latent-model averages use only fits that converge, pass the post-fit admissibility check, and return finite estimates.

The ICC inputs describe variation after accounting for experimental condition. Adding the condition effects changes the overall, unconditional ICCs. The completed results do not establish unbiasedness in every condition: some low-ICC settings retain substantial bias and variability.

See [`part_b_480/README.md`](part_b_480/README.md) for the generating equations, fit rules, environment requirements, and run instructions.

---

## Repository Structure

| Location | Contents |
| --- | --- |
| [`early_exercises/`](early_exercises/) | Introductory correlation and latent-variable scripts, notebooks, and CHTC configuration files |
| [`mediation_211/`](mediation_211/) | Earlier population-generation, sampling, and individual-sample mediation analysis |
| [`part_b_480/`](part_b_480/README.md) | Scripts and submit files used for the completed 480-condition study |
| [`results/early_exercises/`](results/early_exercises/) | Saved correlation and latent-variable summaries |
| [`results/mediation_211/`](results/mediation_211/) | Earlier mediation previews, validation files, and analysis results |
| [`results/part_b_480/`](results/part_b_480/) | Completed Part B CSV summary and Excel overview |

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
* ✅ Full CHTC run completed with 5,000 repetitions per condition
* ✅ Combined results and completed Excel overview added
* ⏳ Interpretation of bias, variability, and usable-fit rates under review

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

Use the files in [`part_b_480/`](part_b_480/README.md), which preserve the scripts and submit settings used for the completed run. The CHTC configuration uses the working container and an external R-library archive; those dependencies are documented in that folder.

To inspect the existing combined results locally in R:

```r
results <- read.csv("results/part_b_480/simulation_summary_480.csv")
head(results)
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

---

## Next Steps

The Part B population-generation, repeated-sampling, and CHTC execution stages are complete.

The next steps are to:

* Review the generating model and the conditional ICC definition with the advisor.
* Compare parameter recovery and variability across the 480 conditions.
* Report usable-fit rates alongside the latent-model estimates.
* Investigate the remaining bias and instability in low-ICC conditions.
* Summarize and interpret results for the capstone manuscript.
