# Loop the existing Part B workflow through the requested 480 combinations.
# Generator, wide-format model, sampling method and usable-fit rule are retained.
# RStudio: open this file and click Source to start the full study.
# Defaults: 1000 simulations, population P=100000, n=5, d=e=1.
# Output: part_b_480/simulation_summary_480.csv (480 rows x 22 columns)
#         part_b_480/diagnostics_480.csv (fit counts)
#         population checkpoints with every fitted coefficient and warning.
# Install lavaan once with install.packages("lavaan") if needed.
library(lavaan)

make_data <- function(p, n, b, f, ICC_u, ICC_g) {
  d <- 1                  # loading for support
  e <- 1                  # loading for grades

  # Give each score total variance 1. ICC is the share between classrooms.
  # rnorm needs SDs, so take the square roots of the variances.
  sd_class_u <- sqrt(ICC_u)
  sd_student_u <- sqrt(1 - ICC_u)
  # b and f already contribute variance to grades. Fill in the remainder.
  sd_class_g <- sqrt(ICC_g - b^2 * ICC_u)
  sd_student_g <- sqrt(1 - ICC_g - f^2 * (1 - ICC_u))

  d1 <- data.frame(class_id = rep(seq_len(p), each = n),
                   student_num = rep(seq_len(n), times = p),
                   class_error_g = rep(rnorm(p, sd = sd_class_g), each = n),
                   class_u_score = rep(rnorm(p, sd = sd_class_u), each = n),
                   st_u_error = rnorm(n*p, sd = sd_student_u),
                   st_g_error = rnorm(n*p, sd = sd_student_g))

  d1 <- within(d1, class_g_score <- b*class_u_score + class_error_g)
  d1 <- within(d1, st_u_score <- d*class_u_score + st_u_error)
  # st_u_error is the student's deviation from the true classroom score.
  # It enters both scores. st_g_error is separate, unexplained grade variation.
  d1 <- within(d1, st_g_score <- e*class_g_score + f*st_u_error + st_g_error)

  # The observed classroom mean and centered score are used in analysis.
  d1$u_cl_means <- ave(d1$st_u_score, d1$class_id)
  d1$st_u_score_c <- d1$st_u_score - d1$u_cl_means
  return(d1)
}

make_wide <- function(d1, n) {
  # One row per classroom, with one support score and grade per student.
  d1_wide <- reshape(d1[c("class_id", "student_num", "st_u_score", "st_g_score")],
                     idvar = "class_id", timevar = "student_num",
                     direction = "wide", sep = "")
  d1_wide$u_total <- rowMeans(d1_wide[paste0("st_u_score", seq_len(n))])
  d1_wide$g_total <- rowMeans(d1_wide[paste0("st_g_score", seq_len(n))])
  return(d1_wide)
}

# In the population, Cov(support1, grade2) = b * Cov(support1, support2).
lavaan_model <- '
  support_latent =~ 1*st_u_score1 + 1*st_u_score2 + 1*st_u_score3 +
                  1*st_u_score4 + 1*st_u_score5
  grade_latent =~ 1*st_g_score1 + 1*st_g_score2 + 1*st_g_score3 +
                1*st_g_score4 + 1*st_g_score5
  grade_latent ~ bx*support_latent

  st_u_score1 ~~ vu*st_u_score1
  st_u_score2 ~~ vu*st_u_score2
  st_u_score3 ~~ vu*st_u_score3
  st_u_score4 ~~ vu*st_u_score4
  st_u_score5 ~~ vu*st_u_score5
  st_g_score1 ~~ vg*st_g_score1
  st_g_score2 ~~ vg*st_g_score2
  st_g_score3 ~~ vg*st_g_score3
  st_g_score4 ~~ vg*st_g_score4
  st_g_score5 ~~ vg*st_g_score5
  st_u_score1 ~~ paired*st_g_score1
  st_u_score2 ~~ paired*st_g_score2
  st_u_score3 ~~ paired*st_g_score3
  st_u_score4 ~~ paired*st_g_score4
  st_u_score5 ~~ paired*st_g_score5
'

# The 480 requested combinations: 160 population settings x 3 sample sizes.
# d=e=1, five students per classroom, grade ICC=.20.
population_settings <- expand.grid(
  a=c(.2,.5), b=c(.2,.5), cprime=c(0,.5),
  f=c(-.2,0,.2,.5,.8), ICC_u=c(.05,.10,.20,.30),
  ICC_g=.20, d=1, e=1
)
model <- paste(lavaan_model, "support_latent ~ cond",
               "grade_latent ~ cond", sep="\n")

average <- function(x) if(any(is.finite(x))) mean(x[is.finite(x)]) else NA_real_
spread <- function(x) if(sum(is.finite(x))>1) sd(x[is.finite(x)]) else NA_real_

