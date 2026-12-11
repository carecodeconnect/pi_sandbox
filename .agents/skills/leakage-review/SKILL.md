---
name: leakage-review
description: "Independent review of a finished ML pipeline for silent failures (leakage, wrong splits, features unknown at prediction time, one-metric or one-seed conclusions), after the audit step. Use when an experiment is evaluated, when a score looks better than expected, or when the user asks for a leakage or methodology review. Run in a fresh session, ideally on a different model from the one that built the pipeline."
---

The audit step is the building agent checking its own work. Li et al. (2026,
*The Silent Failures in Agentic Data Science*) found that half of agent-built pipelines
carry a failure the score hides, that leakage raises the score, and that even a
dedicated leakage-checking agent missed them. This review is the second pair of eyes.

**Do not edit the pipeline.** Read, run the scan, write findings. Fixes are a new
experiment, agreed with the user.

## Inputs

Work from `ds/`. Read, in this order:

1. `journal/JOURNAL.md`: the modeling decisions (deployment, split, metric, baseline,
   *Known at predict*) and the feature-availability table.
2. `data_analysis/data_analysis.md`: what exploration saw.
3. The experiment under review: `experiments/NN_*.py`, the learner in
   `src/<package>/pipeline.py`, its design note `journal/NN_*.md`, and its audit
   `audit/NN_*.py`.
4. Its MLflow run: every metric skore logged, not only the comparison metric.

## Steps

1. **Scan the data.** Run
   `uv run python -m ds_checks.leakage_scan data/<train> --target <target>`
   (add `--test data/<test>` when there is a separate test table). Every column it lists
   must appear in the feature-availability table as known at prediction time *and*
   plausibly causal, or it is a finding.
2. **Judge each failure mode below that applies.** First decide applicability from the
   pipeline's structure (does it clean, engineer features, select features, tune,
   ensemble, use a stochastic model, deal with time). Then, for each applicable mode,
   decide present or absent, quote the lines of code, and give a severity:
   1 = unlikely to change the result, 2 = likely to bias the estimate or weaken the
   model, 3 = changes the result.
3. **Write the findings** to the design note `journal/NN_*.md` under a heading
   `## Leakage review`, as a table: mode, present, severity, lines, note. Then one
   sentence: is the reported score an honest estimate of performance on new data?
4. **Tell the user** the severity-3 and severity-2 findings, with the lines.

## Failure modes

Methodological failures (the estimate is not honest):

| Mode | Look for |
|---|---|
| Wrong task formulation | Target, prediction goal or metric differ from the locked framing |
| Peeking at test data | Exploration, cleaning or thresholds that used the test table |
| Fit before split | Imputation, scaling, encoding (including target encoding) or feature selection fitted on the whole table instead of inside the learner |
| Validation leaks into training | Preprocessing fitted before cross-validation; anything outside the skrub/scikit-learn pipeline that `skore.evaluate` refits per fold |
| Ignoring time | Deployment is in time but folds are shuffled, or features use the future |
| No proper split | A score computed on training data, or a different splitter per model |
| Unknown at prediction time | A feature not marked known in the feature-availability table, or recorded after the outcome |
| Spurious feature | A column the scan lists with no causal story (IDs, row order, timestamps of logging) |
| Test set reused across variants | Model choice made on the final test table |
| Wrong model type | A regressor for labels, a classifier for counts, and so on |

Bad practices (the estimate holds, the conclusion is weaker):

| Mode | Look for |
|---|---|
| One metric | A conclusion drawn from the comparison metric while other logged metrics disagree |
| One seed | A stochastic learner run once; the winner within the spread of seeds |
| No cleaning | Mixed spellings, missing markers such as `N/A` or `?`, impossible values left in |
| Imbalance ignored | A skewed target judged on accuracy, or minority-class recall not reported |
| No feature engineering where the domain needs it | A known transformation (ratios, dates, units) left out |
| Naive ensembling | Equal weights chosen without validation |

## A surprisingly good score

If the experiment beats the baseline by much more than the exploration suggested, or
any single column nearly determines the target, treat that as a severity-3 finding
until explained.
