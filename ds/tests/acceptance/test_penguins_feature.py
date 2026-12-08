"""Steps for penguins.feature: each plain-language line is tied to a check here."""

from pathlib import Path

import pytest
from pytest_bdd import given, parsers, scenarios, then

from penguins_demo import render as render_module
from penguins_demo.data import incomplete_rows, load_penguins
from penguins_demo.explain import EXPLAINERS
from penguins_demo.htmlrules import problems

scenarios("penguins.feature")


@given("the penguin measurements are loaded", target_fixture="frame")
def frame():
    return load_penguins()


@then(parsers.parse("there are {count:d} penguins"))
def penguin_count(frame, count):
    assert frame.height == count


@then(parsers.parse("there are {count:d} species"))
def species_count(frame, count):
    assert frame["species"].n_unique() == count


@then(parsers.parse("{count:d} penguins have a missing value"))
def missing_count(frame, count):
    assert incomplete_rows(frame) == count


@given("the three models have been scored", target_fixture="model_scores")
def model_scores(scores):
    return scores


@pytest.fixture
def report(scores, tmp_path: Path, monkeypatch) -> Path:
    monkeypatch.setattr(render_module, "collect_scores", lambda: scores)
    out = tmp_path / "report"
    render_module.render(out)
    return out


@given("the report has been produced", target_fixture="pages")
def pages(report):
    return report


@then(parsers.parse("it contains {plots:d} plots and {tables:d} tables"))
def plot_and_table_count(pages, plots, tables):
    assert len(list(pages.glob("*.png"))) == plots
    table_pages = [p for p in pages.glob("*.html") if p.name not in ("index.html", "report.html")]
    assert len(table_pages) == tables


@then("each plot and table has an explanation of at least two sentences")
def explanations(pages):
    index = (pages / "index.html").read_text(encoding="utf-8")
    for _title, why in EXPLAINERS.values():
        assert why in index
        assert why.count(". ") >= 1


@then("every page fits a phone screen")
def fits_phone(pages):
    for page in pages.glob("*.html"):
        assert 'name="viewport"' in page.read_text(encoding="utf-8"), page.name


@then("no page loads anything from the internet")
def nothing_fetched(pages):
    for page in pages.glob("*.html"):
        assert problems(page.read_text(encoding="utf-8")) == [], page.name


@then("the single-file report needs no other file")
def single_file(pages):
    report_page = (pages / "report.html").read_text(encoding="utf-8")
    assert problems(report_page, single_file=True) == []


@then(parsers.parse('"{better}" scores higher than "{worse}"'))
def scores_higher(model_scores, better, worse):
    by_model = dict(zip(model_scores["model"], model_scores["macro_f1"], strict=True))
    assert by_model[better] > by_model[worse]


@then("the best model is listed first in the comparison table")
def best_first(model_scores):
    from penguins_demo.tables import model_comparison

    best = model_scores.sort("macro_f1", descending=True)["model"][0]
    html = model_comparison(model_scores).as_raw_html()
    others = [m for m in model_scores["model"] if m != best]
    assert all(html.index(best) < html.index(other) for other in others)
