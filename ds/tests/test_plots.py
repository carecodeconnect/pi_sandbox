from pathlib import Path

import pytest
from plotnine import ggplot, theme_grey

from penguins_demo.data import load_penguins
from penguins_demo.plots import bill_scatter, body_mass_by_species, flipper_distribution, save_png


@pytest.mark.parametrize("make", [bill_scatter, flipper_distribution, body_mass_by_species])
def test_plot_saves_png_with_grey_theme(make, tmp_path: Path) -> None:
    plot = make(load_penguins())
    assert isinstance(plot, ggplot)
    assert isinstance(plot.theme, theme_grey)
    path = save_png(plot, tmp_path / f"{make.__name__}.png")
    assert path.stat().st_size > 10_000
    assert path.read_bytes().startswith(b"\x89PNG")


def test_model_comparison_plot(scores, tmp_path: Path) -> None:
    from penguins_demo.plots import model_comparison

    plot = model_comparison(scores)
    assert isinstance(plot.theme, theme_grey)
    path = save_png(plot, tmp_path / "model_comparison.png")
    assert path.stat().st_size > 5_000
