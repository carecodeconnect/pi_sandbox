# 18 — Voice-led ML workflow

One workflow for ML training on the P53 with local models: speak the task,
agree a spec, let an agent build it with the ML skills, and look at the
plots and tables in marimo. It combines parts set up in other docs.

```
voice ──► T3 Code (phone) or Emacs agent-shell (laptop)
            └─► pi or OpenCode on Qwen3.6 (Qwen4 for hard tasks), or Claude Code on Claude
                  └─► OpenSpec: proposal → spec → tasks, reviewed before any code
                        └─► skills in ds/: skore-skills, marimo pair, MLflow
                              └─► marimo notebook (plots, tables) + MLflow UI (runs)
```

Status on 2026-12-08: the chain has been run end to end once, from Claude Code on
the CPU, on the Palmer penguins dataset (see [the test run](#test-run-palmer-penguins)).
It has not yet been run on a local model. On the phone, results shown in the thread
are readable; pages on `localhost` are not reachable, so `scripts/ds-share` publishes
them to the tailnet.

## The parts

| Layer | Tool | Set up in |
|---|---|---|
| Voice and remote control | T3 Code phone app | [docs/17](17-phone-access-t3code.md) |
| Desk front end | Emacs with agent-shell | [docs/15](15-emacs-agent-shell.md) |
| Reviewing changes | Magit in Emacs, or the T3 Code thread | [docs/15](15-emacs-agent-shell.md#git-magit) |
| Agent harness | pi (default), OpenCode, Claude Code | README, `install/opencode.sh` |
| Spec first | OpenSpec | `install/agent-tools.sh` |
| ML skills | skore-skills, marimo pair, MLflow | `install/marimo-mlflow.sh`, `ds/AGENTS.md` |
| Viewing results | marimo notebook, MLflow UI | `scripts/ds-serve` |
| Backup IDE | Positron | below |

## Start a session

On the P53:

```bash
scripts/tmux-run ds scripts/ds-serve     # MLflow on :5000, marimo on :2718, localhost only
install/t3-service.sh                    # T3 Code server as a service, Tailscale only
```

The `ds/` folder is its own T3 Code project (`t3 project add --title
"agentic-ds-workbench ds" ds`), so a thread started there picks up `ds/AGENTS.md`
and all the skills.

## Choosing the harness

All three run behind T3 Code and see the same skills and OpenSpec commands.
Pick one per thread in T3 Code's model picker.

| Harness | Models | Use for |
|---|---|---|
| pi | local, through Ollama | default; data that must stay on the machine |
| OpenCode | local, through Ollama (pick the entries marked "Ollama (local)") | a second local harness to compare |
| Claude Code | Claude, in Anthropic's cloud | hard tasks and speed, on data that may leave the machine |

Claude Code is the exception to the "data stays on this machine" rule in
`ds/AGENTS.md`: whatever it reads is sent to Anthropic. Don't point it at
private or patient-derived data. It doesn't use the GPU, so it can run
while a local model or a benchmark is busy.

Skills are installed for each harness: pi and OpenCode read
`.agents/skills/`, Claude Code reads `.claude/skills/`. Both are filled by
`install/agent-tools.sh` and `install/marimo-mlflow.sh`.

## Voice

- **Phone:** tap the microphone in the T3 Code composer. Android and iOS
  transcribe on the device by default, so no audio leaves the phone. The
  text lands in the draft; nothing reaches the agent until you send it.
- **Laptop, in T3 Code:** browser dictation needs HTTPS or `localhost`.
  The server here uses plain HTTP on the Tailscale address, so use the
  T3 Code desktop app, or serve it over Tailscale HTTPS
  (`t3 serve --tailscale-serve`, which needs Tailscale operator permission).
- **Laptop, in Emacs:** `SPC o v` starts recording and `SPC o v` again
  stops and inserts the text at point, through
  [whisper.el](https://github.com/natrys/whisper.el) and a local
  whisper.cpp model on the CPU. In an agent-shell buffer the text lands in
  the prompt for review; `RET` sends it. Set up with
  `./install/whisper-el.sh` then `./install/emacs-doom.sh`. See
  [docs/15](15-emacs-agent-shell.md#voice-dictate-with-whisperel).

Dictation mis-hears names such as "skore" and "marimo". Add them to the
dictionary under **Settings → Voice** in T3 Code.

## The loop

1. **Say what you want.** In a thread in the `ds` project, for example:
   "/openspec-propose predict churn from data/churn.csv, compare a
   gradient boosting model against a logistic baseline".
2. **Review the spec.** OpenSpec writes a proposal, spec and tasks under
   `openspec/changes/`. `openspec/config.yaml` tells the agent to restate
   a dictated request first and, for ML work, to name the target, metric,
   validation scheme and baseline. Correct it by voice until it is right.
3. **Build.** `/openspec-apply-change`. The agent follows `ds/AGENTS.md`:
   skore-skills for framing, exploring, building and evaluating the
   pipeline; the marimo notebook through marimo pair; every training run
   logged to MLflow.
4. **Look.** Open the marimo notebook for plots and tables and the MLflow
   UI for run comparison (see below).
5. **File it.** `/openspec-archive-change`.

Set T3 Code's **Runtime** to **Supervised** so commands and edits wait for
your approval.

## Seeing plots and tables

marimo and MLflow listen on `localhost` on the P53 only.

- **At the P53:** open `http://127.0.0.1:2718` (marimo) and
  `http://127.0.0.1:5000` (MLflow).
- **On the phone:** T3 Code lists local servers started from its terminal
  or by its agents and can stream them in its browser tab. Start
  `scripts/ds-serve` from the T3 Code terminal for it to appear. Not yet
  tested here.
- **From another laptop:** forward the ports over SSH:
  `ssh -L 2718:127.0.0.1:2718 -L 5000:127.0.0.1:5000 <p53-host>`.

The notebook runs without a token, so do not bind it to a network address.

## Superpowers as an alternative to OpenSpec

[Superpowers](https://github.com/obra/superpowers) (MIT) is a skills
framework with the same spec-then-plan-then-build idea. It supports pi:
`pi install git:github.com/obra/superpowers`. It is not installed here,
for three reasons: it injects its bootstrap prompt into every pi session,
which costs context on a 64k local model; its build phase leans on
subagents, which queue behind each other on one GPU; and running two spec
workflows at once confuses small models. Try it in place of OpenSpec, not
alongside it.

## Positron as backup

Positron is installed on the P53 (version 2025.09 on 2026-12-08, which predates
Posit Assistant and the Positron MCP server; update it to use those). Use it when you want its data viewer,
variable pane and plot history, or when the agent chain is misbehaving:

```bash
positron /path/to/agentic-ds-workbench/ds
```

It opens the same `ds/` project, uv environment and MLflow runs. marimo
notebooks open there as plain Python files or in the VS Code-style
notebook editor, not Positron's own. Whether Posit Assistant can use the
local Ollama models is untested.

## Telemetry

Everything in this workflow that reports usage to its vendor is switched off:

| Tool | Default | How it is switched off here |
|---|---|---|
| T3 Code | on | `scripts/t3-serve` sets `T3CODE_TELEMETRY_ENABLED=false` |
| OpenSpec | on | `install/agent-tools.sh` sets `telemetry.enabled false` |
| MLflow | on | `scripts/ds-serve` sets `MLFLOW_DISABLE_TELEMETRY=true` |
| Dagster | on | `ds/scripts/dagster` uses `ds/dagster_home/dagster.yaml`, which sets `telemetry: enabled: false` |

MLflow needs care. It sends usage telemetry unless `MLFLOW_DISABLE_TELEMETRY=true`
or `DO_NOT_TRACK=true` is set, and it ignores `DO_NOT_TRACK=1`, the value
`scripts/t3-serve` passes on to agents. `scripts/ds-serve` therefore exports both
variables, so the MLflow server and the marimo kernel have them. Code that talks to
MLflow outside that script must set the variable itself: `penguins_demo` does so on
import, and `ds/Dockerfile` sets it for the container. To check a running process:

```bash
tr '\0' '\n' < /proc/$(pgrep -f 'mlflow server' | head -1)/environ | grep -E 'TELEMETRY|DO_NOT_TRACK'
cd ds && uv run python -c "from mlflow.telemetry.utils import is_telemetry_disabled as d; print(d())"
```

The second command prints `False` in a bare shell: export the variable first, or
import the project package before MLflow.

This is separate from *monitoring* the models, which stays on the machine:
MLflow tracks the ML runs and skore stores its evaluation reports there; AgentsView
(`install/agent-tools.sh`) reads the agents' session files for tokens, tools and
errors, and agent traces go to MLflow (see [Agent traces](#agent-traces)).

## Test run: Palmer penguins

Run on 2026-12-08 from Claude Code, planned and tracked with OpenSpec
(`openspec/changes/penguins-workflow-test/`). Everything is in `ds/`.

| Step | Tool | Result |
|---|---|---|
| Data | polars, from the copy bundled with plotnine | `data/penguins.parquet`, 344 rows, 11 incomplete |
| Explore | skore skill `explore-ml-data`, skrub TableReport | `data_analysis/data_analysis.md` |
| Frame | `frame-ml-problem` | species, macro F1, 5 shuffled folds, in `journal/JOURNAL.md` |
| Build, smoke test | `build-ml-pipeline`, `smoke-test-ml-pipeline` | `src/penguins_demo/pipeline.py`, `tests/smoke/` |
| Evaluate | `evaluate-ml-pipeline`, reports stored in MLflow | majority class 0.204, logistic regression 0.988 ± 0.007, gradient boosting 0.980 ± 0.014 |
| Audit | `audit-ml-pipeline` | `audit/`, findings in each `journal/NN_*.md` |
| Plots and tables | plotnine `theme_grey`, Great Tables | `src/penguins_demo/plots.py`, `tables.py` |
| Checks | ruff, ty, pytest | `scripts/check` |
| Clean run | Docker, no network | `ds/Dockerfile`, output in `ds/gallery/penguins/` |
| Notebook | marimo through marimo pair | `notebooks/penguins.py` |

To repeat it:

```bash
scripts/tmux-run ds scripts/ds-serve notebooks/penguins.py   # MLflow and the notebook
cd ds && scripts/check                                       # lint, format, types, tests
docker build -t ds-penguins . && docker run --rm --network none \
  -v "$PWD/gallery/penguins:/out" ds-penguins                # clean run, writes the gallery
scripts/ds-share                                             # from the repo root: open them on the phone
```

What got in the way, with the fixes (also in `ds/AGENTS.md`):

- skore 0.29.1 from PyPI computes no metrics for skrub 0.12 learners. `ds/pyproject.toml`
  pins skore to the upstream commit that fixes it.
- The skore skills stop until workspace setup is recorded, and the setup skills are
  not in the packs `install/marimo-mlflow.sh` installs. Installed for this run with
  `uv run skore skills install setup-ml-project --agent claude-code`. The setup record
  is in `ds/.skore`, which is gitignored, so a fresh clone has to repeat it.
- `python -m skore_skills env init` wrote a duplicate table into `pyproject.toml`.
- The skills allow only a dummy as the named baseline when predicting labels, lock
  unstratified folds, and do not report macro F1 by default.
- The skills ask for approval before each design and each evaluation. One question
  covering all three models was enough.
- The skills' own data analysis uses seaborn and jupytext files, not plotnine and marimo.

### Viewing on the phone

Checked on 2026-12-08 in T3 Code on the phone:

| Route | What to open | Result |
|---|---|---|
| A. Live notebook and MLflow on `localhost` | `http://127.0.0.1:2718`, `http://127.0.0.1:5000` | did not load: the phone cannot reach the P53's localhost |
| B. Static gallery on `localhost` | `http://127.0.0.1:8765` | did not load, same reason |
| C. In the thread | the agent shows the plots and tables inline in its reply | works, readable |
| D. Over the tailnet | `scripts/ds-share`, then the `https://<machine>.<tailnet>.ts.net` addresses it prints; `:8765` opens the status page with links to the results | pages answer from the P53; phone check still to do |

Route C needs nothing: ask the agent to show the gallery. Route D publishes the three
pages to your own tailnet over HTTPS with `tailscale serve`; nothing is reachable from
the internet, and `scripts/ds-share off` stops it. The marimo notebook has no token,
so while sharing is on every device on your tailnet can run code in it.

Each plot and table carries two or three sentences saying what it shows and why it
is there (`src/penguins_demo/explain.py`), in the gallery and in the notebook.

## Design and acceptance, for people who do not read code

Two plain-text formats let someone review what is being built without opening the code.

**A diagram of how it fits together.** `docs/ds-workflow.mmd` is a Mermaid flow chart:
text in, picture out, so it is reviewed and versioned like any other file.

![The workflow, from a spoken request to a reviewed result](ds-workflow.svg)

Redraw it after an edit with
`scripts/mmdc-chrome -i docs/ds-workflow.mmd -o docs/ds-workflow.svg -b white`,
or in Emacs with `C-c C-c` in the `.mmd` file. The status page draws it too.

**Acceptance scenarios in plain words.** `ds/tests/acceptance/penguins.feature` says
what the work must do as Given / When / Then sentences (the Gherkin format that
Cucumber uses):

```gherkin
Scenario: A useful model must beat always guessing the commonest species
  Given the three models have been scored
  Then "Logistic regression" scores higher than "Majority class"
  And the best model is listed first in the comparison table
```

Each sentence is tied to a check in `test_penguins_feature.py` (pytest-bdd), so the
scenarios run with the other tests in `ds/scripts/check`. The status page lists
every scenario with its sentences and a tick or a cross.

How they fit the loop:

1. In the OpenSpec proposal step, the spec's WHEN / THEN scenarios are the draft.
   Copy the ones a reviewer cares about into a `.feature` file, in their words.
2. The reviewer reads the `.feature` file and the diagram and says yes or no. Nothing
   else needs reading.
3. The agent writes the steps and the code until every scenario passes.
4. The status page (`scripts/ds-status --html`) is the sign-off sheet.

Keep scenarios about what a person can see or decide (counts, rankings, "fits a
phone"), not about functions or files. Model quality thresholds belong here too,
as long as they are stated as outcomes.

## Markdown or HTML

The rule is "store Markdown, show HTML", and the repo `AGENTS.md` gives it to every agent.

| What | Format | Why |
|---|---|---|
| OpenSpec proposal, spec, tasks | Markdown | kept in git, reviewed as diffs, read by agents |
| skore journal and design notes | Markdown | the decision log |
| `AGENTS.md`, skills, docs | Markdown | agent instructions |
| Short answers in a thread | Markdown | cheap; a small table is enough for a few numbers |
| Plots and tables | HTML and PNG, from plotnine and Great Tables | for people; readable on the phone |
| Result page | `ds/gallery/<name>/report.html`, one file with everything embedded | to show in a thread or send |
| Status | `ds/gallery/index.html`, from `scripts/ds-status --html` | one page for phone and desk |

HTML is always made by code, never written out by a model: it takes two to four times
the output of Markdown, which a local model with a 64k context cannot spare. Every
page carries its own styles, fits a phone, runs no scripts and loads nothing from
the network; `penguins_demo.htmlrules` checks that, and the tests and the container
run it. Generated pages are not committed. The one exception is the skrub data
report in `ds/data_analysis/`, which the skore skills ask to keep with the analysis.

`scripts/ds-status` prints the plan progress, the experiments, the MLflow counts,
the running services and the benchmark on one screen. `scripts/ds-share` puts the
same thing, as a page, at the front of the gallery address.

## Dagster, for work with several dependent steps

[Dagster](https://dagster.io) is an orchestrator: you declare what each step produces
and what it needs, and it runs the steps in order, records each run and rebuilds only
what is out of date. The penguins loop does not need it. It is here in its smallest
form, as a pattern for jobs with many steps or many inputs, such as processing a
library of books one at a time.

- `ds/orchestration/definitions.py`: three assets (the penguins table, two plots, a
  summary table) and one check on the table.
- It is in its own dependency group, `orchestrate`, so the default environment and
  the container do not install it.
- `ds/scripts/dagster` runs it with telemetry off. Dagster sends usage telemetry
  unless `$DAGSTER_HOME/dagster.yaml` says `telemetry: enabled: false`; there is no
  environment variable. The script points `DAGSTER_HOME` at `ds/dagster_home/`,
  where that file is committed and everything else is ignored.

```bash
cd ds
scripts/dagster asset materialize --select '*' -f orchestration/definitions.py   # run everything
scripts/dagster asset list -f orchestration/definitions.py
uv run --group orchestrate pytest tests/test_orchestration.py                    # its two tests
```

Outputs go to `ds/gallery/dagster/`. The web page with the asset graph is not
installed; the header of `ds/scripts/dagster` gives the command to try it on
localhost. Checked on 2026-12-08 with Dagster 1.13.32: the three assets build, the
check passes, and the instance reports telemetry off.

## Agent traces

`./install/agent-traces.sh` records each agent session as a trace in the local MLflow
server, experiment `agents`: steps, tool calls, tokens and timing. It uses no new
service.

| Harness | How | Content recorded | Tested |
|---|---|---|---|
| Claude Code | MLflow's Claude Code plugin; settings in `.claude/settings.local.json` | prompts, tool input and output | set up; first trace appears when a new session ends |
| OpenCode | `@mlflow/opencode` plugin in `~/.config/opencode/` | prompts, tool input and output | set up, not yet run |
| pi | community extension `@desek/pi-opentelemetry`, OTLP over HTTP to MLflow | timing and token counts only, unless opted in | set up, not yet run |

pi reads its settings from `config/agent-traces.env`, which `scripts/t3-serve` sources
at start, so restart the T3 server once for pi threads started from T3 Code. AgentsView
still covers tokens, cost and errors per session for all three. Langfuse and a
separate OpenTelemetry collector were considered and left out: Langfuse needs about
seven containers and 16 GB of memory, and MLflow already accepts traces.

## Limits

- One GPU runs one local model at a time: one local agent thread at a time.
  Claude Code threads are not limited by this.
- Qwen3.6 passed 15 of 34 Python benchmark tasks
  ([docs/16](16-local-model-benchmarks.md)); the spec step is there to
  catch misread requirements, the most common failure.
- Don't run this while a benchmark is using the GPU.