fit_one_sample <- function(s) {
  warnings <- character(); error <- ""
  converged <- proper <- FALSE
  candidate_b <- NA_real_
  values <- c(lm_b=unname(coef(lm(g_total~u_total+cond,data=s))["u_total"]),
    raw_b=NA_real_,raw_a=NA_real_,raw_ab=NA_real_,
    std_b=NA_real_,std_a=NA_real_,std_ab=NA_real_)
  tryCatch(withCallingHandlers({
    # Same lavaan call and usable-fit rule as your existing sampling loop.
    new <- lavaan::sem(model,data=s,std.lv=FALSE,se="none")
    converged <- isTRUE(lavaan::lavInspect(new,"converged"))
    candidate_b <- unname(coef(new)[["bx"]])
    proper <- if(converged) isTRUE(lavaan::lavInspect(new,"post.check")) else FALSE
    if(converged && proper) {
      values["raw_b"] <- candidate_b
      pe <- lavaan::parameterEstimates(new,standardized=TRUE)
      path_a <- pe$lhs=="support_latent" & pe$op=="~" & pe$rhs=="cond"
      path_b <- pe$lhs=="grade_latent" & pe$op=="~" & pe$rhs=="support_latent"
      values["raw_a"] <- pe$est[path_a]
      values["raw_ab"] <- values["raw_a"]*values["raw_b"]
      values["std_b"] <- pe$std.all[path_b]
      values["std_a"] <- pe$std.all[path_a]
      values["std_ab"] <- values["std_a"]*values["std_b"]
    }
  },warning=function(w) {
    warnings <<- c(warnings,conditionMessage(w));invokeRestart("muffleWarning")
  }),error=function(e) {error <<- conditionMessage(e)})
  # d/e=1 in this grid, so the notebook's d/e conversion is exactly 1.
  list(values=values,converged=converged,proper=proper,candidate_b=candidate_b,
       warning=paste(unique(warnings),collapse=" | "),error=error)
}

run_population <- function(i,simulations=1000L,P=100000L,out_dir="part_b_480") {
  i <- as.integer(i)
  simulations <- as.integer(simulations);P <- as.integer(P);n <- 5L
  stopifnot(i %in% 1:160,simulations>=2,P>=200,P%%2==0)
  dir.create(out_dir,recursive=TRUE,showWarnings=FALSE)
  z <- population_settings[i,]
  settings <- list(parameters=z,simulations=simulations,P=P,n=n,seed=2026L+i,model=model)
  checkpoint <- file.path(out_dir,sprintf("population_%03d_R%d_P%d.rds",i,simulations,P))
  if(file.exists(checkpoint)) {
    previous <- readRDS(checkpoint)
    if(!identical(settings,previous$settings))
      stop("Existing results have different settings. Choose a new output folder.")
    message("Population ",i," already finished; keeping its saved results.")
    return(invisible(previous))
  }

  message("Population ",i,"/160: generating ",format(P,big.mark=","),
          " classrooms. This step runs before the first model fit.")
  # Your population-generation and sampling workflow, preserved.
  set.seed(2026+i)
  pop <- make_data(p=P,n=n,b=z$b,f=z$f,ICC_u=z$ICC_u,ICC_g=z$ICC_g)
  pop$cond <- rep(sample(rep(c(-1,1),each=P/2)),each=n)
  pop <- within(pop, {
    class_u_score <- z$a*cond+class_u_score
    class_g_score <- z$cprime*cond+z$b*class_u_score+class_error_g
    st_u_score <- z$d*class_u_score+st_u_error
    st_g_score <- z$e*class_g_score+z$f*st_u_error+st_g_error
  })
  pop <- pop[c("class_id","student_num","cond","class_u_score",
               "class_g_score","st_u_score","st_g_score")]
  wide <- make_wide(pop,n)
  wide$cond <- pop$cond[match(wide$class_id,pop$class_id)]
  message("Population ",i,": generation finished; starting model fits.")

  sheets <- diagnostics <- draws <- vector("list",3)
  sizes <- c(50,100,200)
  for(j in seq_along(sizes)) {
    size <- sizes[j]
    message("Population ",i,"/160: ",size," classrooms, ",simulations," simulations")
    fits <- vector("list",simulations)
    for(r in seq_len(simulations)) {
      s <- wide[sample.int(nrow(wide),size),,drop=FALSE]
      fits[[r]] <- fit_one_sample(s)
      if(r%%100==0) message("  ",r,"/",simulations)
    }
    estimates <- do.call(rbind,lapply(fits,function(x) x$values))
    sim_id <- i+(j-1L)*160L
    sheet <- data.frame("Sim #"=sim_id,"path a"=z$a,"path b"=z$b,
      "path c'"=z$cprime,"path f"=z$f,"ICC med"=z$ICC_u,N=size,
      blank=NA_real_,check.names=FALSE)
    labels <- c(lm_b="lm path b",raw_b="raw path b",raw_a="raw path a",
      raw_ab="raw path ab",std_b="std path b",std_a="std path a",std_ab="std path ab")
    for(k in names(labels)) {
      sheet[[paste(labels[k],"ave")]] <- average(estimates[,k])
      sheet[[paste(labels[k],"SD")]] <- spread(estimates[,k])
    }
    accepted <- sum(is.finite(estimates[,"raw_b"]))
    converged <- vapply(fits,function(x) x$converged,logical(1))
    proper <- vapply(fits,function(x) x$proper,logical(1))
    errors <- vapply(fits,function(x) x$error,character(1))
    warning_text <- vapply(fits,function(x) x$warning,character(1))
    diagnostics[[j]] <- data.frame(Sim_num=sim_id,population=i,N=size,
      attempted=simulations,usable_b=accepted,
      usable_a=sum(is.finite(estimates[,"raw_a"])),
      usable_std_b=sum(is.finite(estimates[,"std_b"])),
      errors=sum(nzchar(errors)),nonconverged=sum(!converged & !nzchar(errors)),
      improper=sum(converged & !proper),warnings=sum(nzchar(warning_text)),
      true_b=z$b,mean_b=average(estimates[,"raw_b"]),
      bias_b=average(estimates[,"raw_b"])-z$b,
      mcse_b=spread(estimates[,"raw_b"])/sqrt(accepted))
    draws[[j]] <- list(N=size,estimates=estimates,converged=converged,proper=proper,
      candidate_b=vapply(fits,function(x) x$candidate_b,numeric(1)),
      warning=warning_text,error=errors)
    sheets[[j]] <- sheet
  }
  answer <- list(settings=settings,summary=do.call(rbind,sheets),
    diagnostics=do.call(rbind,diagnostics),draws=draws,
    R_version=R.version.string,lavaan_version=as.character(utils::packageVersion("lavaan")))
  saveRDS(answer,checkpoint)
  invisible(answer)
}

