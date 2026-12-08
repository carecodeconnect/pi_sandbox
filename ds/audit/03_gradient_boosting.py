# %% [markdown]
# # Audit — 03_gradient_boosting: histogram gradient boosting against logistic regression
#
# Read-only review of the stored report: checks and metrics for this
# experiment.

# %%
import os

import skore

# %% [markdown]
# ## Open the project

# %%
project = skore.Project(
    name="penguins",
    mode="mlflow",
    tracking_uri=os.environ.get("MLFLOW_TRACKING_URI", "http://127.0.0.1:5000"),
)
project

# %% [markdown]
# ## List the available reports

# %%
summary = project.summarize()
summary

# %% [markdown]
# ## Load the report

# %%
REPORT_ID = "7aae5538dec34d86adfc5913407ad4e2"

report = project.get(REPORT_ID)
report

# %% [markdown]
# ## Persisted report
#
# [View run](http://127.0.0.1:5000/#/experiments/3/runs/7aae5538dec34d86adfc5913407ad4e2) · mlflow · run: 7aae5538dec34d86adfc5913407ad4e2

# %% [markdown]
# ## Checks summary
#
# Automated checks for this report: issues and tips that affect how
# to read the metrics below.

# %%
checks = report.checks.summarize()
checks

# %% [markdown]
# ## Metrics summary
#
# Headline scores for this experiment (task-appropriate defaults;
# cross-validation reports include mean ± std across folds).

# %%
metrics = report.metrics.summarize().frame(verbose_name=True, flat_index=False)
metrics

# %% [markdown]
# ## Core audit complete
#
# Checks and metrics above are the first pass. Further views stay
# read-only on this same report.

# %% [markdown]
# ## Confusion matrix
#
# Which species are mistaken for which, summed over the five held-out folds.

# %%
report.metrics.confusion_matrix()
