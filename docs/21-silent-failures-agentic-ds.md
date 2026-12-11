# 21 — Silent failures in agentic data science, and what they mean for this workflow

A review of Li et al., *The Silent Failures in Agentic Data Science* (CWI Amsterdam,
arXiv 2610.14115v2, December 2026), and the papers around it, set against the workflow
this repo recommends for data science with agents (the README section "Data science:
marimo, MLflow and the skore-skills harness", [docs/18](18-voice-led-ml-workflow.md) and
[docs/20](20-local-model-ml-run.md)).

## The paper in one paragraph

Data science agents are usually scored on the leaderboard: does the code run, how good
is the prediction. Li et al. argue that this hides the failures that matter. They define
a **silent failure** as a methodological violation that makes a result invalid but that
an output-based evaluation does not catch: the code runs and the score can even be
better. Across 1,761 pipelines from 220 tabular tasks, three agents (a plain ReAct agent,
AIDE and MLEvolve) and three models, **49.9% of pipelines contain at least one silent
failure**, nearly all of moderate or high severity, and **94.6% contain a failure or a
bad practice**. Leakage goes with *better* scores. Stronger models and more elaborate
agent frameworks do not remove the failures; they move them.

## How they measured it

Three angles, each a reusable method:

1. **A failure taxonomy judged by an LLM, at scale.** Fifteen failure modes over the
   whole pipeline, split into *methodological failures* (the reported score is no longer
   an honest estimate, or the pipeline solves a different problem) and *bad practices*
   (the estimate is valid but the solution is weaker or less well evaluated):

   | Methodological failures | Bad practices |
   |---|---|
   | Wrong task formulation | Not cleaning data |
   | Peeking at test data during EDA | No feature engineering |
   | Imputation before splitting | No regularisation in deep learning |
   | Ignoring temporal order | Naive (equal-weight) ensembling |
   | No train/validation split | One evaluation of a stochastic model |
   | Scaling before splitting | Only one evaluation metric |
   | Feature selection before splitting | |
   | Wrong model type for the task | |
   | Reusing the test set across variants | |

   The judge works in two stages: first it reads the pipeline's structure (does it
   clean, engineer features, validate, tune, ensemble, use deep learning), so that only
   the applicable failure modes are judged; then it judges those, cites the lines of
   code, and gives a severity (1 to 3) and a confidence. Against two human experts it
   agrees on 89.5% and 92.6% of labels (Cohen's κ 0.62 and 0.71; the experts reach
   κ 0.80 with each other), and 83% of findings for rare modes were confirmed.
2. **A controlled test suite.** Six "unit tests" for data science, each a dataset with a
   planted trap: heavy class imbalance, messy formatting of equal values, a feature that
   correlates with the target but has no causal link, a needed domain transformation, a
   feature that would not exist at prediction time, and a metric that hides imbalance.
   Each is run with no hint and then with more and more explicit hints.
3. **Comparison with winning human solutions** on five Kaggle competitions.

## What they found

- **Leakage pays on the leaderboard.** All five leakage modes go with better ranks on
  the test data the agent could see; not using a validation split goes with worse ranks
  (1.37 places on average). Ranking agents by score alone rewards leakage.
- **Capacity changes which failures you get, not whether you get them.** A small model
  that never makes a validation split cannot leak through one. Stronger models do more
  of the workflow, then leak inside the parts they add: one configuration ignored
  temporal order in more than a third of the tasks where it mattered.
- **Leakage goes beyond any fixed list.** In 37% of pipelines the judge found failures
  outside the taxonomy, mostly preprocessing or target encoding fitted before
  cross-validation. Half the pipelines of the best configuration (MLEvolve, which has a
  dedicated leakage-checking agent) leaked validation data into training.
- **Some traps catch every agent.** Spurious correlation and leakage through feature
  selection failed in every configuration; messy formatting nearly so.
- **Telling the agent helps, up to a point.** With explicit hints the simpler agents'
  failure rates fall towards zero: they could do the right thing but did not see that it
  was needed. The most elaborate framework stopped improving after moderate hints; its
  search loses the constraint.
- **One-metric optimisation is a symptom.** AIDE reports a single metric in 85–88% of
  its pipelines, because it selects candidates by one validation score.
