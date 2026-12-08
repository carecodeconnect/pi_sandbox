from pathlib import Path

from penguins_demo import render as render_module
from penguins_demo.explain import EXPLAINERS


def test_render_writes_everything_and_indexes_it(scores, tmp_path: Path, monkeypatch) -> None:
    monkeypatch.setattr(render_module, "collect_scores", lambda: scores)
    written = render_module.render(tmp_path / "out")
    names = [path.name for path in written]
    assert names[-1] == "index.html"
    assert sum(name.endswith(".png") for name in names) == 3
    assert sum(name.endswith(".html") for name in names) == 3
    index = written[-1].read_text(encoding="utf-8")
    for path in written[:-1]:
        assert path.stat().st_size > 0
        assert f'href="{path.name}"' in index
    for title, why in EXPLAINERS.values():
        assert title in index
        assert why in index
        assert why.count(". ") >= 1, "each explainer says what it is and why"
