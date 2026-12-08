# %% [markdown]
# # Experiment 03 — Histogram gradient boosting
#
# Histogram gradient boosting on the same features and folds as experiment 02.

# %%
import os

import skore

from penguins_demo import PROJECT_ROOT
from penguins_demo.pipeline import build_boosting_learner

# %% [markdown]
# ## Paths

# %%
DATA_DIR = PROJECT_ROOT / "data"
RESULTS = PROJECT_ROOT / "scratch" / "results" / "03_gradient_boosting"

# %% [markdown]
# ## Project
#
# Reports are stored in the local MLflow server, in the `penguins` experiment.

# %%
project = skore.Project(
    name="penguins",
    mode="mlflow",
    tracking_uri=os.environ.get("MLFLOW_TRACKING_URI", "http://127.0.0.1:5000"),
)

# %% [markdown]
# ## Method
#
# The unfitted learner: load the table, separate `species` from the features,
# then predict. Scored on macro F1 over 5 shuffled folds.

# %%
learner = build_boosting_learner(data_dir_preview=DATA_DIR)
learner.report(eval=False, open=False, overwrite=True, output_dir=RESULTS / "pipeline")
learner

# %% [markdown]
# ## Evaluate

# %%
report = skore.evaluate(
    learner,
    data={"data_dir": str(DATA_DIR)},
)
report.checks.summarize()

# %% [markdown]
# ## Persist

# %%
project.put("03_gradient_boosting", report)
report
