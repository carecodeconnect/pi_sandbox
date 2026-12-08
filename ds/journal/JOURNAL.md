# JOURNAL

## Status

| Variable | Value |
|---|---|
| Project / dataset | `palmer-penguins` species classification |
| Goal | Predict a penguin's species from its measurements, island and sex, and compare a simple baseline with a gradient boosting model. |
| Last experiment | 03_gradient_boosting — done |
| Last result | macro F1 0.980 ± 0.014; best so far is 02_logistic_regression at 0.988 ± 0.007 |

## Data understanding

| Variable | Value |
|---|---|
| Status | done — 2026-12-08 |
| Summary | 344 rows, 8 columns, no duplicates. Target `species`: 152 Adelie, 124 Gentoo, 68 Chinstrap, none missing. The four measurements separate the species well; Adelie and Chinstrap differ mainly in bill length. 11 rows have a missing `sex`, 2 of them also lack the measurements. Island is strongly tied to species. |
| Report | [data_analysis/data_analysis.md](../data_analysis/data_analysis.md) |

## Modeling decisions

| Variable | Value |
|---|---|
| Status | locked |
| Revised on | n/a |
| Prediction goal | point_labels |
| Deployment | iid |
| Horizon | n/a |
| Gap | n/a |
| Generalize to | n/a |
| Known at predict | n/a |
| Time role | n/a |
| Metric role | thresholded |
| Metric | macro F1 |
| Baseline | dummy |
| Baseline note | majority class (Adelie) |
| Folds | 5 |

## History

| Stem | Intent (one line) | Status | Headline result | Report | Design note |
|---|---|---|---|---|---|
| 01_dummy_baseline | Majority-class floor: always predict Adelie | done | macro F1 0.204 ± 0.011 (accuracy 0.442) | [View run](http://127.0.0.1:5000/#/experiments/3/runs/9c157c35d1b14029bed88f4446181354) · mlflow · run: 9c157c35d1b14029bed88f4446181354 | [01_dummy_baseline.md](01_dummy_baseline.md) |
| 02_logistic_regression | Logistic regression on all seven features | done | macro F1 0.988 ± 0.007 (accuracy 0.988) | [View run](http://127.0.0.1:5000/#/experiments/3/runs/265874d17f07497a824e00071970e137) · mlflow · run: 265874d17f07497a824e00071970e137 | [02_logistic_regression.md](02_logistic_regression.md) |
| 03_gradient_boosting | Histogram gradient boosting, same features and folds as 02 | done | macro F1 0.980 ± 0.014 (accuracy 0.983) | [View run](http://127.0.0.1:5000/#/experiments/3/runs/7aae5538dec34d86adfc5913407ad4e2) · mlflow · run: 7aae5538dec34d86adfc5913407ad4e2 | [03_gradient_boosting.md](03_gradient_boosting.md) |

## Ideas

| Question | Status | Experiment | Source |
|---|---|---|---|

## Backlog

| # | Item | Source |
|---|---|---|
