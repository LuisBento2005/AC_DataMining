# What is missing or needs rework (excluding the slides)

Last review: 1 Dec 2026, against the grading rubric.

## Test season 2010 (deadline 6 Dec, extended)

The teachers released `data/hockey_test_season/`: the 2010 season without targets. The delivery (slides + code, 6 Dec) needs **one extra slide with our 2010 predictions for all three questions**; for task (c) only the players who start 2010 with PHI. Forecasts are made the day before the first game of 2010. Feedback on 9 Dec.

- [x] **(a)** 04a §11 (Luís): standings with the real 2010 starting coaches.
- [x] **(b)** Done on 1 Dec: 04b §14. Same 2010 rows as 04a §11.1 (rebuilds the stored 2009 rows exactly); the final model (0.5 kNN + 0.5 Logistic) is refitted on 1982–2009 by a one-step function that reproduces the 2009 predictions of §10 exactly. Watchlist: OTT, TBL, FLO, NYR, NYI, COL, MTL, TOR; figure `modb10_watchlist_2010.png`.
- [x] **(c)** Done on 1 Dec: 04c §14 (table + `mod10_pim_2010_phi.png`). Rows built with `sql/player_pim.sql` on a copy of the database (rebuilds 2009 exactly; features unchanged when the 2010 placeholder stats change). 4 rookies, Zherdev returning, 3 goalies with the B1 baseline.
- [x] **2010 slide:** slide 14 of `slides/G76_presentation_v2.pptx` (now 41 slides: 40 + the extra slide). Annex 25 text updated (real 2010 coaches).
- [ ] Claude Slides artifact: still without slide 14 (2010) and the PM slides.

## Tools

- [x] **R in the README:** section 4 of the README (3 scripts); `r/task_a_lasso.R` and `r/task_c_count_models.R` still to commit and to run once (R is not installed on this laptop).
- [ ] **Data profiling tool** (rubric "other tools"), e.g. ydata-profiling. It does not install in the project environment (it needs pandas < 3), so it would need a separate environment, e.g. `uv run --python 3.13`.

## Notebook rework

- [ ] **04a: training time.** 04b and 04c measure fit time; 04a does not. Rubric: "other factors (e.g. time)".
- [ ] **04b §12: perfect separation in the statsmodels logit.** No expansion team and no second-season team changed coach mid-season in 1982–2008 (0 of 9 each). Because of that the logit did not converge, and the odds ratios of `is_second_season` and `is_expansion_team` are meaningless (CI 0 to inf). Add a note that refers to the R/Firth result:
  - second season: OR 0.73 (0.41–0.99), p = 0.04, the "honeymoon" effect;
  - expansion team: OR 0.89, not significant;
  - the other 13 odds ratios are identical in Python and R.

## Reproducibility

- [ ] **Re-run all notebooks** once in the same environment before submission. The README says Python 3.13 and the local `.venv` is 3.13.9, but 04b was run on Windows with Python 3.14. Checked on 1 Dec: re-running 04b in the `.venv` reproduces every number except HistGB (and what depends on it: Friedman, ranks, the 4-model ensemble); the final model (kNN + Logistic) is identical. The 04b outputs were therefore kept and only §14 was added from the new run (same as 04a).
