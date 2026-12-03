"""Automatic data profiling (third tool, ydata-profiling): one HTML report per table.

It checks the manual Data Understanding (01, 02) and Data Preparation (03) work with an independent tool:
types, missing values, distributions, duplicates, constant or highly correlated columns.

ydata-profiling needs pandas < 3, so it cannot be installed in the project environment (pandas 3).
Use a separate environment, for example:

    python3.12 -m venv .venv-profiling
    .venv-profiling/bin/pip install ydata-profiling "pandas<3" setuptools
    .venv-profiling/bin/python src/profile_data.py          # from the repository root

Writes docs/profiling/<table>.html.
"""

from pathlib import Path

import pandas as pd
from ydata_profiling import ProfileReport

OUT = Path("docs/profiling")

# Raw tables behind the three tasks (Data Understanding) and the final datasets (Data Preparation)
TABLES = {
    "raw_Teams": ("data/Teams.csv", "Teams (raw): one row per team-season, source of tasks (a) and (b)"),
    "raw_Coaches": ("data/Coaches.csv", "Coaches (raw): one row per coach stint, source of the target of task (b)"),
    "raw_Scoring": ("data/Scoring.csv", "Scoring (raw): one row per player stint, source of the target of task (c)"),
    "raw_Master": ("data/Master.csv", "Master (raw): one row per person (players and coaches)"),
    "processed_teams_690": ("data/processed/dataset_pruned_690.csv",
                            "Tasks (a) and (b): 690 team-seasons 1982-2009 after data preparation"),
    "processed_pim": ("data/processed/dataset_pim_pruned.csv",
                      "Task (c): skater-seasons 1982-2009 after data preparation"),
}


def main():
    OUT.mkdir(parents=True, exist_ok=True)
    for name, (path, title) in TABLES.items():
        df = pd.read_csv(path, low_memory=False)
        # raw tables: only the seasons used in the project (1982-2009), as in the notebooks
        if name.startswith("raw_") and "year" in df.columns:
            df = df[df["year"].between(1982, 2009)]
        # minimal mode: no interactions or heavy correlation plots, so the reports stay small
        report = ProfileReport(df, title=title, minimal=True, progress_bar=False)
        report.to_file(OUT / f"{name}.html")
        print(f"{name}: {len(df):,} rows x {df.shape[1]} columns -> {OUT / (name + '.html')}")


if __name__ == "__main__":
    main()
