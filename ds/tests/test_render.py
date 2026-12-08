from pathlib import Path

from penguins_demo import render as render_module
from penguins_demo.explain import EXPLAINERS
from penguins_demo.htmlrules import problems


def test_render_writes_everything_and_indexes_it(scores, tmp_path: Path, monkeypatch) -> None:
    monkeypatch.setattr(render_module, "collect_scores", lambda: scores)
    written = render_module.render(tmp_path / "out")
    names = [path.name for path in written]
    assert names[-1] == "index.html"
    assert sum(name.endswith(".png") for name in names) == 3
    assert sum(name.endswith(".html") for name in names) == 4
    index = written[-1].read_text(encoding="utf-8")
    for path in written[:-1]:
        assert path.stat().st_size > 0
        assert f'href="{path.name}"' in index
    for title, why in EXPLAINERS.values():
        assert title in index
        assert why in index
        assert why.count(". ") >= 1, "each explainer says what it is and why"


def test_pages_follow_the_html_rules(scores, tmp_path: Path, monkeypatch) -> None:
    monkeypatch.setattr(render_module, "collect_scores", lambda: scores)
    out = tmp_path / "out"
    render_module.render(out)
    for page in out.glob("*.html"):
        assert problems(page.read_text(encoding="utf-8")) == [], page.name
    report = (out / "report.html").read_text(encoding="utf-8")
    assert problems(report, single_file=True) == []
    assert report.count("data:image/png;base64,") == 3


def test_html_rules_catch_what_they_should() -> None:
    good = '<html><head><meta name="viewport" content="x"><title>t</title></head></html>'
    assert problems(good, single_file=True) == []
    assert problems("<html></html>") != []
    assert problems(good + "<script>1</script>") != []
    assert problems(good + '<img src="https://example.org/a.png">') != []
    assert problems(good + '<img src="a.png">') == []
    assert problems(good + '<img src="a.png">', single_file=True) != []
