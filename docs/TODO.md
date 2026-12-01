# What is missing or needs rework (excluding the slides)

Last review: 1 Dec 2026, against the grading rubric.

## Test season 2010 (deadline 6 Dec, extended)

The teacher released `data/hockey_test_season/`: the 2010 season without targets. The delivery needs **one extra slide with our 2010 predictions for all three tasks**. Forecasts are made the day before the first game of 2010. Task (a) is done (04a §11); (b) and (c) are missing.

- [ ] **Load it reproducibly** in 04b and 04c (04a §11.1 already loads the test Teams, Coaches and Master into a copy of the database). Include the test `Master.csv`: Guy Boucher (TBL) exists only there, so his age and former-player features need it.
- [ ] **(b) 2010 prediction (missing):** risk ranking / 8-team watchlist for the 30 teams, with the coach features of the **2010 starting coach**. 6 teams start with a coach hired in the summer (the "honeymoon" effect of DU) and 3 coaches have no history (the rookie-coach case):

  | Team | Real 2010 coach | NHL coaching history |
  |---|---|---|
  | CBS | Scott Arniel | none |
  | TBL | Guy Boucher | none |
  | NJD | John MacLean | none |
  | ATL | Craig Ramsay | 49 games, last in 2000 |
  | EDM | Tom Renney | 428 games, last in 2008 |
  | PHO | Dave Tippett | 492 games, last in 2008 |

- [ ] **(c) 2010 PIM predictions (missing) for the 28 players who start 2010 with PHI:**
  - 5 have no NHL history: cold start.
  - 1 last played before 2009: a gap season.
  - 3 are goalies, but the task (c) model is trained on skaters only (03 §3.6). Decide how to predict them (e.g. a simple goalie baseline) and say so on the slide.
- [ ] Check that each 2010 feature uses only what the test files give (no stints, games or results of 2010).

## Tools

- [ ] **R in the README:** how to run it (`Rscript r/task_b_logit.R`, packages `jsonlite` and `logistf`).
- [ ] **Data profiling tool** (rubric "other tools"), e.g. ydata-profiling. It does not install in the project environment (it needs pandas < 3), so it would need a separate environment, e.g. `uv run --python 3.13`.

## Notebook rework

- [ ] **04a: training time.** 04b and 04c measure fit time; 04a does not. Rubric: "other factors (e.g. time)".
- [ ] **04b §12: perfect separation in the statsmodels logit.** No expansion team and no second-season team changed coach mid-season in 1982–2008 (0 of 9 each). Because of that the logit did not converge, and the odds ratios of `is_second_season` and `is_expansion_team` are meaningless (CI 0 to inf). Add a note that refers to the R/Firth result:
  - second season: OR 0.73 (0.41–0.99), p = 0.04, the "honeymoon" effect;
  - expansion team: OR 0.89, not significant;
  - the other 13 odds ratios are identical in Python and R.

## Reproducibility

- [ ] **Re-run all notebooks** once in the same environment before submission. The README says Python 3.13 and the local `.venv` is 3.13.9, but 04b was run on Windows with Python 3.14.
