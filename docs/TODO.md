# What is missing or needs rework (excluding the slides)

Last review: 1 Dec 2026, against the grading rubric. BU, DU, DP and the modelling notebooks are close to the top level; most of the gaps are in project management and tools.

## Test season 2010 (deadline 6 Dec, extended)

The teacher released `data/hockey_test_season/`: the 2010 season without targets. The delivery needs **one extra slide with our 2010 predictions for all three tasks**. Forecasts are made the day before the first game of 2010.

Status on 1 Dec: the test files are committed (branch `Features`, commit `87da608`), but **no notebook uses them yet**.

- [x] **Commit `data/hockey_test_season/`.**
- [ ] **Load it reproducibly** (e.g. into `hockey.db` or a copy of it). Include the test `Master.csv`: Guy Boucher (TBL) exists only there, so his age and former-player features need it.
- [x] **(a) Rebuild the 2010 rows of 04a §11 from the test `Coaches.csv`.** Done on 1 Dec: §11.1 now loads the test Teams, Coaches and Master into the database copy. Result: the predictions move by at most 0.5 points (PHO +0.5, TBL +0.4, ATL −0.5), and no seed or playoff decision changes. §11 assumes that the coach who finished 2009 starts 2010. The test data shows that this is wrong for 6 teams, whose coach features (tenure, games, win %, awards, age, hot seat) are therefore wrong:

  | Team | §11 assumed | Real 2010 coach | NHL coaching history |
  |---|---|---|---|
  | CBS | noelcl01c | Scott Arniel | none |
  | TBL | tocchri01c | Guy Boucher | none |
  | NJD | lemaija01c | John MacLean | none |
  | ATL | anderjo01c | Craig Ramsay | 49 games, last in 2000 |
  | EDM | quinnpa01c | Tom Renney | 428 games, last in 2008 |
  | PHO | gretzwa01c | Dave Tippett | 492 games, last in 2008 |

  The roster features of (a) are all lagged (`_prev`, from 2009), so the 2010 rosters do not change them. After the rebuild, update the predicted standings and the §11 text (assumption 2).
- [ ] **(b) 2010 prediction (missing):** risk ranking / 8-team watchlist for the 30 teams, with the coach features of the **2010 starting coach**. 6 teams start with a coach hired in the summer (the "honeymoon" effect of DU) and 3 coaches have no history (the rookie-coach case).
- [ ] **(c) 2010 PIM predictions (missing) for the 28 players who start 2010 with PHI:**
  - 5 have no NHL history: cold start.
  - 1 last played before 2009: a gap season.
  - 3 are goalies, but the task (c) model is trained on skaters only (03 §3.6). Decide how to predict them (e.g. a simple goalie baseline) and say so on the slide.
- [ ] Check that each 2010 feature uses only what the test files give (no stints, games or results of 2010).

## Project management

- [x] **Plan (Gantt, planned vs actual).** Done on 1 Dec: `docs/ideal_plan.md` + Gantt in the last annex slide (actual = first to last commit of each phase). The planned weeks are already in the first version of `GUIDE.md` (commit `74088d1`, 6 Oct): week 1 = 6–12 Oct, week 8 = 24–30 Nov. The actual dates can be taken from the git history. Add the reason for each deviation, mainly the pause with almost no commits between 14 Oct and 2 Nov, and data preparation taking about twice the planned time.
- [ ] ~~**Task board (PM tool).**~~ Decided not to do it (1 Dec). GitHub Projects or Trello: each task with an owner, a deadline and a link to its commit/PR. Rubric: "detailed task sharing, supported by appropriate management tool".
- [x] **Who did what.** Done on 1 Dec: `docs/ideal_plan.md` and slide 14.
- [ ] ~~**Meeting log with the professor (client).**~~ Decided not to do it (1 Dec). Date and decision of each meeting, e.g. task (b) = coach change *during* the season, task (c) announced on ~13 Nov. Needed for "analysis of requirements **with the end user**". (`docs/meetings.md` existed once but was deleted on 8 Nov.)
- [x] **Phase reflections (methodology).** Done on 1 Dec: `docs/reflexoes.md`. A short reflection at the end of each CRISP-DM phase (decisions, what changed, what we would redo). Only `docs/Business Understanding.md` exists. Rubric: "followed carefully, reflecting on the documentation produced".
- [x] **Collaboration tools.** Done on 1 Dec: WhatsApp + GitHub, on slide 14 and in `docs/ideal_plan.md`. Write down the communication tool we used (Discord / WhatsApp) and the role of each tool (chat, code, data, documents).

## Tools

- [x] **Second analytics tool: R** (task b logistic regression, `r/task_b_logit.R`). R is on the list of course software; KNIME is not.
  - [ ] Commit `r/` and add to the README how to run it (`Rscript r/task_b_logit.R`, packages `jsonlite` and `logistf`).
- [ ] **Data profiling tool** (rubric "other tools"), e.g. ydata-profiling. It does not install in the project environment (it needs Python < 3.14 and pandas < 3), so it would need a separate environment, e.g. `uv run --python 3.13`.

## Notebook rework

- [ ] **04a: training time.** 04b and 04c measure fit time; 04a does not. Rubric: "other factors (e.g. time)".
- [ ] **04b §12: perfect separation in the statsmodels logit.** No expansion team and no second-season team changed coach mid-season in 1982–2008 (0 of 9 each). Because of that the logit did not converge, and the odds ratios of `is_second_season` and `is_expansion_team` are meaningless (CI 0 to inf). Add a note that refers to the R/Firth result:
  - second season: OR 0.73 (0.41–0.99), p = 0.04, the "honeymoon" effect;
  - expansion team: OR 0.89, not significant;
  - the other 13 odds ratios are identical in Python and R.

## Reproducibility and housekeeping

- [ ] **Python version.** The README says Python 3.13, but the local `.venv` is 3.14 and 04b was run on Windows with Python 3.14. Make the README match, and re-run all notebooks once in the same environment before submission.
- [ ] **Branch `Claude-Cooking`.** Never merged (an early prototype from 5 Nov): delete it or explain it.
