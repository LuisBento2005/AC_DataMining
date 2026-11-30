# Task (b) in R: white-box logistic regression for mid-season coach changes.
#
# Second analytics tool: repeats the statsmodels Logit of notebook 04b
# (section 12, "White-box 1") and checks that R gives the same odds ratios.
# The preparation is redone here in R (not copied from Python):
# same training seasons (1982-2008), same 15 features, same steps as
# prepare() in 04b: domain-prior / median imputation, winsorizing at the
# 1st and 99th percentiles, log(1 + x), standardizing.
#
# It also fits Firth's penalized logistic regression (package logistf):
# no expansion team and no second-season team changed coach mid-season in
# 1982-2008 (0 of 9 each), so the ordinary logit has perfect separation and
# those two coefficients go to minus infinity (statsmodels: no convergence,
# CI 0 to inf). Firth's penalty gives finite estimates.
#
# Run from the repository root:  Rscript r/task_b_logit.R
# Packages: install.packages(c("jsonlite", "logistf"))

library(jsonlite)
library(logistf)

teams <- read.csv("data/processed/dataset_pruned_690.csv")
meta <- fromJSON("data/processed/feature_metadata.json")

TARGET <- "target_coach_changes_during"
# The 15 features chosen by mutual information for the 2009 fold (04b, cell 57)
FEATURES <- c(
  "hot_seat_interaction", "tenure_before", "awards_before", "pts_pct_rel_trend",
  "pyth_rel_prev", "shot_share_prev", "returning_pts_share_prev",
  "n_20g_scorers_prev", "win_before_pct", "franch_changes_during_5y",
  "luck_prev", "home_road_gap_prev", "div_rivals_pts_pct_rel_prev",
  "is_second_season", "is_expansion_team"
)
ZERO_PRIOR <- c("luck_prev", "pts_pct_rel_trend", "home_road_gap_prev", "late_surge_prev")

train <- teams[teams$year < 2009, ]
X <- train[, FEATURES]
y <- train[[TARGET]]
cat(sprintf("Training rows: %d (1982-2008), coach changes: %d (%.1f%%)\n",
            nrow(X), sum(y), 100 * mean(y)))

# --- Preparation (same steps as prepare() in 04b) ---------------------------
for (c in FEATURES) {
  v <- X[[c]]
  # 1. imputation: neutral 0 for relative / zero-baseline features, else median
  fill <- if (grepl("_rel", c) || c %in% ZERO_PRIOR) 0 else median(v, na.rm = TRUE)
  v[is.na(v)] <- fill
  # 2. winsorizing at the 1st and 99th percentiles (type 7 = pandas default)
  q <- quantile(v, c(0.01, 0.99), type = 7)
  v <- pmin(pmax(v, q[1]), q[2])
  # 3. log(1 + x) on the right-skewed features
  if (c %in% meta$log_columns) v <- log1p(pmax(v, 0))
  # 4. standardizing (sd with n - 1, like pandas)
  s <- sd(v)
  X[[c]] <- (v - mean(v)) / ifelse(s == 0, 1, s)
}
d <- cbind(X, y = y)

# --- Separation check --------------------------------------------------------
cat("\nCoach changes among expansion and second-season teams:\n")
print(table(expansion = train$is_expansion_team, change = y))
print(table(second_season = train$is_second_season, change = y))

# --- 1. Ordinary logit (same model as statsmodels) --------------------------
# No warning here: separation only shows as huge standard errors / CIs
fit_glm <- glm(y ~ ., data = d, family = binomial)
ci_glm <- suppressMessages(confint.default(fit_glm))   # Wald CI, as statsmodels
mcfadden <- 1 - fit_glm$deviance / fit_glm$null.deviance
cat(sprintf("\nglm: McFadden pseudo-R2 = %.3f, converged = %s\n",
            mcfadden, fit_glm$converged))

# --- 2. Firth's penalized logit ----------------------------------------------
fit_firth <- logistf(y ~ ., data = d)

# --- Odds ratios per +1 standard deviation ----------------------------------
or_table <- data.frame(
  feature    = FEATURES,
  glm_OR     = exp(coef(fit_glm)[FEATURES]),
  glm_low    = exp(ci_glm[FEATURES, 1]),
  glm_high   = exp(ci_glm[FEATURES, 2]),
  glm_p      = summary(fit_glm)$coefficients[FEATURES, 4],
  firth_OR   = exp(coef(fit_firth)[FEATURES]),
  firth_low  = exp(fit_firth$ci.lower[FEATURES]),
  firth_high = exp(fit_firth$ci.upper[FEATURES]),
  firth_p    = fit_firth$prob[FEATURES],
  row.names  = NULL
)
or_table <- or_table[order(-abs(log(or_table$firth_OR))), ]

cat("\nOdds ratio per +1 SD (glm = ordinary logit, firth = penalized):\n")
print(format(or_table, digits = 3), row.names = FALSE)

write.csv(or_table, "r/task_b_logit_odds_ratios.csv", row.names = FALSE)
cat("\nSaved r/task_b_logit_odds_ratios.csv\n")
