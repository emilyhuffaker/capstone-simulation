# Run in RStudio after downloading the 160 new full_summary files.
# This combines results; it does not rerun the simulation or require lavaan.
files <- sprintf("full_summary_%03d.csv", 1:160)
if (!all(file.exists(files))) {
  stop("Missing ", sum(!file.exists(files)), " full_summary files.")
}

settings <- expand.grid(
  a = c(.2, .5), b = c(.2, .5), cprime = c(0, .5),
  f = c(-.2, 0, .2, .5, .8), ICC_u = c(.05, .10, .20, .30)
)
sheet2_columns <- c(
  "sim", "a", "b", "cprime", "f", "ICC_u", "classrooms", "spacer",
  "lm_b_mean", "lm_b_sd", "lavaan_b_mean", "lavaan_b_sd",
  "lavaan_a_mean", "lavaan_a_sd", "lavaan_ab_mean", "lavaan_ab_sd",
  "lavaan_std_b_mean", "lavaan_std_b_sd", "lavaan_std_a_mean",
  "lavaan_std_a_sd", "lavaan_std_ab_mean", "lavaan_std_ab_sd"
)
required <- c(sheet2_columns, "population", "attempted_fits",
              "lm_usable_fits", "lavaan_usable_fits")

parts <- lapply(1:160, function(i) {
  x <- read.csv(files[i])
  if (!all(required %in% names(x))) stop("Wrong result format: ", files[i])
  if (nrow(x) != 3 || anyNA(x[c("population", "attempted_fits", "classrooms")]) ||
      any(x$population != i) || any(x$attempted_fits != 5000) ||
      !setequal(x$classrooms, c(50, 100, 200)) ||
      anyDuplicated(x$classrooms)) {
    stop("Incomplete or test results: ", files[i])
  }
  for (variable in names(settings)) {
    if (anyNA(x[[variable]]) || any(abs(x[[variable]] - settings[i, variable]) > 1e-10)) {
      stop("Wrong condition settings in ", files[i])
    }
  }
  expected_sim <- (i - 1)*3 + match(x$classrooms, c(50, 100, 200))
  if (anyNA(x$sim) || any(x$sim != expected_sim) ||
      anyNA(x[c("lm_usable_fits", "lavaan_usable_fits")]) ||
      any(x$lm_usable_fits < 0 | x$lm_usable_fits > 5000) ||
      any(x$lavaan_usable_fits < 0 | x$lavaan_usable_fits > 5000)) {
    stop("Invalid row IDs or fit counts in ", files[i])
  }
  x
})

simulation_summary <- do.call(rbind, parts)
simulation_summary <- simulation_summary[order(simulation_summary$sim), ]
rownames(simulation_summary) <- NULL
stopifnot(nrow(simulation_summary) == 480, all(simulation_summary$sim == 1:480))
sheet2 <- simulation_summary[sheet2_columns]
write.csv(sheet2, "sheet2_results.csv", row.names = FALSE, na = "")
write.table(sheet2, "sheet2_paste.tsv", sep = "\t", row.names = FALSE,
            col.names = FALSE, quote = FALSE, na = "")
write.csv(simulation_summary, "simulation_summary_480.csv", row.names = FALSE)
cat("Saved sheet2_results.csv: all 480 rows, in Sheet2 column order.\n")
cat("Fit counts are in simulation_summary_480.csv.\n")
print(head(sheet2[c("sim", "classrooms", "b", "lm_b_mean", "lavaan_b_mean")]))
