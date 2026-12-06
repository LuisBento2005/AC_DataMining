# AC_DataMining – NHL season prediction (group G76)

Data mining case study for *Aprendizagem Computacional* (FEUP, M.EIC, 2026/27).
From 22 tables of NHL history (1909–2009), we predict, **the day before a new season starts**:

| Task | Question | Type | Notebook |
|---|---|---|---|
| (a) | Final regular-season ranking of the teams | regression → ranking | `notebooks/04a_modelling_ranking.ipynb` |
| (b) | Which teams change coach **during** the season | binary classification (imbalanced) | `notebooks/04b_modelling_coach.ipynb` |
| (c) | Regular-season penalty minutes (PIM) of each player | regression (count) | `notebooks/04c_modelling_pim.ipynb` |

The presentation (`slides/G76_presentation_final.pptx`) is also the report. This repository holds everything needed to reproduce its results. The forecasts for the test season (2010) are on slide 14: the standings (a), the coach-change risk (b) and the PIM of the players who start 2010 with Philadelphia (c).

## Methodology: CRISP-DM, one notebook per phase

| Phase | Notebook | Main outputs |
|---|---|---|
| 1. Business Understanding | `00_business_understanding.ipynb` | requirements, end users, business goals G1–G4, data mining goals, success criteria and baselines |
| 2. Data Understanding | `01_eda.ipynb`, `02_statistical_analysis.ipynb` | eras and drift, leakage checks, PCA, clustering, survival analysis, count models; figures in `docs/figures/du/` |
| 3. Data Preparation | `03_data_preparation.ipynb` | integration, 6 data-quality dimensions, feature engineering, missing values, outliers, redundancy, transformations, sampling, imbalance, feature selection; datasets in `data/processed/` |
| 4–5. Modelling and Evaluation | `04*_*.ipynb` | baselines, 6–7 algorithms, tuning, walk-forward evaluation, statistical tests, overfitting, model improvement, feature importance, white-box models; figures in `docs/figures/mod/` |

Every feature of season *t* uses only information known before season *t*. All models are evaluated with a **walk-forward** scheme: for each test season *t* in 2000–2009 (2004 was not played), train on the seasons before *t* and predict *t*.

## Repository structure

```
data/                 the 22 original CSV tables (never modified)
data/hockey_test_season/  the 2010 test season released on Moodle (no targets), used for the forecasts of slide 14
data/hockey.db        SQLite database built from the CSVs (generated, not in git)
data/processed/       datasets produced by 03_data_preparation (inputs of the modelling notebooks)
sql/                  SQL queries used to explore and build the features (CTEs, window functions)
src/load_db.py        builds data/hockey.db from the CSVs
src/profile_data.py   automatic data profiling reports (ydata-profiling)
notebooks/            one notebook per CRISP-DM phase (see above)
r/                    second analytics tool: R scripts that check and extend the Python models, and their outputs
docs/figures/         figures used in the notebooks and the slides (du = understanding/preparation, mod = modelling)
docs/profiling/       HTML data profiling reports of the raw tables and the final datasets
docs/ideal_plan.md    work plan and roles (project management)
docs/reflexoes.md     reflections at the end of each CRISP-DM phase
slides/G76_presentation_final.pptx      presentation / report (32 slides: 16 for the talk, 16 annexes)
slides/G76_presentation_first_run.pptx  earlier 40-slide version, kept for reference
GUIDE.md              project guide: each step and the rubric line it covers
requirements.txt      exact package versions
```

## How to reproduce

**1. Environment** (Python 3.13; tested on Linux):

```bash
python -m venv .venv
source .venv/bin/activate          # Windows: .venv\Scripts\activate
pip install -r requirements.txt
```

**2. Database** (run from the repository root):

```bash
python src/load_db.py              # creates data/hockey.db, one table per CSV
```

**3. Notebooks**, in this order, from the `notebooks/` folder (they use relative paths such as `../data/`):

| Order | Notebook | Reads | Writes |
|---|---|---|---|
| 1 | `00_business_understanding` | `hockey.db` | – |
| 2 | `01_eda` | `hockey.db`, `sql/` | `docs/figures/du/` |
| 3 | `02_statistical_analysis` | `hockey.db`, `sql/` | `docs/figures/du/` |
| 4 | `03_data_preparation` | `hockey.db`, `sql/` | `data/processed/`, `docs/figures/du/` |
| 5 | `04a_modelling_ranking` | `data/processed/`; `hockey.db` and `sql/` for the 2010 prediction | `docs/figures/mod/moda*` |
| 6 | `04b_modelling_coach`, `04c_modelling_pim` | `data/processed/` | `docs/figures/mod/modb*`, `mod*` |

