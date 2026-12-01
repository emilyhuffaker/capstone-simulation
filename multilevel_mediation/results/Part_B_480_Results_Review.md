# Part B: review of the completed 480-condition CHTC run

The reported lavaan means show substantial bias reduction relative to regression on classroom averages. The reduction is strongest at higher mediator ICCs. These results support a bias-reduction finding, while low-ICC performance, fit exclusions, and estimator variability remain material limitations.

## Data and checks

Sources: `simulation_summary_480.csv` and `diagnostics_480.csv`, uploaded after the CHTC combine step. The summary's download suffix `(1)` was removed for this repository snapshot; the CSV contents are unchanged.

All 480 requested parameter combinations are present, in the expected order. Each condition attempted 1,000 simulations, for 480,000 total attempts. The summary has 22 columns. Its empty `blank` column is intentional; all reported estimate and SD fields are populated. IDs, generating b, reported mean b, bias, empirical Monte Carlo standard error, and fit-count reconciliations agree across the two files.

The workflow generates one population of 100,000 classrooms for each of 160 parameter settings, then repeatedly samples 50, 100, or 200 whole classrooms. There are five students per classroom, with d=e=1. Condition is included in both regressions. This run uses the notebook's existing paired-residual wide-format lavaan model and its existing acceptance rule: retain a latent estimate only when the fit converges and passes `post.check`.

## Bias of unstandardized path b

For each condition, estimated bias is its reported mean unstandardized b minus its generating b. Mean absolute bias averages the absolute values of those condition-level biases, giving each condition equal weight. The reduction below is `100 * (1 - latent mean absolute bias / regression mean absolute bias)`.

| Mediator ICC | Conditions | Classroom-average regression: mean absolute bias | Lavaan: mean absolute bias | Reduction | Mean retained-fit rate |
|---|---:|---:|---:|---:|---:|
| .05 | 120 | .262382 | .071200 | 72.9% | 85.8% |
| .10 | 120 | .211473 | .045616 | 78.4% | 96.5% |
| .20 | 120 | .147636 | .017369 | 88.2% | 99.3% |
| .30 | 120 | .106188 | .008362 | 92.1% | 99.4% |
| All conditions | 480 | .181920 | .035637 | 80.4% | 95.2% |

The reported latent mean is closer to the generating b in all 384 conditions where b and f differ. In the 96 conditions with b=f, the generating aggregation-bias mechanism is absent. In those conditions, classroom-average regression already has little estimated bias: mean absolute bias .003603, compared with .015599 for the retained latent means. Across the entire grid, the latent mean is closer in 392 of 480 conditions.

The near-zero grand signed bias, -.002606, should not be used as evidence of negligible bias in every condition. Positive and negative condition-level biases can cancel.

## Sample size and remaining discrepancies

At ICC=.20, latent mean absolute bias is .028078, .016520, and .007509 for 50, 100, and 200 classrooms, respectively. At ICC=.30, the corresponding values are .012121, .008017, and .004948.

Low ICC does not show the same uniform improvement. At ICC=.05, mean absolute bias is .059447, .062405, and .091747 across those sample sizes. At ICC=.10, it is .041762, .060632, and .034454. Thus, these results do not establish that increasing the classroom sample size always moves the mean closer to the generating b.

Examples, all with a=.20, b=.50, cprime=0, f=.20, and 200 classrooms:

| Sim # | Mediator ICC | True b | Classroom-average mean b | Lavaan mean b | Retained lavaan fits |
|---|---:|---:|---:|---:|---:|
| 339 | .05 | .500 | .265775 | .623439 | 968 |
| 379 | .10 | .500 | .312314 | .543290 | 1,000 |
| 419 | .20 | .500 | .369073 | .507897 | 1,000 |
| 459 | .30 | .500 | .399891 | .495636 | 1,000 |

Some discrepancies remain substantial. For example, condition 357 (a=.20, b=.20, cprime=.50, f=.80, ICC=.05, N=200) has a classroom-average mean b of .670350 and a retained lavaan mean b of -.006401. Although the latent mean is closer, its absolute bias is still .206401. At ICC=.10, the largest absolute condition-level bias is .124721. Neither ICC group should be described as uniformly unbiased.

## Fit acceptance

Of 480,000 attempts, 457,154 latent b estimates were retained (95.2404%). There were 2,965 nonconverged fits and 19,881 converged fits that failed the propriety check. The diagnostics record zero caught fitting errors. Warning counts equal the excluded-fit total, 22,846.

Only 157 of 480 conditions retain all 1,000 coefficients. The other 323 conditions have conditional means based on fewer coefficients; the minimum is 696. A row with fewer retained fits must not be described as the average of 1,000 accepted coefficients. Classroom-average regression means use all 1,000 samples, whereas latent means use the accepted subset.

Mean retained-fit rates by classroom sample size are 90.3% at N=50, 96.3% at N=100, and 99.1% at N=200. At ICC=.05 and N=50, the mean retained-fit rate is 73.7%.

The bias reduction is also present in rows without exclusions: among the 118 conditions with b!=f and all 1,000 fits retained, mean absolute bias falls from .158152 to .012510, a 92.1% reduction. This subgroup is dominated by more favorable conditions and is not a substitute for reporting the full grid.

## Variability and total error

Lower bias does not imply lower total estimation error. For a method retaining k estimates, empirical RMSE can be reconstructed from the supplied sample SD and bias as `sqrt(((k-1)/k)*SD^2 + bias^2)`.

The unweighted average of condition-level RMSEs is .225549 for classroom-average regression and .468934 for the retained latent estimates. The latent RMSE is lower in 117 of 480 conditions. These comparisons inherit the different fit-retention subsets.

At N=200, mean condition-level RMSE favors lavaan for ICC=.20 (.132536 versus .171232) and ICC=.30 (.092444 versus .128619). Low-ICC settings have substantially greater latent variability. This bias-versus-variability tradeoff is also discussed in Luedtke et al. (2008), pp. 213-214. Their study targets a contextual effect; this project targets mediation path b, so the reported numerical percentages are not a literal replication of their table.

## Suggested results paragraph

Across the 480 simulation conditions, the latent-variable approach reduced mean absolute bias in the estimated unstandardized b path from .182 for regression on observed classroom averages to .036, an 80.4% reduction. Among the 384 conditions in which within- and between-classroom slopes differed, the reported latent mean was closer to the generating b in every condition. Bias reduction was strongest at higher mediator ICCs. At ICC=.20 and .30 with 200 classrooms, mean absolute bias was .008 and .005, respectively. Performance remained less reliable at low ICCs, with greater estimator variability, some substantial residual biases, and more excluded fits. Overall, 95.2% of lavaan estimates were retained; summaries for conditions with excluded fits are conditional on convergence and the specified propriety checks.

## Interpretation

These findings provide results for a methodological write-up. They support substantial bias reduction, with especially strong performance at higher ICCs and larger classroom samples. They do not support a blanket statement that b is recovered without bias in every condition. The results and fit counts should be presented together. No extra variance constraints, coefficient-magnitude filters, or bias-correction estimators were added in this review.

Reference: Luedtke, O., et al. (2008). The multilevel latent covariate model: A new, more reliable approach to group-level effects in contextual studies. Psychological Methods, 13, 203-229. https://www.statmodel.com/bmuthen/articles/Article_127.pdf
