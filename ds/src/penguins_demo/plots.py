"""plotnine figures for the penguins demo. Every figure uses the grey theme."""

from pathlib import Path

import polars as pl
from plotnine import (
    aes,
    coord_flip,
    geom_boxplot,
    geom_density,
    geom_point,
    geom_pointrange,
    geom_text,
    ggplot,
    labs,
    scale_x_discrete,
    scale_y_continuous,
    theme,
    theme_grey,
)

FIGURE_SIZE = (6, 4.5)


def _grey() -> theme:
    """The one theme for all figures: grey, legend below so it fits a phone screen."""
    return theme_grey(base_size=11) + theme(figure_size=FIGURE_SIZE, legend_position="bottom")


def bill_scatter(frame: pl.DataFrame) -> ggplot:
    """Bill length against bill depth, coloured by species."""
    data = frame.drop_nulls(["bill_length_mm", "bill_depth_mm"])
    return (
        ggplot(data, aes("bill_length_mm", "bill_depth_mm", color="species"))
        + geom_point(alpha=0.8, size=2)
        + labs(
            title="Bill shape separates the three species",
            x="Bill length (mm)",
            y="Bill depth (mm)",
            color="Species",
        )
        + _grey()
    )


def flipper_distribution(frame: pl.DataFrame) -> ggplot:
    """Distribution of flipper length for each species."""
    data = frame.drop_nulls(["flipper_length_mm"])
    return (
        ggplot(data, aes("flipper_length_mm", fill="species"))
        + geom_density(alpha=0.6)
        + labs(
            title="Gentoo penguins have the longest flippers",
            x="Flipper length (mm)",
            y="Density",
            fill="Species",
        )
        + _grey()
    )


def body_mass_by_species(frame: pl.DataFrame) -> ggplot:
    """Body mass in grams for each species, as a box plot."""
    data = frame.drop_nulls(["body_mass_g"])
    return (
        ggplot(data, aes("species", "body_mass_g", fill="species"))
        + geom_boxplot(alpha=0.6)
        + labs(
            title="Gentoo penguins are the heaviest",
            x="Species",
            y="Body mass (g)",
            fill="Species",
        )
        + _grey()
    )


def model_comparison(scores: pl.DataFrame) -> ggplot:
    """Macro F1 of each model: mean over the folds, with one standard deviation either side."""
    data = scores.with_columns(
        low=pl.col("macro_f1") - pl.col("macro_f1_std"),
        high=pl.col("macro_f1") + pl.col("macro_f1_std"),
    ).with_columns(label=pl.Series([f"{value:.3f}" for value in scores["macro_f1"]]))
    order = data.sort("macro_f1")["model"].to_list()
    return (
        ggplot(data, aes("model", "macro_f1"))
        + geom_pointrange(aes(ymin="low", ymax="high"), size=0.8)
        + geom_text(aes(label="label"), nudge_x=0.3, size=10)
        + scale_y_continuous(limits=(0, 1.05), breaks=[0, 0.25, 0.5, 0.75, 1])
        + coord_flip()
        + labs(
            title="Logistic regression and gradient boosting score alike",
            x="",
            y="Macro F1 (mean over 5 folds, ± 1 standard deviation)",
        )
        + _grey()
        + theme(figure_size=(FIGURE_SIZE[0], 3))
        + scale_x_discrete(limits=order)
    )


def save_png(plot: ggplot, path: Path, dpi: int = 150) -> Path:
    """Save a figure as a PNG and return its path."""
    path.parent.mkdir(parents=True, exist_ok=True)
    plot.save(path, dpi=dpi, verbose=False)
    return path
