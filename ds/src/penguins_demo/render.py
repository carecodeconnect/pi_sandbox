"""Write every plot and table of the demo to a folder, with an index page.

    python -m penguins_demo.render OUT_DIR

Reads the stored evaluation reports, so the experiments must have run first.
Two pages come out: `index.html`, which links to each plot and table file, and
`report.html`, one file with everything embedded, to show in a thread or send.
"""

import base64
import sys
from pathlib import Path

from great_tables import GT

from penguins_demo import plots, tables
from penguins_demo.data import load_penguins
from penguins_demo.explain import EXPLAINERS
from penguins_demo.results import collect_scores

PAGE = """<!doctype html>
<html lang="en">
<head>
<meta charset="utf-8">
<meta name="viewport" content="width=device-width, initial-scale=1">
<title>Palmer penguins: plots and tables</title>
<style>
  body {{ font-family: system-ui, sans-serif; margin: 0 auto; max-width: 720px; padding: 12px;
         line-height: 1.4; color: #222; background: #fff; }}
  h1 {{ font-size: 1.4rem; }} h2 {{ font-size: 1.1rem; margin-top: 2rem; }}
  img {{ max-width: 100%; height: auto; }}
  .table {{ overflow-x: auto; }}
  .why {{ color: #444; margin: 0 0 12px; }}
  li {{ margin: 4px 0; }}
</style>
</head>
<body>
<h1>Palmer penguins: plots and tables</h1>
<p>{summary}</p>
<ul>
{links}
</ul>
{sections}
</body>
</html>
"""


def render(out_dir: Path) -> list[Path]:
    """Write the figures, tables, single-file report and index. Returns the files, index last."""
    out_dir.mkdir(parents=True, exist_ok=True)
    frame = load_penguins()
    scores = collect_scores()

    items = {
        "summary_table": tables.species_summary(frame),
        "bill_plot": plots.bill_scatter(frame),
        "flipper_plot": plots.flipper_distribution(frame),
        "comparison_table": tables.model_comparison(scores),
        "comparison_plot": plots.model_comparison(scores),
    }

    written: list[Path] = []
    links: list[str] = []
    sections: list[str] = []
    inline_sections: list[str] = []
    for key, item in items.items():
        title, why = EXPLAINERS[key]
        if isinstance(item, GT):
            path = tables.save_html(item, out_dir / f"{_slug(title)}.html")
            shown = f'<div class="table">{item.as_raw_html()}</div>'
        else:
            path = plots.save_png(item, out_dir / f"{_slug(title)}.png")
            shown = f'<img src="{path.name}" alt="{title}">'
            embedded = base64.b64encode(path.read_bytes()).decode("ascii")
            shown_inline = f'<img src="data:image/png;base64,{embedded}" alt="{title}">'
        written.append(path)
        links.append(f'<li><a href="{path.name}">{title}</a></li>')
        heading = f'<h2>{title}</h2>\n<p class="why">{why}</p>\n'
        sections.append(heading + shown)
        inline_sections.append(heading + (shown if isinstance(item, GT) else shown_inline))

    best = scores.sort("macro_f1", descending=True).row(0, named=True)
    summary = (
        f"{frame.height} penguins, three species. Best model: {best['model']}, "
        f"macro F1 {best['macro_f1']:.3f} ± {best['macro_f1_std']:.3f} over 5 folds."
    )
    report = out_dir / "report.html"
    report.write_text(
        PAGE.format(summary=summary, links="", sections="\n".join(inline_sections)),
        encoding="utf-8",
    )
    written.append(report)
    links.append('<li><a href="report.html">Everything in one file</a></li>')
    index = out_dir / "index.html"
    index.write_text(
        PAGE.format(summary=summary, links="\n".join(links), sections="\n".join(sections)),
        encoding="utf-8",
    )
    written.append(index)
    return written


def _slug(title: str) -> str:
    kept = "".join(ch if ch.isalnum() else "_" for ch in title.lower())
    return "_".join(part for part in kept.split("_") if part)


if __name__ == "__main__":
    if len(sys.argv) != 2:
        sys.exit("usage: python -m penguins_demo.render OUT_DIR")
    for written_path in render(Path(sys.argv[1])):
        print(written_path)
