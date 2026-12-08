"""Palmer penguins demo: data, plots and tables for the ds workflow test."""

import os
from pathlib import Path

# MLflow sends usage telemetry unless this is set; DO_NOT_TRACK=1 is not enough.
os.environ.setdefault("MLFLOW_DISABLE_TELEMETRY", "true")

PROJECT_ROOT = Path(__file__).resolve().parents[2]
DATA_PATH = PROJECT_ROOT / "data" / "penguins.parquet"