`data/processed/` is already in the repository, so `04b` and `04c` can be run directly after step 1 (`04a` also needs the database of step 2 for its 2010 prediction). Each notebook can be run with *Run All* in Jupyter / VS Code, or from the command line:

```bash
cd notebooks
jupyter nbconvert --to notebook --execute --inplace 04a_modelling_ranking.ipynb
jupyter nbconvert --to notebook --execute --inplace 04b_modelling_coach.ipynb
jupyter nbconvert --to notebook --execute --inplace 04c_modelling_pim.ipynb
```

The slowest notebooks are `03_data_preparation` and `04c_modelling_pim` (about 10–15 minutes each on a laptop: walk-forward loops, parameter search and learning curves). The others run in a few minutes or less. Random seeds are fixed, so the results are reproducible; the reported training times change from run to run. With the versions of `requirements.txt`, `00`–`03` reproduce their numbers (one KNN-imputed value in `03` differs in the 4th decimal), and `04c` was run in this environment. `04a` and `04b` were run by other members of the group in their own environments (`04a` with Python 3.14), so re-running them reproduces every number except those of the tree-based models, which differ slightly with the library version: decision tree, random forest and HistGradientBoosting in `04a`, HistGradientBoosting in `04b`. Their saved outputs are the ones reported in the slides. All notebooks were run end to end without errors on 3 Dec 2026.

**4. R scripts** (second analytics tool; R 4.x). They read `data/processed/`, so they only need step 1 of the Python part (or nothing, since `data/processed/` is in the repository). Install the packages once, then run each script **from the repository root**:

```bash
Rscript -e 'install.packages(c("jsonlite", "logistf", "MASS", "glmnet"), repos = "https://cloud.r-project.org")'
Rscript r/task_a_lasso.R
Rscript r/task_b_logit.R
Rscript r/task_c_count_models.R
```

| Script | Task | What it does | Writes |
|---|---|---|---|
| `task_a_lasso.R` | (a) | Rebuilds the final model of `04a` (tuned Lasso, walk-forward 2000–2009) with `glmnet`, and fits OLS on all features for confidence intervals | `task_a_lasso_walk_forward.csv`, `task_a_lasso_coefficients.csv` |
| `task_b_logit.R` | (b) | Same logistic regression as `04b` §12, plus a Firth (penalized) logit with `logistf`, which handles the perfect separation of `is_second_season` and `is_expansion_team` | `task_b_logit_odds_ratios.csv` |
| `task_c_count_models.R` | (c) | Poisson, quasi-Poisson and negative binomial GLMs (`MASS::glm.nb`) in the walk-forward of `04c`: overdispersion test and comparison on the test seasons | `task_c_count_models_scores.csv`, `task_c_count_models_by_season.csv`, `task_c_count_models_coefficients.csv` |

Each script prints its results and, as a comment, the values it must reproduce from the notebooks, so the two tools can be compared line by line. Last run (R 4.5.3): all three scripts reproduce the notebook values (e.g. Lasso ρ 0.602 and RMSE 11.54 points; Poisson deviance 18.21).

**5. Data profiling** (third tool, `ydata-profiling`). It needs pandas < 3, so it runs in its own environment, not in `.venv`:

```bash
python3.12 -m venv .venv-profiling
.venv-profiling/bin/pip install ydata-profiling "pandas<3" "setuptools<81"
.venv-profiling/bin/python src/profile_data.py      # from the repository root, about 1 minute
```

It writes one HTML report per table to `docs/profiling/`: the raw `Teams`, `Coaches`, `Scoring` and `Master` (seasons 1982–2009) and the two final datasets of `03`. It is an independent check of the manual DU/DP work and agrees with it: no duplicate rows, `lgID` and `stint` constant (NHL only, one row per team-season), and only structural missing values in the final datasets (rookie coaches 12.5%, expansion teams, players without a previous season 19.6%), which `04a`–`04c` impute inside each training fold.

## Team

| Member | Individual factor |
|---|---|
| João Ferreira | 1.0 |
| Luís Bento | 1.0 |
| João Marques | 1.0 |
