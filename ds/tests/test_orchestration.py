"""The Dagster project runs end to end and has telemetry off.

Dagster is in its own dependency group, so these tests are skipped unless it is
installed: `uv run --group orchestrate pytest tests/test_orchestration.py`.
"""

import importlib.util
import sys
from pathlib import Path

import pytest

dg = pytest.importorskip("dagster")
ROOT = Path(__file__).resolve().parents[1]


def _definitions():
    spec = importlib.util.spec_from_file_location(
        "penguins_orchestration", ROOT / "orchestration" / "definitions.py"
    )
    assert spec and spec.loader
    module = importlib.util.module_from_spec(spec)
    sys.modules[spec.name] = module
    spec.loader.exec_module(module)
    return module


def test_assets_materialize_and_the_check_passes(tmp_path: Path, monkeypatch) -> None:
    monkeypatch.setenv("PENGUINS_DAGSTER_OUT", str(tmp_path))
    module = _definitions()
    result = dg.materialize(
        [
            module.penguins_table,
            module.data_plots,
            module.species_summary,
            module.penguins_table_is_complete,
        ]
    )
    assert result.success
    checks = result.get_asset_check_evaluations()
    assert [check.passed for check in checks] == [True]
    for name in ("penguins.parquet", "bill_scatter.png", "flipper.png", "summary.html"):
        assert (tmp_path / name).stat().st_size > 0


def test_telemetry_is_off_in_this_workspace(monkeypatch) -> None:
    monkeypatch.setenv("DAGSTER_HOME", str(ROOT / "dagster_home"))
    with dg.DagsterInstance.get() as instance:
        assert instance.telemetry_enabled is False
