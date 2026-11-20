# CHTC runs one population per job, at all three classroom sample sizes.
# Usage: Rscript part_b_run.R POPULATION REPETITIONS test|full
args <- commandArgs(trailingOnly = TRUE)
if (length(args) != 3) stop("Expected: POPULATION REPETITIONS test|full")
population <- as.integer(args[1])
repetitions <- as.integer(args[2])
run_name <- args[3]
if (is.na(population) || !population %in% 1:160 ||
    is.na(repetitions) || repetitions < 2 ||
    !run_name %in% c("test", "full")) stop("Invalid run arguments")

source("part_b_functions.R")
z <- settings[population, ]
set.seed(2026 + population)
cat("Population:", population, "Repetitions:", repetitions, "\n")
cat("R:", as.character(getRversion()), "lavaan:",
    as.character(packageVersion("lavaan")), "\n")
print(z, row.names = FALSE)

d1 <- make_data(
  p = 100000, n = 5, a = z$a, b = z$b, cprime = z$cprime,
  f = z$f, ICC_u = z$ICC_u
)
# Save the population, as in the earlier run, before sampling classrooms.
saveRDS(d1[c("class_id", "student_num", "cond", "class_u_score",
             "class_g_score", "st_u_score", "st_g_score")],
        sprintf("%s_population_%03d.rds", run_name, population))
wide <- make_wide(d1)
rm(d1)
simulation_summary <- data.frame()

for (size in c(50, 100, 200)) {
  cat("Starting", size, "classrooms\n")
  lm_b <- rep(NA_real_, repetitions)
  estimates <- matrix(
    NA_real_, nrow = repetitions, ncol = 6,
    dimnames = list(NULL, c("b", "a", "ab", "std_b", "std_a", "std_ab"))
  )

  for (r in seq_len(repetitions)) {
    s <- wide[sample.int(nrow(wide), size), ]
    old <- lm(g_total ~ u_total + cond, data = s)
    lm_b[r] <- coef(old)[["u_total"]]

    fit <- tryCatch(
      sem(lavaan_model, data = s, std.lv = FALSE, se = "none"),
      error = function(e) NULL
    )
    usable <- !is.null(fit) &&
      isTRUE(lavInspect(fit, "converged")) &&
      isTRUE(lavInspect(fit, "post.check"))

    if (usable) {
      pe <- parameterEstimates(
        fit, standardized = TRUE, se = FALSE,
        zstat = FALSE, pvalue = FALSE, ci = FALSE
      )
      b_est <- pe$est[pe$label == "bx" & pe$op == "~"]
      a_est <- pe$est[pe$label == "ax" & pe$op == "~"]
      b_std <- pe$std.all[pe$label == "bx" & pe$op == "~"]
      a_std <- pe$std.all[pe$label == "ax" & pe$op == "~"]
      values <- c(b_est, a_est, a_est*b_est, b_std, a_std, a_std*b_std)
      # Use the same set of valid fits for all six lavaan summaries.
      if (length(values) == 6 && all(is.finite(values))) estimates[r, ] <- values
    }

    if (r %% 100 == 0) {
      cat("Population", population, "classrooms", size, "repetition", r, "\n")
      flush.console()
    }
  }

  usable_fits <- sum(complete.cases(estimates))
  means <- if (usable_fits > 0) colMeans(estimates, na.rm = TRUE) else rep(NA_real_, 6)
  sds <- if (usable_fits > 1) apply(estimates, 2, sd, na.rm = TRUE) else rep(NA_real_, 6)

  current <- data.frame(
    sim = (population - 1)*3 + match(size, c(50, 100, 200)),
    a = z$a, b = z$b, cprime = z$cprime, f = z$f,
    ICC_u = z$ICC_u, classrooms = size, spacer = "",
    lm_b_mean = mean(lm_b, na.rm = TRUE), lm_b_sd = sd(lm_b, na.rm = TRUE),
    lavaan_b_mean = means[1], lavaan_b_sd = sds[1],
    lavaan_a_mean = means[2], lavaan_a_sd = sds[2],
    lavaan_ab_mean = means[3], lavaan_ab_sd = sds[3],
    lavaan_std_b_mean = means[4], lavaan_std_b_sd = sds[4],
    lavaan_std_a_mean = means[5], lavaan_std_a_sd = sds[5],
    lavaan_std_ab_mean = means[6], lavaan_std_ab_sd = sds[6],
    population = population, attempted_fits = repetitions,
    lm_usable_fits = sum(is.finite(lm_b)), lavaan_usable_fits = usable_fits,
    row.names = NULL
  )
  simulation_summary <- rbind(simulation_summary, current)
  saveRDS(
    cbind(lm_b = lm_b, estimates),
    sprintf("%s_estimates_%03d_%d.rds", run_name, population, size)
  )
}

write.csv(simulation_summary,
          sprintf("%s_summary_%03d.csv", run_name, population), row.names = FALSE)
capture.output(sessionInfo(),
               file = sprintf("%s_session_%03d.txt", run_name, population))
print(simulation_summary[c("sim", "classrooms", "b", "lm_b_mean",
                           "lavaan_b_mean", "lavaan_a_mean", "lavaan_ab_mean",
                           "lavaan_usable_fits")], row.names = FALSE)
cat("COMPLETED population", population, "at all three sample sizes\n")
