from pathlib import Path

from penguins_demo.data import COLUMNS, export_penguins, incomplete_rows, load_penguins


def test_load_penguins(tmp_path: Path) -> None:
    path = export_penguins(tmp_path / "penguins.parquet")
    frame = load_penguins(path)
    assert frame.height == 344
    assert frame.columns == COLUMNS
    assert incomplete_rows(frame) == 11
    assert sorted(frame["species"].unique().to_list()) == ["Adelie", "Chinstrap", "Gentoo"]