combine_480 <- function(out_dir="part_b_480",simulations=1000L,P=100000L) {
  files <- file.path(out_dir,sprintf("population_%03d_R%d_P%d.rds",1:160,simulations,P))
  if(any(!file.exists(files))) stop("Not all 160 populations have finished yet.")
  x <- lapply(files,readRDS)
  for(i in seq_along(x)) {
    expected <- list(parameters=population_settings[i,],simulations=as.integer(simulations),
      P=as.integer(P),n=5L,seed=2026L+i,model=model)
    if(!identical(x[[i]]$settings,expected)) stop("Saved results have different settings.")
  }
  tab <- do.call(rbind,lapply(x,function(z) z$summary))
  diag <- do.call(rbind,lapply(x,function(z) z$diagnostics))
  tab <- tab[order(tab[["Sim #"]]),];diag <- diag[order(diag$Sim_num),]
  stopifnot(nrow(tab)==480,ncol(tab)==22,identical(as.integer(tab[["Sim #"]]),1:480))
  write.csv(tab,file.path(out_dir,"simulation_summary_480.csv"),row.names=FALSE)
  write.csv(diag,file.path(out_dir,"diagnostics_480.csv"),row.names=FALSE)
  message("Saved 480 rows x 22 columns to ",file.path(out_dir,"simulation_summary_480.csv"))
  if(any(diag$usable_b<simulations))
    message("Some latent means use fewer than ",simulations,
            " coefficients, under your notebook's existing usable-fit rule; see diagnostics_480.csv.")
  invisible(tab)
}

run_480 <- function(simulations=1000L,P=100000L,out_dir="part_b_480") {
  message("Starting 480 combinations, ",simulations," simulations per combination.")
  message("Results folder: ",normalizePath(out_dir,mustWork=FALSE))
  for(i in seq_len(160)) run_population(i,simulations,P,out_dir)
  combine_480(out_dir,simulations,P)
}

# RStudio: click Source. The study starts automatically and prints progress.
# Terminal: Rscript Part_B_480.R all
# One population (all three N values): Rscript Part_B_480.R 1
# Combine finished populations: Rscript Part_B_480.R combine
if(interactive()) {
  run_480()
} else if(sys.nframe()==0L) {
  args <- commandArgs(trailingOnly=TRUE)
  action <- if(length(args)) args[1] else "all"
  if(action=="all") run_480() else if(action=="combine") combine_480() else {
    id <- as.integer(action);stopifnot(id %in% 1:160)
    run_population(id)
  }
}
