# AC_DataMining – NHL season prediction (group G76)

Data mining case study for *Aprendizagem Computacional* (FEUP, M.EIC, 2026/27).
From 22 tables of NHL history (1909–2009), we predict, **the day before a new season starts**:

| Task | Question | Type | Notebook |
|---|---|---|---|
| (a) | Final regular-season ranking of the teams | regression → ranking | `notebooks/04a_modelling_ranking.ipynb` |
| (b) | Which teams change coach **during** the season | binary classification (imbalanced) | `notebooks/04b_modelling_coach.ipynb` |
| (c) | Regular-season penalty minutes (PIM) of each player | regression (count) | `notebooks/04c_modelling_pim.ipynb` |

The presentation (`slides/`) is also the report. This repository holds everything needed to reproduce its results.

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
data/hockey.db        SQLite database built from the CSVs (generated, not in git)
data/processed/       datasets produced by 03_data_preparation (inputs of the modelling notebooks)
sql/                  SQL queries used to explore and build the features (CTEs, window functions)
src/load_db.py        builds data/hockey.db from the CSVs
notebooks/            one notebook per CRISP-DM phase (see above)
docs/figures/         figures used in the notebooks and the slides (du = understanding/preparation, mod = modelling)
slides/               presentation / report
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

The slowest notebooks are `03_data_preparation` and `04c_modelling_pim` (about 10–15 minutes each on a laptop: walk-forward loops, parameter search and learning curves). The others run in a few minutes or less. Random seeds are fixed, so the results are reproducible; only the reported training times change from run to run.

## Team

| Member | Individual factor |
|---|---|
| João Ferreira | 1.0 |
| Luís Bento | 1.0 |
| João Marques | 1.0 |
