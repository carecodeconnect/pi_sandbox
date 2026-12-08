# 02_logistic_regression

## Question / hypothesis

How well does a logistic regression on all features separate the three species, compared with always predicting the most common one?

## Motivation

- **Sourcing strategy:** user
- **Source(s):**
  - The agreed plan for this project: a simple linear model first. The data analysis shows the four measurements separate the species almost linearly (Adelie bills average 38.8 mm against 48.8 mm for Chinstrap; Gentoo flippers average 217 mm against 190 to 196 mm).
- **Why this matters:** A linear model is the simplest learner that uses the features. If it already scores near the ceiling, a more flexible model has little left to gain.

## Method

- **Files touched:** `src/penguins_demo/pipeline.py` (new function `build_logistic_learner`), `experiments/02_logistic_regression.py`, `tests/smoke/test_02_logistic_regression.py`
- **Change versus baseline (or previous experiment):** replace the majority-class predictor with a logistic regression on all seven features. Default tabular preparation: missing values imputed, numeric columns scaled, `island` and `sex` one-hot encoded.
- **Cross-validation:** the scheme locked under Modeling decisions
  in the journal.
- **Out of scope for this experiment:** the folds and the metric; feature selection; regularisation strength; whether `island` and `year` should be used at all.
- **Pipeline:** <!-- results-embed: pipeline -->

## Risks / things that could invalidate the result

- `island` is tied to where the birds were sampled (all Chinstrap on Dream, all Gentoo on Biscoe), so part of the score may not transfer to other sites.
- Each fold holds about 14 Chinstrap, so one or two errors move macro F1 visibly; read the spread across folds, not only the mean.

## Status

- **State:** done
- **Approved by user on:** 2026-12-08
- **Headline result:** macro F1 0.988 ± 0.007 (accuracy 0.988)
- **Persisted report:** [View run](http://127.0.0.1:5000/#/experiments/3/runs/265874d17f07497a824e00071970e137) · mlflow · run: 265874d17f07497a824e00071970e137
- **Audit findings:** 1 issue: SKD008, 7 pairs of prepared features with Spearman correlation above 0.9. Tips: SKD006 coefficients not comparable as importances, SKD016 `C` left at its default. No overfitting, no unstable folds.
- **Implication for next iteration:** Little headroom is left. Correlated features matter only if the coefficients are to be interpreted.

## Results

Macro F1 is 0.988 ± 0.007 over 5 folds, against 0.204 for the majority-class floor. Per-species recall is 0.987 (Adelie), 0.988 (Chinstrap) and 0.992 (Gentoo). The checks pass for overfitting, underfitting and fold stability; they flag 7 highly correlated feature pairs, which affects how coefficients are read, not the score.

## Notebooks

### Evaluation notebook

### Audit notebook
