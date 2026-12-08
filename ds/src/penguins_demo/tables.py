"""Great Tables tables for the penguins demo."""

from pathlib import Path

import polars as pl
from great_tables import GT

from penguins_demo.data import MEASUREMENTS, incomplete_rows


def species_summary(frame: pl.DataFrame) -> GT:
    """Count and mean measurements for each species."""
    summary = (
        frame.group_by("species")
        .agg(pl.len().alias("count"), *[pl.col(c).mean() for c in MEASUREMENTS])
        .sort("species")
    )
    return (
        GT(summary, rowname_col="species")
        .tab_header(
            title="Palmer penguins by species",
            subtitle=f"{frame.height} birds, {incomplete_rows(frame)} with a missing value",
        )
        .tab_stubhead(label="Species")
        .tab_spanner(label="Mean", columns=MEASUREMENTS)
        .cols_label(
            count="Birds",
            bill_length_mm="Bill length (mm)",
            bill_depth_mm="Bill depth (mm)",
            flipper_length_mm="Flipper length (mm)",
            body_mass_g="Body mass (g)",
        )
        .fmt_number(columns=["bill_length_mm", "bill_depth_mm", "flipper_length_mm"], decimals=1)
        .fmt_number(columns="body_mass_g", decimals=0)
        .tab_source_note("Means ignore missing measurements.")
    )


def model_comparison(scores: pl.DataFrame) -> GT:
    """Macro F1 and accuracy of each model, best first."""
    ranked = scores.sort("macro_f1", descending=True)
    table = pl.DataFrame(
        {
            "model": ranked["model"],
            "macro_f1": _mean_and_spread(ranked, "macro_f1"),
            "accuracy": _mean_and_spread(ranked, "accuracy"),
        }
    )
    return (
        GT(table, rowname_col="model")
        .tab_header(
            title="Model comparison on penguin species",
            subtitle="Mean ± standard deviation over 5 cross-validation folds",
        )
        .tab_stubhead(label="Model")
        .cols_label(macro_f1="Macro F1", accuracy="Accuracy")
        .cols_align(align="right", columns=["macro_f1", "accuracy"])
        .tab_source_note("Macro F1 is the comparison metric. Higher is better; 1 is perfect.")
    )


def _mean_and_spread(scores: pl.DataFrame, name: str) -> list[str]:
    """Format each mean and standard deviation to three decimals, as "0.980 ± 0.014"."""
    pairs = zip(scores[name], scores[f"{name}_std"], strict=True)
    return [f"{mean:.3f} ± {std:.3f}" for mean, std in pairs]


def save_html(table: GT, path: Path) -> Path:
    """Write a table as a standalone HTML page and return its path."""
    path.parent.mkdir(parents=True, exist_ok=True)
    body = table.as_raw_html()
    path.write_text(
        '<!doctype html><html lang="en"><head><meta charset="utf-8">'
        '<meta name="viewport" content="width=device-width, initial-scale=1">'
        f"<title>{path.stem}</title></head>"
        f'<body style="margin:8px"><div style="overflow-x:auto">{body}</div></body></html>',
        encoding="utf-8",
    )
    return path
