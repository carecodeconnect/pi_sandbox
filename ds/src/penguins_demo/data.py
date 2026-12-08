"""Load the Palmer penguins dataset. The source copy ships inside plotnine: no download."""

from pathlib import Path

import polars as pl

from penguins_demo import DATA_PATH

MEASUREMENTS = ["bill_length_mm", "bill_depth_mm", "flipper_length_mm", "body_mass_g"]
COLUMNS = ["species", "island", *MEASUREMENTS, "sex", "year"]


def export_penguins(path: Path = DATA_PATH) -> Path:
    """Write plotnine's bundled penguins table to a parquet file and return its path."""
    from plotnine.data import penguins

    frame = pl.from_pandas(penguins).with_columns(
        pl.col("species", "island", "sex").cast(pl.String)
    )
    path.parent.mkdir(parents=True, exist_ok=True)
    frame.select(COLUMNS).write_parquet(path)
    return path


def load_penguins(path: Path = DATA_PATH) -> pl.DataFrame:
    """Read the local penguins table, exporting it first if it is not there yet."""
    if not path.exists():
        export_penguins(path)
    return pl.read_parquet(path)


def incomplete_rows(frame: pl.DataFrame) -> int:
    """Number of rows with at least one missing value."""
    return frame.filter(pl.any_horizontal(pl.all().is_null())).height


TARGET_COL = "species"


def load_raw(data_dir: str | Path) -> pl.DataFrame:
    """Read the penguins table from a data directory."""
    return pl.read_parquet(Path(data_dir) / "penguins.parquet")
