"""The smallest useful Dagster project: the penguins data, a check on it, and two results.

Dagster records what depends on what, so a change to the table marks the plots and
the summary table as out of date, and one command rebuilds only what is needed.

    scripts/dagster asset materialize --select '*' -f orchestration/definitions.py

Outputs go to gallery/dagster/, or to the folder named by PENGUINS_DAGSTER_OUT.
"""

import os
from pathlib import Path

import dagster as dg
import polars as pl

from penguins_demo import PROJECT_ROOT, plots, tables
from penguins_demo.data import export_penguins, incomplete_rows


def _out_dir() -> Path:
    return Path(os.environ.get("PENGUINS_DAGSTER_OUT", PROJECT_ROOT / "gallery" / "dagster"))


@dg.asset(description="The Palmer penguins measurements, one row per bird.")
def penguins_table(context: dg.AssetExecutionContext) -> pl.DataFrame:
    path = export_penguins(_out_dir() / "penguins.parquet")
    frame = pl.read_parquet(path)
    context.add_output_metadata({"rows": frame.height, "columns": frame.width, "path": str(path)})
    return frame


@dg.asset_check(asset=penguins_table, description="The table has the birds and species expected.")
def penguins_table_is_complete(penguins_table: pl.DataFrame) -> dg.AssetCheckResult:
    species = penguins_table["species"].n_unique()
    incomplete = incomplete_rows(penguins_table)
    return dg.AssetCheckResult(
        passed=penguins_table.height == 344 and species == 3 and incomplete <= 11,
        metadata={"rows": penguins_table.height, "species": species, "incomplete": incomplete},
    )


@dg.asset(description="Bill and flipper plots by species, as PNG files.")
def data_plots(penguins_table: pl.DataFrame) -> dg.MaterializeResult:
    out = _out_dir()
    bill = plots.save_png(plots.bill_scatter(penguins_table), out / "bill_scatter.png")
    flipper = plots.save_png(plots.flipper_distribution(penguins_table), out / "flipper.png")
    return dg.MaterializeResult(metadata={"bill": str(bill), "flipper": str(flipper)})


@dg.asset(description="Count and average measurements for each species, as an HTML table.")
def species_summary(penguins_table: pl.DataFrame) -> dg.MaterializeResult:
    path = tables.save_html(tables.species_summary(penguins_table), _out_dir() / "summary.html")
    return dg.MaterializeResult(metadata={"path": str(path)})


defs = dg.Definitions(
    assets=[penguins_table, data_plots, species_summary],
    asset_checks=[penguins_table_is_complete],
)
