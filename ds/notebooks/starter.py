import marimo

__generated_with = "0.26.1"

app = marimo.App(width="medium")


@app.cell
def _():
    import marimo as mo
    import mlflow
    from sklearn.datasets import load_iris
    from sklearn.ensemble import RandomForestClassifier
    from sklearn.model_selection import train_test_split

    mlflow.set_tracking_uri("http://127.0.0.1:5000")
    mlflow.set_experiment("iris")
    return RandomForestClassifier, load_iris, mlflow, mo, train_test_split


@app.cell
def _(load_iris, train_test_split):
    data = load_iris(as_frame=True)
    X_train, X_test, y_train, y_test = train_test_split(
        data.data, data.target, test_size=0.25, random_state=0
    )
    data.frame.head()
    return X_test, X_train, y_test, y_train


@app.cell
def _(mo):
    n_estimators = mo.ui.slider(10, 300, step=10, value=100, label="n_estimators")
    max_depth = mo.ui.slider(1, 10, value=4, label="max_depth")
    mo.vstack([n_estimators, max_depth])
    return max_depth, n_estimators


@app.cell
def _(
    RandomForestClassifier, X_test, X_train, max_depth, mlflow, mo,
    n_estimators, y_test, y_train,
):
    with mlflow.start_run(run_name=f"rf-{n_estimators.value}-d{max_depth.value}") as run:
        mlflow.log_params({"n_estimators": n_estimators.value, "max_depth": max_depth.value})
        model = RandomForestClassifier(
            n_estimators=n_estimators.value, max_depth=max_depth.value, random_state=0
        ).fit(X_train, y_train)
        accuracy = model.score(X_test, y_test)
        mlflow.log_metric("accuracy", accuracy)
        mlflow.sklearn.log_model(model, name="model")
    mo.md(f"Test accuracy **{accuracy:.3f}**, MLflow run `{run.info.run_id}`")
    return


if __name__ == "__main__":
    app.run()
