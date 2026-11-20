library(lavaan)

# 160 populations; each is sampled at 50, 100, and 200 classrooms.
# These are the settings on Markus's first sheet. Both loadings are 1.
settings <- expand.grid(
  a = c(.2, .5),
  b = c(.2, .5),
  cprime = c(0, .5),
  f = c(-.2, 0, .2, .5, .8),
  ICC_u = c(.05, .10, .20, .30)
)

make_data <- function(p, n, a, b, cprime, f, ICC_u, ICC_g = .20) {
  # Same ICC-based error formulas as the previous Part B run.
  # The ICC settings describe variation after accounting for condition.
  # Condition is coded -1/+1, as in the previous run.
  sd_class_u <- sqrt(ICC_u)
  sd_student_u <- sqrt(1 - ICC_u)
  sd_class_g <- sqrt(ICC_g - b^2 * ICC_u)
  sd_student_g <- sqrt(1 - ICC_g - f^2 * (1 - ICC_u))

  d1 <- data.frame(
    class_id = rep(seq_len(p), each = n),
    student_num = rep(seq_len(n), times = p),
    cond = rep(sample(rep(c(-1, 1), each = p / 2)), each = n),
    class_error_u = rep(rnorm(p, sd = sd_class_u), each = n),
    class_error_g = rep(rnorm(p, sd = sd_class_g), each = n),
    st_u_error = rnorm(n*p, sd = sd_student_u),
    st_g_error = rnorm(n*p, sd = sd_student_g)
  )

  d1$class_u_score <- a*d1$cond + d1$class_error_u
  d1$class_g_score <- cprime*d1$cond + b*d1$class_u_score +
    d1$class_error_g
  d1$st_u_score <- d1$class_u_score + d1$st_u_error
  d1$st_g_score <- d1$class_g_score + f*d1$st_u_error + d1$st_g_error
  d1
}

make_wide <- function(d1) {
  wide <- reshape(
    d1[c("class_id", "student_num", "st_u_score", "st_g_score")],
    idvar = "class_id", timevar = "student_num",
    direction = "wide", sep = ""
  )
  wide$cond <- d1$cond[match(wide$class_id, d1$class_id)]
  wide$u_total <- rowMeans(wide[paste0("st_u_score", 1:5)])
  wide$g_total <- rowMeans(wide[paste0("st_g_score", 1:5)])
  wide
}

# The same fitted model as the previous CHTC run, with labels added to
# extract a and the indirect effect. All factor loadings are fixed at 1.
lavaan_model <- '
  support_latent =~ 1*st_u_score1 + 1*st_u_score2 + 1*st_u_score3 +
                    1*st_u_score4 + 1*st_u_score5
  grade_latent =~ 1*st_g_score1 + 1*st_g_score2 + 1*st_g_score3 +
                  1*st_g_score4 + 1*st_g_score5

  support_latent ~ ax*cond
  grade_latent ~ cprimex*cond + bx*support_latent
  ab := ax*bx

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

# A:G and I:V match the order of the columns on Sheet2; H is a spacer.
sheet2_columns <- c(
  "sim", "a", "b", "cprime", "f", "ICC_u", "classrooms", "spacer",
  "lm_b_mean", "lm_b_sd",
  "lavaan_b_mean", "lavaan_b_sd",
  "lavaan_a_mean", "lavaan_a_sd",
  "lavaan_ab_mean", "lavaan_ab_sd",
  "lavaan_std_b_mean", "lavaan_std_b_sd",
  "lavaan_std_a_mean", "lavaan_std_a_sd",
  "lavaan_std_ab_mean", "lavaan_std_ab_sd"
)
