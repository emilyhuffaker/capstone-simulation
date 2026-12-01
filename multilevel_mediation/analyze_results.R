# Review the saved 480-condition results. Uses base R; runs no simulations.
# From this folder: Rscript analyze_results.R
# Optional argument: Rscript analyze_results.R path/to/results

review_results <- function(results_dir="results") {
  s <- read.csv(file.path(results_dir,"simulation_summary_480.csv"),check.names=FALSE)
  d <- read.csv(file.path(results_dir,"diagnostics_480.csv"),check.names=FALSE)
  stopifnot(nrow(s)==480L,ncol(s)==22L,nrow(d)==480L,
    !anyDuplicated(s[["Sim #"]]),!anyDuplicated(d$Sim_num),
    setequal(s[["Sim #"]],1:480),setequal(d$Sim_num,1:480))
  s <- s[order(s[["Sim #"]]),]
  d <- d[match(s[["Sim #"]],d$Sim_num),]
  stopifnot(identical(as.integer(s$N),as.integer(d$N)),
    isTRUE(all.equal(s[["path b"]],d$true_b)),
    isTRUE(all.equal(s[["raw path b ave"]],d$mean_b)),
    isTRUE(all.equal(s[["raw path b ave"]]-s[["path b"]],d$bias_b)),
    all(d$attempted==1000L),
    all(d$usable_b+d$errors+d$nonconverged+d$improper==d$attempted))
  x <- data.frame(Sim_num=s[["Sim #"]],N=s$N,ICC=s[["ICC med"]],
    true_b=s[["path b"]],f=s[["path f"]],attempted=d$attempted,
    retained=d$usable_b,lm_bias=s[["lm path b ave"]]-s[["path b"]],
    latent_bias=s[["raw path b ave"]]-s[["path b"]])
  x$lm_absolute_bias <- abs(x$lm_bias)
  x$latent_absolute_bias <- abs(x$latent_bias)
  x$latent_closer <- x$latent_absolute_bias<x$lm_absolute_bias
  x$lm_rmse <- sqrt((x$attempted-1)/x$attempted*s[["lm path b SD"]]^2+x$lm_bias^2)
  x$latent_rmse <- sqrt((x$retained-1)/x$retained*s[["raw path b SD"]]^2+x$latent_bias^2)
  summarize <- function(z) {
    old <- mean(z$lm_absolute_bias);new <- mean(z$latent_absolute_bias)
    data.frame(conditions=nrow(z),lm_mean_absolute_bias=old,
      latent_mean_absolute_bias=new,bias_reduction_pct=100*(1-new/old),
      retained_pct=100*sum(z$retained)/sum(z$attempted),
      min_retained=min(z$retained),full_1000_conditions=sum(z$retained==z$attempted),
      latent_closer_conditions=sum(z$latent_closer),
      mean_lm_rmse=mean(z$lm_rmse),mean_latent_rmse=mean(z$latent_rmse))
  }
  by_icc <- do.call(rbind,lapply(sort(unique(x$ICC)),function(k)
    cbind(ICC=k,summarize(x[x$ICC==k,]))))
  by_n <- do.call(rbind,lapply(sort(unique(x$N)),function(k)
    cbind(N=k,summarize(x[x$N==k,]))))
  by_icc_n <- do.call(rbind,lapply(sort(unique(x$ICC)),function(icc)
    do.call(rbind,lapply(sort(unique(x$N)),function(n)
      cbind(ICC=icc,N=n,summarize(x[x$ICC==icc & x$N==n,]))))))
  cat("Saved-results review: 480 conditions; no model fits were run.\n\n")
  cat("Overall\n");print(summarize(x),row.names=FALSE,digits=6)
  cat("\nBy mediator ICC\n");print(by_icc,row.names=FALSE,digits=6)
  cat("\nBy classroom sample size\n");print(by_n,row.names=FALSE,digits=6)
  cat("\nBy ICC and classroom sample size\n");print(by_icc_n,row.names=FALSE,digits=6)
  different <- abs(x$true_b-x$f)>1e-12
  cat("\nConditions with b != f: ",sum(different),
      "; latent mean closer in ",sum(x$latent_closer[different]),".\n",sep="")
  cat("Retained latent fits: ",sum(x$retained)," / ",sum(x$attempted),".\n",sep="")
  cat("Conditions with fewer than 1000 retained fits: ",sum(x$retained<x$attempted),".\n",sep="")
  cat("\nLatent means and RMSEs are conditional on the existing fit-acceptance rule.\n")
  cat("Reduction describes condition-level mean absolute bias, not every estimate's accuracy.\n")
  invisible(list(overall=summarize(x),by_icc=by_icc,by_N=by_n,
                 by_icc_and_N=by_icc_n,conditions=x))
}

if(sys.nframe()==0L && !interactive()) {
  args <- commandArgs(trailingOnly=TRUE)
  script <- grep("^--file=",commandArgs(),value=TRUE)
  folder <- if(length(script)) dirname(normalizePath(sub("^--file=","",script[1]))) else "."
  results_dir <- if(length(args)) args[1] else file.path(folder,"results")
  review_results(results_dir)
}
