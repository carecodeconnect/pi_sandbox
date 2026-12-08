# 03_gradient_boosting

## Question / hypothesis

Does a histogram gradient boosting model beat logistic regression on macro F1 for the same features and folds?

## Motivation

- **Sourcing strategy:** user
- **Source(s):**
  - The agreed plan for this project: compare gradient boosting with the linear model. `02_logistic_regression` is the comparison point.
- **Why this matters:** Gradient boosting can capture interactions and non-linear boundaries. On 344 rows with near-linear class boundaries it may not help, and knowing that is the result.

## Method

- **Files touched:** `src/penguins_demo/pipeline.py` (new function `build_boosting_learner`), `experiments/03_gradient_boosting.py`, `tests/smoke/test_03_gradient_boosting.py`
- **Change versus baseline (or previous experiment):** replace the logistic regression of `02_logistic_regression` with a histogram gradient boosting classifier at default settings and a fixed seed. Same features, same default tabular preparation.
- **Cross-validation:** the scheme locked under Modeling decisions
  in the journal.
- **Out of scope for this experiment:** the folds and the metric; hyperparameter tuning; early stopping; feature selection.
- **Pipeline:** <!-- results-embed: pipeline -->

## Risks / things that could invalidate the result

- With 344 rows and default settings the model may overfit small folds; a lower score than the linear model would not mean boosting is a poor choice in general.
- Differences between the two models of one or two birds per fold are within fold-to-fold noise.

## Status

- **State:** done
- **Approved by user on:** 2026-12-08
- **Headline result:** macro F1 0.980 ± 0.014 (accuracy 0.983)
- **Persisted report:** [View run](http://127.0.0.1:5000/#/experiments/3/runs/7aae5538dec34d86adfc5913407ad4e2) · mlflow · run: 7aae5538dec34d86adfc5913407ad4e2
- **Audit findings:** No issues. Tips: SKD016 `learning_rate` and `max_leaf_nodes` left at defaults; SKD009 on par with the reference.
- **Implication for next iteration:** Gradient boosting does not beat logistic regression here (0.980 against 0.988, within fold-to-fold spread). Keep the simpler model.

## Results

Macro F1 is 0.980 ± 0.014 over 5 folds, slightly below logistic regression (0.988 ± 0.007) and within the spread across folds. Chinstrap recall is the weakest at 0.968 ± 0.046. No automated check raises an issue.

## Notebooks

### Evaluation notebook

### Audit notebook
