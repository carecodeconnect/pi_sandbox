# Spec Delta

## Purpose

A reference analysis in the `ds` workspace that runs the whole data science workflow
on a small public dataset, so the workflow and the viewing of its results on a phone
can be tested without private data or a GPU.

## ADDED Requirements

### Requirement: Dataset is loaded without network access
The demo SHALL load the Palmer penguins dataset from a copy already on the machine
and SHALL NOT fetch data from the network at run time.

#### Scenario: Load with the network disabled
- **WHEN** the demo runs with no network access
- **THEN** it loads 344 rows with the species, island, sex and four measurement columns

#### Scenario: Missing values are reported
- **WHEN** the dataset is loaded
- **THEN** the number of rows with missing values is shown, and how they are handled is stated

### Requirement: Plots use one grey theme
The demo SHALL produce at least three plots, each using the grey theme, each with a
title, axis labels with units, and a legend where colour encodes a variable.

#### Scenario: Plots are rendered
- **WHEN** the demo is rendered
- **THEN** a species scatter plot, a distribution plot and a model comparison plot exist as image files

### Requirement: Tables are formatted for reading
The demo SHALL produce a summary table by species and a model comparison table, each
with a title, labelled columns with units, and numbers rounded consistently.

#### Scenario: Tables are rendered
- **WHEN** the demo is rendered
- **THEN** both tables exist as standalone HTML files that open without the notebook

### Requirement: Model comparison is validated and logged
The demo SHALL compare a logistic regression baseline with a gradient boosting model
for predicting species, using 5-fold cross-validation shuffled with a fixed seed,
and SHALL report macro F1 and accuracy for each, with a majority-class floor.

#### Scenario: Runs are logged
- **WHEN** the comparison runs
- **THEN** one evaluation report per model is stored in the local MLflow server under the `penguins` experiment with its parameters and metrics

#### Scenario: Results are repeatable
- **WHEN** the comparison is run twice with the same seed
- **THEN** the reported metrics are identical

### Requirement: Pipeline building leaves a record at each stage
The demo SHALL build its pipeline in the stages framing, data exploration, pipeline
definition, smoke test, evaluation and audit, and each stage SHALL leave a readable
record on the machine. No report SHALL be sent to a remote service.

#### Scenario: Stage records exist
- **WHEN** the pipeline has been built
- **THEN** there is a framing record, a data report, an experiment script per model, a passing smoke test, an evaluation report per model and an audit per report

#### Scenario: Evaluation before framing is refused
- **WHEN** evaluation is requested before the target, metric, baseline and folds are recorded
- **THEN** no evaluation runs until the framing is recorded

### Requirement: Quality checks pass
The demo's code SHALL pass lint, format, type and unit test checks with one command.

#### Scenario: Checks on a clean tree
- **WHEN** the check command is run
- **THEN** lint, format check, type check and tests all pass and the command exits with status 0

### Requirement: Clean-environment render
The demo SHALL be buildable as a container image that, from the lock file alone and
with no network access at run time, runs the quality checks and writes every plot and
table to a report folder with an index page.

#### Scenario: Container render
- **WHEN** the container is run with no network and an empty output folder
- **THEN** the checks pass and the folder contains the index page, all plots and all tables

#### Scenario: A failing check stops the render
- **WHEN** a quality check fails inside the container
- **THEN** the container exits with a non-zero status and writes no index page

### Requirement: Results are viewable on the phone in T3 Code
Every plot and table SHALL be viewable in T3 Code on a phone by at least one route,
and all servers involved SHALL listen on localhost only.

#### Scenario: Phone viewing check
- **WHEN** the user opens the results in T3 Code on the phone
- **THEN** every plot and table can be read, and the routes that worked and failed are recorded in docs/18

#### Scenario: No network exposure
- **WHEN** the notebook, MLflow or report server is running
- **THEN** none of them listens on a non-loopback address
