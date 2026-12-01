# Task (a) - the final model of 04a (tuned Lasso) rebuilt in R with glmnet, plus OLS with confidence intervals
# Same data, features, preparation, tuning and walk-forward as 04a. Run from the repository root:
#   Rscript r/task_a_lasso.R
#
# glmnet with standardize = FALSE solves the same problem as scikit-learn's Lasso
# (1/(2n) * RSS + lambda * sum|b|, lambda = alpha), so the results must match 04a.

library(jsonlite)
library(glmnet)

teams <- read.csv("data/processed/dataset_pruned_690.csv", na.strings = c("", "NA"))
meta <- fromJSON("data/processed/feature_metadata.json")

FEATURES <- meta$kept_features
BINARY <- meta$binary_features
LOG_COLS <- meta$log_columns
EVAL_YEARS <- meta$eval_years
TARGET <- "target_pts_pct_rel"
POINTS <- 164   # relative points % x 164 = points over an 82-game season
ALPHAS <- 10^seq(-5, -1, by = 0.5)   # the grid of 04a, np.logspace(-5, -1, 9)
# centred features are imputed with 0 ("league average", "no trend"), the others with the training median
ZERO_COLS <- FEATURES[grepl("_rel", FEATURES) |
                      FEATURES %in% c("luck_prev", "pts_pct_rel_trend", "home_road_gap_prev", "late_surge_prev")]
teams$made_playoffs <- as.integer(!is.na(teams$eval_playoff))

# Preparation of 04a (class Prepare): impute, winsorize (not the binary flags), log, standardize.
# Learned on X only; returns a function that applies it to any rows.
fit_prep <- function(X) {
  X <- X[, FEATURES]
  for (c in FEATURES) X[[c]] <- as.numeric(X[[c]])
  fill <- sapply(FEATURES, function(c) if (c %in% ZERO_COLS) 0 else median(X[[c]], na.rm = TRUE))
  winsor <- setdiff(FEATURES, BINARY)
  impute <- function(Z) {
    for (c in FEATURES) Z[[c]][is.na(Z[[c]])] <- fill[[c]]
    Z
  }
  X <- impute(X)
  low <- sapply(winsor, function(c) quantile(X[[c]], 0.01, names = FALSE))
  high <- sapply(winsor, function(c) quantile(X[[c]], 0.99, names = FALSE))
  clip <- function(Z) {
    for (c in winsor) Z[[c]] <- pmin(pmax(Z[[c]], low[[c]]), high[[c]])
    Z
  }
  logt <- function(Z) {
    for (c in LOG_COLS) Z[[c]] <- log1p(Z[[c]])
    Z
  }
  X <- as.matrix(logt(clip(X)))
  mu <- colMeans(X)
  s <- apply(X, 2, sd)
  s[s == 0] <- 1
  function(Z) {
    Z <- Z[, FEATURES]
    for (c in FEATURES) Z[[c]] <- as.numeric(Z[[c]])
    Z <- as.matrix(logt(clip(impute(Z))))
    sweep(sweep(Z, 2, mu), 2, s, "/")
  }
}

lasso_path <- function(X, y) {
  glmnet(X, y, family = "gaussian", alpha = 1, lambda = rev(ALPHAS), standardize = FALSE,
         intercept = TRUE, thresh = 1e-12, maxit = 1e6)
}

# Tuning of 04a: inner walk-forward on the last 3 training seasons, lowest mean RMSE
# (on a tie the smallest alpha wins, as in GridSearchCV)
tune_alpha <- function(train) {
  seasons <- tail(sort(unique(train$year)), 3)
  rmse <- sapply(seasons, function(s) {
    tr <- train[train$year < s, ]
    va <- train[train$year == s, ]
    prep <- fit_prep(tr)
    pred <- predict(lasso_path(prep(tr), tr[[TARGET]]), newx = prep(va), s = ALPHAS)
    sqrt(colMeans((pred - va[[TARGET]])^2))
  })
  ALPHAS[which.min(rowMeans(rmse))]
}

# 1. Walk-forward on the 9 test seasons
rows <- list()
for (t in EVAL_YEARS) {
  train <- teams[teams$year < t, ]
  test <- teams[teams$year == t, ]
  a <- tune_alpha(train)
  prep <- fit_prep(train)
  fit <- lasso_path(prep(train), train[[TARGET]])
  pred <- as.numeric(predict(fit, newx = prep(test), s = a))
  y <- test[[TARGET]]
  conf_rank <- ave(-pred, test$eval_confID, FUN = function(v) rank(v, ties.method = "first"))
  rows[[length(rows) + 1]] <- data.frame(
    year = t,
    alpha = a,
    features_kept = sum(as.numeric(coef(fit, s = a))[-1] != 0),
    rmse_points = POINTS * sqrt(mean((pred - y)^2)),
    spearman = cor(y, pred, method = "spearman"),
    kendall = cor(y, pred, method = "kendall"),
    playoff_hits = sum(conf_rank <= 8 & test$made_playoffs == 1)
  )
}
wf <- do.call(rbind, rows)
cat("Tuned Lasso, walk-forward 2000-2009:\n")
print(format(wf, digits = 4), row.names = FALSE)
cat("\nMean of the 9 seasons:\n")
print(round(colMeans(wf[, -1]), 4))
# check (04a, section 5 and 8.7): RMSE 11.54 points, Spearman 0.602, Kendall 0.445, 11.6 playoff teams of 16;
# alpha 0.0032 in 2000-2002, 0.001 in 2003 and 2005, 0.01 in 2006-2009

# 2. Final model: alpha tuned on 2007-2009, fitted on 1982-2009
a_final <- tune_alpha(teams)
prep <- fit_prep(teams)
X_all <- prep(teams)
y_all <- teams[[TARGET]]
lasso <- as.numeric(coef(lasso_path(X_all, y_all), s = a_final))[-1]   # [-1] drops the intercept
cat(sprintf("\nFinal alpha: %.4f, features kept: %d of %d\n", a_final, sum(lasso != 0), length(FEATURES)))
# check: alpha 0.01, 5 features kept

# 3. OLS on all features, for the confidence intervals that the Lasso does not give
ols <- lm(y ~ ., data = data.frame(X_all, y = y_all))
ci <- confint(ols)[FEATURES, ]
coefs <- data.frame(
  feature = FEATURES,
  lasso_points = POINTS * lasso,
  ols_points = POINTS * coef(ols)[FEATURES],
  ols_low = POINTS * ci[, 1],
  ols_high = POINTS * ci[, 2],
  ols_p = summary(ols)$coefficients[FEATURES, 4],
  row.names = NULL
)
coefs <- coefs[order(-abs(coefs$lasso_points), coefs$ols_p), ]
cat(sprintf("OLS R2 = %.3f, adjusted R2 = %.3f\n", summary(ols)$r.squared, summary(ols)$adj.r.squared))
cat("\nPoints per season for +1 SD of each feature (Lasso, and OLS with 95% CI):\n")
print(format(coefs, digits = 3), row.names = FALSE)
# check (04a, section 10.4): Lasso pyth_rel_prev 6.495, shot_share_prev 1.661, is_expansion_team -1.483,
# returning_pts_share_prev 0.532, win_before_pct 0.368; OLS R2 0.445 (adjusted 0.420), pyth_rel_prev 10.345

write.csv(wf, "r/task_a_lasso_walk_forward.csv", row.names = FALSE)
write.csv(coefs, "r/task_a_lasso_coefficients.csv", row.names = FALSE)
cat("\nSaved r/task_a_lasso_walk_forward.csv and r/task_a_lasso_coefficients.csv\n")