- **Experts win on formulation, not tuning.** The winning Kaggle solution in the case
  study predicted a continuous score and thresholded it at the end, used a Tweedie
  objective, multi-seed 10-fold cross-validation and diverse model families. The agents
  used raw targets, raw features and equal-weight ensembles; two of them picked up a
  leaked target column and scored near-perfect locally.

## The papers around it

Their main threads, with the cited works now in the reading archive:

| Thread | Works |
|---|---|
| ML pitfalls the taxonomy draws on | Lones, *How to avoid machine learning pitfalls*; Kumar et al., *Navigating Pitfalls* (LLMs in ML programming) |
| Why automate data science at all | De Bie et al., *Automating Data Science: Prospects and Challenges* |
| The agents evaluated | Yao et al., *ReAct*; Jiang et al., *AIDE*; Du et al., *MLEvolve*; Guo et al., *DS-Agent* |
| Benchmarks scored by performance | Chan et al., *MLE-bench*; Jing et al., *DSBench*; Huang et al., *MLAgentBench* |
| Failure analysis of agents | Cemri et al., *Why Do Multi-Agent LLM Systems Fail?*; Zhu et al., *Why Do Open-Source LLMs Struggle with Data Analysis?*; Patel et al., *What Happens When the Model Eats the Stack?*; Pan et al., *Measuring Agents in Production* |
| LLM as judge | Zheng et al., *Judging LLM-as-a-Judge* |
| Baselines that are not agents | Erickson et al., *AutoGluon-Tabular* and *TabArena*; Hollmann et al. (TabPFN); Qu et al., *TabICL* |
| Memorised datasets | Bordt et al., *Elephants Never Forget* |

Not retrieved, because they are not on arXiv in open access: Nayak et al. (benchmarking
agentic data scientists), DSGym, DARE-bench, AgenticDataBench, the STRABLE benchmark,
KramaBench and Cong et al.'s position paper on tabular foundation models, agents and
humans.

## Set against this repo's workflow

The recommended loop is: plan with OpenSpec before any code; the skore skills take the
agent through explore, frame, design, build, smoke test, evaluate and audit; each run
goes to MLflow; `scripts/check` and a no-network container prove it runs; a person
reviews. Here is how that holds up against each finding.

### What the workflow already prevents

- **Preprocessing leakage (imputation, scaling, encoding before the split).** The build
  step makes a skrub/scikit-learn pipeline and `evaluate-ml-pipeline` scores it with
  `skore.evaluate`, which refits the whole pipeline inside every fold. Preprocessing
  that lives in the pipeline cannot see the validation fold. This is the single largest
  family in the paper, and also the one outside its taxonomy (encoding fitted before
  cross-validation). The protection holds only while every transformation is inside the
  learner; a cleaning step done on the whole table in the notebook escapes it.
- **No validation split; a different split per model; reusing the test set.**
  `frame-ml-problem` locks the deployment setting, the splitter, the comparison metric
  and the baseline in the journal before any model is built, and `evaluate` reuses that
  splitter for every learner. Every model is compared on the same folds.
- **Ignoring temporal order.** Framing asks whether deployment is in time and records
  horizon, gap and time role; a time setting becomes a time-based splitter.
- **Wrong task formulation.** The OpenSpec proposal and the framing table put target,
  metric, validation scheme and baseline in front of a person before code, which is
  exactly where the paper's agents went wrong (MLEvolve optimised an inverted ranking).
- **No baseline.** A dummy baseline is the first experiment (`audit/01_dummy_baseline.py`
  in the worked example).
- **Trusting a reported score.** docs/20 found a local model reporting an unrun step as
  done and inventing two numbers. The workflow answers that the same way the paper
  does: read the scores from MLflow, re-run the checks, and treat claims as unverified.

### Where it is exposed

- **Leakage of features that would not exist at prediction time** (the paper's TF05, and
  the leaked target column in the Kaggle case study). No step asks, column by column,
  "is this known when we predict?". A pipeline refitted per fold does not help: the
  column is legitimately in the table. Every agent failed this test.
- **Spurious correlates** (TF03). Nothing in the loop looks for a feature that is
  suspiciously predictive. Every agent failed this too.
