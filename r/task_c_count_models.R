# Task (c) - count models for penalty minutes in R: Poisson, quasi-Poisson and negative binomial GLMs
# Same data, features, preparation and walk-forward as 04c. Run from the repository root:
#   Rscript r/task_c_count_models.R
#
# Question: PIM are very overdispersed (variance >> mean). 04c uses a Poisson model (quasi-Poisson for the
# intervals). Is a negative binomial model, the usual model for overdispersed counts, a better choice?

library(jsonlite)
library(MASS)   # glm.nb

skaters <- read.csv("data/processed/dataset_pim_pruned.csv")
meta <- fromJSON("data/processed/pim_feature_metadata.json")
full <- read.csv("data/processed/dataset_pim_full.csv")[, c("year", "playerID", "pim_prev")]
n_rows <- nrow(skaters)
skaters <- merge(skaters, full, by = c("year", "playerID"), all.x = TRUE)
stopifnot(nrow(skaters) == n_rows)   # one row of the full file per player-season

FEATURES <- meta$kept_features
LOG_COLS <- unname(unlist(meta$log_replaces))   # the raw columns that get log(1 + x)
EVAL_YEARS <- meta$eval_years
MIN_PRED <- 1   # as in 04c: predictions are cut at 1 for the Poisson deviance

# Iteration 3 of 04c: rookies and returning players get the values their history implies
fill_history <- function(df) {
  no_prev <- is.na(df$gp_prev)
  df$gp_prev[no_prev] <- 0
  df$pim_pg_prev_shrunk[no_prev] <- df$league_pim_pg_prev[no_prev]
  df$team_pim_pg_rel_prev[no_prev] <- 0
  no_career <- is.na(df$career_pim_pg_before)
  df$career_pim_pg_before[no_career] <- df$league_pim_pg_prev[no_career]
  df$career_pts_pg_before[no_career] <- 0
  df
}

# Preparation of 04c ("winsorizing + log + standardizing"), learned on the training seasons only
prepare <- function(train, test) {
  for (col in FEATURES) {
    v <- as.numeric(train[[col]])
    w <- as.numeric(test[[col]])
    med <- median(v, na.rm = TRUE)
    v[is.na(v)] <- med
    w[is.na(w)] <- med
    q <- quantile(v, c(0.01, 0.99), names = FALSE)   # type 7, the same as pandas
    v <- pmin(pmax(v, q[1]), q[2])
    w <- pmin(pmax(w, q[1]), q[2])
    if (col %in% LOG_COLS) {
      v <- log1p(v)
      w <- log1p(w)
    }
    m <- mean(v)
    s <- sd(v)
    train[[col]] <- (v - m) / s
    test[[col]] <- (w - m) / s
  }
  list(train = train[, FEATURES], test = test[, FEATURES])
}

poisson_deviance <- function(y, pred) {
  mu <- pmax(pred, MIN_PRED)
  mean(2 * (ifelse(y > 0, y * log(y / mu), 0) - y + mu))
}

player_group <- function(df) {
  ifelse(df$is_rookie == 1, "rookie", ifelse(df$is_returning == 1, "returning", "veteran"))
}

# B1 of 04c: last season's PIM; players without it get the median PIM of their group in the training seasons
b1 <- function(train, test) {
  fallback <- tapply(train$target_pim, player_group(train), median)
  pred <- test$pim_prev
  miss <- is.na(pred)
  pred[miss] <- as.numeric(fallback[player_group(test)[miss]])
  pred
}

walk_forward <- function(data, window = NA) {
  seasons <- list()
  preds <- list()
  for (t in EVAL_YEARS) {
    train <- data[data$year < t, ]
    if (!is.na(window)) train <- train[train$year >= t - window, ]
    test <- data[data$year == t, ]

    p <- prepare(train, test)
    d_train <- cbind(p$train, target_pim = train$target_pim)
    pois <- glm(target_pim ~ ., data = d_train, family = poisson)
    nb <- glm.nb(target_pim ~ ., data = d_train, control = glm.control(maxit = 100))

    pred <- data.frame(
      year = t,
      y = test$target_pim,
      B1 = b1(data[data$year < t, ], test),   # B1 always uses all the seasons before t, as in 04c
      Poisson = predict(pois, newdata = p$test, type = "response"),
      NB = predict(nb, newdata = p$test, type = "response")
    )
    preds[[length(preds) + 1]] <- pred
    seasons[[length(seasons) + 1]] <- data.frame(
      year = t,
      train_rows = nrow(train),
      deviance_B1 = poisson_deviance(pred$y, pred$B1),
      deviance_Poisson = poisson_deviance(pred$y, pred$Poisson),
      deviance_NB = poisson_deviance(pred$y, pred$NB),
      NB_theta = nb$theta
    )
  }
  list(seasons = do.call(rbind, seasons), preds = do.call(rbind, preds), pois = pois, nb = nb)
}

