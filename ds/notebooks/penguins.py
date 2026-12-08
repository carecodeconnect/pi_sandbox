import marimo

__generated_with = "0.26.1"
app = marimo.App(width="medium")


@app.cell
def imports():
    import marimo as mo

    from penguins_demo import plots, tables
    from penguins_demo.data import incomplete_rows, load_penguins
    from penguins_demo.explain import EXPLAINERS
    from penguins_demo.results import collect_scores, tracking_uri

    return (
        EXPLAINERS,
        collect_scores,
        incomplete_rows,
        load_penguins,
        mo,
        plots,
        tables,
        tracking_uri,
    )


@app.cell(hide_code=True)
def title(mo):
    mo.md("""
    # Palmer penguins

    A small end-to-end test of the data science workflow: load the data, look at it,
    compare three models, and read the results here. The plots and tables come from
    the `penguins_demo` package; the model scores come from the reports stored in MLflow.
    """)


@app.cell
def data(incomplete_rows, load_penguins, mo):
    frame = load_penguins()
    mo.md(
        f"**{frame.height} penguins**, {frame.width} columns, "
        f"{incomplete_rows(frame)} rows with a missing value."
    )
    return (frame,)


@app.cell(hide_code=True)
def about_summary_table(EXPLAINERS, mo):
    mo.md(f"### {EXPLAINERS['summary_table'][0]}\n\n{EXPLAINERS['summary_table'][1]}")


@app.cell
def summary_table(frame, tables):
    tables.species_summary(frame)


@app.cell(hide_code=True)
def about_bill_plot(EXPLAINERS, mo):
    mo.md(f"### {EXPLAINERS['bill_plot'][0]}\n\n{EXPLAINERS['bill_plot'][1]}")


@app.cell
def bill_plot(frame, plots):
    plots.bill_scatter(frame)


@app.cell(hide_code=True)
def about_flipper_plot(EXPLAINERS, mo):
    mo.md(f"### {EXPLAINERS['flipper_plot'][0]}\n\n{EXPLAINERS['flipper_plot'][1]}")


@app.cell
def flipper_plot(frame, plots):
    plots.flipper_distribution(frame)


@app.cell(hide_code=True)
def models_heading(mo, tracking_uri):
    mo.md(
        f"""
        ## Model comparison

        Predicting `species`, scored on macro F1 over 5 shuffled folds. Each model's
        report is stored in MLflow at `{tracking_uri()}`, experiment `penguins`.
        """
    )


@app.cell
def scores(collect_scores):
    scores = collect_scores()
    scores
    return (scores,)


@app.cell(hide_code=True)
def about_comparison_table(EXPLAINERS, mo):
    mo.md(f"### {EXPLAINERS['comparison_table'][0]}\n\n{EXPLAINERS['comparison_table'][1]}")


@app.cell
def comparison_table(scores, tables):
    tables.model_comparison(scores)


@app.cell(hide_code=True)
def about_comparison_plot(EXPLAINERS, mo):
    mo.md(f"### {EXPLAINERS['comparison_plot'][0]}\n\n{EXPLAINERS['comparison_plot'][1]}")


@app.cell
def comparison_plot(plots, scores):
    plots.model_comparison(scores)


if __name__ == "__main__":
    app.run()
