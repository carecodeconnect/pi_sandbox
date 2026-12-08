# 01_dummy_baseline

## Question / hypothesis

What macro F1 does a model reach when it ignores every feature and always predicts the most common species?

## Motivation

- **Sourcing strategy:** user
- **Source(s):**
  - The baseline recorded under Modeling decisions in the journal: majority class (Adelie).
- **Why this matters:** It is the floor every later model has to beat, and it proves that loading, fitting, predicting and scoring work end to end before a real model is added.

## Method

- **Files touched:** `experiments/01_dummy_baseline.py`, `tests/smoke/test_01_dummy_baseline.py`
- **Change versus baseline (or previous experiment):** none; this is the baseline. Load the penguins table, separate `species` from the features, and predict the most frequent class.
- **Cross-validation:** the scheme locked under Modeling decisions
  in the journal.
- **Out of scope for this experiment:** any use of the features; imputation; scaling; tuning.
- **Pipeline:** <!-- results-embed: pipeline -->

## Risks / things that could invalidate the result

- Macro F1 will be low by construction (two of three classes are never predicted), so it says nothing about how hard the problem is.
- With 68 Chinstrap, each of the 5 folds holds only about 14 of them; fold-to-fold spread matters more than the mean.

## Status

- **State:** done
- **Approved by user on:** 2026-12-08
- **Headline result:** macro F1 0.204 ± 0.011 (accuracy 0.442)
- **Persisted report:** [View run](http://127.0.0.1:5000/#/experiments/3/runs/9c157c35d1b14029bed88f4446181354) · mlflow · run: 9c157c35d1b14029bed88f4446181354
- **Audit findings:** 1 issue: SKD002 potential underfitting, expected for a model that ignores the features. 1 tip: SKD009 far below a gradient boosting reference.
- **Implication for next iteration:** Any model that uses the features should clear this floor easily; next is logistic regression.

## Results

Macro F1 is 0.204 ± 0.011 over 5 folds, with accuracy 0.442: the share of Adelie. Chinstrap and Gentoo are never predicted, so their recall is 0. The automated checks flag underfitting, as intended for a floor.

## Notebooks

### Evaluation notebook

### Audit notebook