pooled <- function(preds, setup) {
  models <- c("B1", "Poisson", "NB")
  data.frame(
    setup = setup,
    model = models,
    deviance = sapply(models, function(m) poisson_deviance(preds$y, preds[[m]])),
    MAE = sapply(models, function(m) mean(abs(preds[[m]] - preds$y))),
    row.names = NULL
  )
}

# 1. Walk-forward on the 9 test seasons, in two setups:
#    A = the setup of the model comparison in 04c (all seasons, missing history = median)
#    B = the setup of the final model of 04c (history filled, last 10 seasons)
cat("Walk-forward 2000-2009, 9 test seasons...\n")
res_a <- walk_forward(skaters)
res_b <- walk_forward(fill_history(skaters), window = 10)

scores <- rbind(pooled(res_a$preds, "A: all seasons"), pooled(res_b$preds, "B: history filled, window 10"))
cat("\nPooled over the 7,906 test player-seasons (lower is better):\n")
print(format(scores, digits = 4), row.names = FALSE)
# check (values of 04c and of the same models in Python/statsmodels):
#   A: B1 28.151 / 19.803, Poisson 18.211 / 18.980 (= the Poisson model of 04c, section 7), NB 18.636 / 19.365
#   B: B1 28.151 / 19.803, Poisson 18.263 / 18.733, NB 18.578 / 19.100

cat("\nDeviance per test season, setup B:\n")
print(format(res_b$seasons, digits = 4), row.names = FALSE)
nb_better <- sum(res_b$seasons$deviance_NB < res_b$seasons$deviance_Poisson)
cat(sprintf("NB better than Poisson in %d of 9 seasons\n", nb_better))
w <- wilcox.test(res_b$seasons$deviance_NB, res_b$seasons$deviance_Poisson, paired = TRUE)
cat(sprintf("Wilcoxon signed-rank (NB vs Poisson, by season): p = %.3f\n", w$p.value))

# 2. Overdispersion, on the last step of setup B (the 10 seasons before 2009)
pois <- res_b$pois
nb <- res_b$nb
dispersion <- sum(residuals(pois, type = "pearson")^2) / pois$df.residual
lr <- 2 * (as.numeric(logLik(nb)) - as.numeric(logLik(pois)))
p_lr <- pchisq(lr, df = 1, lower.tail = FALSE) / 2   # theta is on the boundary of the Poisson model
cat(sprintf("\nLast step (train 1998-2008, %d rows):\n", nrow(pois$model)))
cat(sprintf("  Pearson chi2 / df of the Poisson model = %.2f (1 = no overdispersion)\n", dispersion))
cat(sprintf("  NB theta = %.3f (variance = mu + mu^2 / theta)\n", nb$theta))
cat(sprintf("  log-likelihood: Poisson %.1f, NB %.1f; AIC: Poisson %.1f, NB %.1f\n",
            as.numeric(logLik(pois)), as.numeric(logLik(nb)), AIC(pois), AIC(nb)))
cat(sprintf("  likelihood-ratio test Poisson vs NB: LR = %.1f, p = %.2g\n", lr, p_lr))
# check: Pearson chi2 / df = 20.67, theta = 1.237, log-likelihood -88865.0 (Poisson) and -35281.7 (NB)

# 3. Coefficients: quasi-Poisson (Poisson with the standard errors scaled by the dispersion) vs NB
coef_table <- function(fit, name, dispersion = NULL) {
  s <- if (is.null(dispersion)) summary(fit)$coefficients else summary(fit, dispersion = dispersion)$coefficients
  s <- s[FEATURES, ]
  data.frame(
    model = name,
    feature = FEATURES,
    factor = exp(s[, 1]),                    # expected PIM is multiplied by this for +1 SD of the feature
    low = exp(s[, 1] - qnorm(0.975) * s[, 2]),
    high = exp(s[, 1] + qnorm(0.975) * s[, 2]),
    p = s[, 4],
    row.names = NULL
  )
}
coefs <- rbind(coef_table(pois, "quasi-Poisson", dispersion), coef_table(nb, "negative binomial"))
cat("\nFactor on the expected PIM per +1 SD (95% CI), last step of setup B:\n")
print(format(coefs, digits = 3), row.names = FALSE)
# check: gp_prev 1.516 (quasi-Poisson) and 1.527 (NB); age 0.867 and 0.899

write.csv(scores, "r/task_c_count_models_scores.csv", row.names = FALSE)
write.csv(rbind(cbind(setup = "A", res_a$seasons), cbind(setup = "B", res_b$seasons)),
          "r/task_c_count_models_by_season.csv", row.names = FALSE)
write.csv(coefs, "r/task_c_count_models_coefficients.csv", row.names = FALSE)
cat("\nSaved r/task_c_count_models_scores.csv, r/task_c_count_models_by_season.csv, r/task_c_count_models_coefficients.csv\n")
