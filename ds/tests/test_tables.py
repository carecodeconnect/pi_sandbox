from pathlib import Path

from penguins_demo.data import load_penguins
from penguins_demo.tables import save_html, species_summary


def test_species_summary_html(tmp_path: Path) -> None:
    path = save_html(species_summary(load_penguins()), tmp_path / "species_summary.html")
    html = path.read_text(encoding="utf-8")
    for species in ("Adelie", "Chinstrap", "Gentoo"):
        assert species in html
    header_cells = html.count('scope="col"')
    assert 0 < header_cells <= 6
    assert "Body mass (g)" in html


def test_model_comparison_table(scores, tmp_path: Path) -> None:
    from penguins_demo.tables import model_comparison

    html = save_html(model_comparison(scores), tmp_path / "model_comparison.html").read_text()
    assert html.index("Logistic regression") < html.index("Gradient boosting")
    assert "0.988 ± 0.007" in html
    assert "0.980 ± 0.014" in html
    assert html.count('scope="col"') <= 6