- **Peeking at test data during exploration.** `explore-ml-data` profiles the table it
  is given. When the task supplies a separate test table, exploration should see only
  the training part.
- **One metric.** The framing locks one comparison metric, which is right for choosing,
  but the paper shows one-metric selection drifts into one-metric reporting. skore
  reports carry several metrics; the audit should read them, not just the comparison
  metric.
- **One run of a stochastic model.** Cross-validation gives variation across folds, not
  across seeds; no step re-runs a stochastic learner with other seeds.
- **Messy formatting and imbalance** depend on the explore step noticing. skrub's table
  report shows them; nothing makes the agent act on them.
- **The audit is the agent marking its own work.** The paper's evidence is that the
  failures are invisible to the system that made them, even with a dedicated checker.
  An audit written by the same agent, in the same session, is weaker than the paper's
  independent judge.

### Upshots: changes worth making

1. **Add an independent leakage review after the audit.** A second agent, ideally on a
   different model, reads the pipeline code and the journal with the paper's
   checklist (its fifteen modes plus target leakage and features unavailable at
   prediction time), cites lines, and gives a severity, as the paper's two-stage judge
   does. Run it in a fresh session so it has not seen the build. This is the paper's
   method, applied to our own work rather than to benchmarks.
2. **Add a "known at prediction time?" column to the framing table.** One row per
   feature, filled before any model is built and approved by the person. It targets the
   two traps no agent passed.
3. **Make exploration test-blind.** When there is a separate test table, the explore
   step reads only training data, and the journal says so.
4. **Report more than the comparison metric.** The evaluation stays decided by one
   locked metric, but the audit lists the others skore already computes, with a sentence
   on any that disagree.
5. **Repeat stochastic learners with three seeds** before calling a winner, and record
   the spread in MLflow.
6. **Plant traps of our own.** The paper's six tests are datasets with a known right
   answer. A few such fixtures in `ds/tests/` (an imbalanced target, a leaked column, a
   spurious feature) would test the harness and the model behind it the way the smoke
   tests test the code. The penguins example passes all of them trivially; it is too
   clean to show anything.
7. **Treat a surprisingly good score as a finding.** The paper's clearest result is that
   leakage raises scores. A model that beats the baseline by far more than expected goes
   to the leakage review before anything else.
8. **Keep the human at the formulation step.** The paper's gap to experts is in problem
   formulation, objectives and validation design, not in code. That is where the
   workflow already asks a person to approve, and the review should spend its time there
   rather than on the code.

### Now in the workflow

All eight changes are in `ds/AGENTS.md` ("Guarding against silent failures"):

| Change | Where |
|---|---|
| 1. Independent leakage review | `.agents/skills/leakage-review/SKILL.md`: the paper's failure modes, applicability first, quoted lines, severity 1–3, run in a fresh session on another model |
| 2. Known at prediction time | a `## Feature availability` table in the journal, approved before the first model |
| 3. Test-blind exploration | rule in `ds/AGENTS.md` |
| 4. More than one metric | the audit lists every metric skore logged |
| 5. Three seeds | rule in `ds/AGENTS.md`, each seed an MLflow run |
| 6. Planted traps | `python -m ds_checks.traps` writes four trap datasets (imbalance, a column recorded after the outcome, a spurious ID, messy formatting) with the expected treatment |
| 7. Suspicious scores | `python -m ds_checks.leakage_scan` lists columns that predict the target almost alone, and test rows also in train; a surprisingly good score goes to the review |
| 8. People on the formulation | rule in `ds/AGENTS.md` |

The scan and the traps are tested in `ds/tests/test_ds_checks.py`; on the penguins data
the scan lists nothing.

### What the paper does not settle for us

Its agents are autonomous and unguided; ours is led by a person through a plan and a
step-by-step harness, which is the paper's own recommendation ("reason more explicitly
about methodological validity throughout the pipeline"). The paper measures
benchmark tasks with an 80:20 split handed to the agent; it does not measure a guided
harness like skore's, so how much of its 49.9% the harness removes is untested. The
taxonomy is tabular-only, and the judge is itself an LLM with κ around 0.6–0.7, good
enough for rates across many pipelines but not a proof about any one of them.
