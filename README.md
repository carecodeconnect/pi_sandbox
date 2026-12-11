# agentic-ds-workbench

A workbench for **agentic data science** on your own machines, built around one idea:
**a statistical harness for each kind of data science work, built from (a) existing
harnesses as the best-practice template and (b) a cited review of the R, Python and
statistics books and articles in your own library.** No published work we found builds
a harness from a literature review of the use case; this repo's proof of concept does
([docs/22](docs/22-statistical-harnesses.md)).

Coding agents (pi, OpenCode or Claude Code) on local or hosted models then take an ML
project from a plan to a checked, reproducible result inside that harness, which also
guards against the silent failures agents make: leakage, wrong splits, features unknown
at prediction time, conclusions drawn from one metric or one seed
([docs/21](docs/21-silent-failures-agentic-ds.md)). You lead it from the terminal,
Emacs or a phone, by voice or text.

Formerly `pi_sandbox`, which began as a sandbox for running [pi](https://pi.dev)
against local models on Apple Silicon. That work is the second half of this README,
[Agents on local models](#agents-on-local-models): which models and engines run
agents well on a laptop, with benchmarks.

![The agentic data science loop](docs/ds-workflow.svg)

## What is here

| Part | What it gives you | Start with |
|---|---|---|
| Statistical harnesses | Build one per use case: existing skills as the template (skore, PyMC, methodology, analytics; `install/stats-skills.sh`), plus a cited review of your own R, Python and statistics library, turned into checks, decisions, reports and review questions | [docs/22](docs/22-statistical-harnesses.md), `build-statistical-harness` skill |
| The ML loop | Plan with OpenSpec, then the skore skills: explore, frame, design, build, smoke test, evaluate, audit; runs in MLflow; a no-network container proves it | [The agentic data science loop](#the-agentic-data-science-loop), [docs/18](docs/18-voice-led-ml-workflow.md) |
| Silent-failure checks | Feature-availability table, test-blind exploration, three seeds, all metrics, a leakage scan, trap datasets and an independent `leakage-review` skill | [docs/21](docs/21-silent-failures-agentic-ds.md), `ds/AGENTS.md` |
| Front ends | Emacs (agent-shell), a phone (T3 Code over Tailscale), voice, tmux, AgentsView, agent traces in MLflow | [Front ends and tools](#front-ends-and-tools) |
| Local models | pi, OpenCode and Claude Code on llama.cpp or ollama; what runs on an M1 Max, a P53 and an X270 | [Agents on local models](#agents-on-local-models), [docs/16](docs/16-local-model-benchmarks.md) |

## The agentic data science loop

A workspace in `ds/` lets a local agent work inside a live notebook, follow a
sound ML method, and log its experiments.

```bash
./install/marimo-mlflow.sh   # once: marimo, MLflow, scikit-learn, skrub, skore and the skore skills
scripts/ds-serve             # MLflow at http://127.0.0.1:5000, marimo at http://127.0.0.1:2718
cd ds && pi --model local-ollama/qwen3.6-35b-64k
```

Open the marimo page in a browser so the notebook has a live session. Start
pi in `ds/`; it finds three sets of skills:

- **[skore-skills](https://github.com/probabl-ai/skore-skills)** (probabl,
  BSD-3): the ML harness, 15 skills. It takes the agent through framing the
  problem, exploring the data, building a skrub pipeline, smoke-testing it,
  evaluating it into skore reports and auditing them. The installer puts the
  skills in `ds/.agents/skills/`, which is not committed.
- **[marimo-pair](https://github.com/marimo-team/marimo-pair)**
  (marimo-team, Apache-2.0): inspect live variables, and create, edit and
  run cells through `marimo pair`. The installer fetches a pinned commit
  into `.agents/skills/marimo-pair/`, also not committed.
- **`mlflow`** (this repo, `.agents/skills/mlflow/`): log params, metrics and models for each training run, then
  compare runs.

`ds/AGENTS.md` sets the rules for this workspace: reports stay on disk or go
to the local MLflow server, never to Skore Hub, and the harness doesn't
commit or push by itself. `ds/notebooks/starter.py` trains a random forest on
iris with two sliders and logs each run to MLflow. Both servers listen on
localhost only. `scripts/ds-serve` turns MLflow's usage telemetry off (`MLFLOW_DISABLE_TELEMETRY=true`); see [docs/18](docs/18-voice-led-ml-workflow.md#telemetry).

### Using it: one ML project from start to finish

The steps below were run once on the Palmer penguins dataset; its files in `ds/`
are a worked example. Full notes are in
[docs/18](docs/18-voice-led-ml-workflow.md#test-run-palmer-penguins).

1. **Start the services**, kept running in tmux:

   ```bash
   scripts/tmux-run ds scripts/ds-serve notebooks/penguins.py   # or your own notebook
   ```

2. **Plan before any code.** In an agent started in `ds/` (pi, OpenCode or Claude
   Code), say what you want: `/openspec-propose predict species from
   data/penguins.parquet, compare logistic regression with gradient boosting`.
   Check the target, metric, validation scheme and baseline in the proposal.

3. **Build.** `/openspec-apply-change`. The agent works through the skore skills
   in order, and each step leaves a file you can read:

   | Step | Skill | What it leaves |
   |---|---|---|
   | Explore | `explore-ml-data` | `data_analysis/data_analysis.md`, a skrub table report |
   | Frame | `frame-ml-problem` | the decisions table in `journal/JOURNAL.md` |
   | Design | `model-ml-pipeline` | `journal/NN_name.md`, which you approve |
   | Build | `build-ml-pipeline` | a learner in `src/<package>/pipeline.py`, `experiments/NN_name.py` |
   | Smoke test | `smoke-test-ml-pipeline` | `tests/smoke/test_NN_name.py` |
   | Evaluate | `evaluate-ml-pipeline` | a skore report, stored as an MLflow run |
   | Audit | `audit-ml-pipeline` | `audit/NN_name.py`, findings in the design note |

   The skills ask for approval before each design and each evaluation. Approving
   all planned models in one answer is fine.

4. **Look at the results.**
   - Notebook with plots and tables: `http://127.0.0.1:2718`
   - Runs, metrics and stored reports: `http://127.0.0.1:5000`, experiment `penguins`
   - History and decisions: `ds/journal/JOURNAL.md`
   - Everything on one screen: `scripts/ds-status` (add `--html` for a page)
   - On the phone: ask the agent to show the plots and tables in the thread, or run
     `scripts/ds-share` to publish the three pages to your own tailnet over HTTPS
     (`scripts/ds-share off` stops it).

   Then run the **`leakage-review`** skill in a fresh session, ideally on another
   model: it checks the pipeline for the silent failures in
   [docs/21](docs/21-silent-failures-agentic-ds.md), with
   `python -m ds_checks.leakage_scan` for columns that predict the target too well.

5. **Check the code.** `cd ds && scripts/check` runs ruff, ty and pytest,
   including the smoke tests and the plain-language acceptance scenarios in
   `ds/tests/acceptance/`. A reviewer who does not read code can read those
   scenarios and the workflow diagram; see
   [docs/18](docs/18-voice-led-ml-workflow.md#design-and-acceptance-for-people-who-do-not-read-code).

6. **Prove it runs from a clean environment.** The container runs the checks and
   the experiments with no network, then writes every plot and table to
   `ds/gallery/penguins/`:

   ```bash
   cd ds && docker build -t ds-penguins .
   docker run --rm --network none -v "$PWD/gallery/penguins:/out" ds-penguins
   ```

7. **File it.** `/openspec-archive-change`.

To see what the agents did, `./install/agent-traces.sh` records each Claude Code,
OpenCode and pi session as a trace in the same MLflow server (experiment `agents`).

Plans, journals and instructions are Markdown; results for people are HTML made by
code, in one self-contained page (`ds/gallery/penguins/report.html`). See
[docs/18](docs/18-voice-led-ml-workflow.md#markdown-or-html).

Plots use plotnine with `theme_grey` and tables use Great Tables; both live in
`ds/src/penguins_demo/` so the notebook, the tests and the container share one
copy. Known problems and their fixes are listed in `ds/AGENTS.md`.

## Front ends and tools

### Tools around the agents: tmux, AgentsView, OpenSpec

```bash
./install/agent-tools.sh
```

- **tmux, for long runs.** `scripts/tmux-run NAME COMMAND` starts a command
  in a detached tmux session with a log, so benchmark queues and
  `scripts/ds-serve` survive a closed terminal. Watch with
  `tmux attach -t NAME`.
- **[AgentsView](https://github.com/kenn-io/agentsview), to review what
  agents did.** Run `agentsview` and open `http://127.0.0.1:8080` for search,
  transcripts and token statistics across pi, Claude Code and OpenCode
  sessions. It reads the session files the agents already write and keeps
  its archive on this machine.
- **[OpenSpec](https://github.com/Fission-AI/OpenSpec), to agree a spec
  first.** In pi or OpenCode, `/openspec-propose "your idea"` writes a
  proposal, a spec and tasks under `openspec/changes/`. Review them, then
  `/openspec-apply-change` builds it and `/openspec-archive-change` files it.
  The installer turns OpenSpec's telemetry off.

### Phone access: T3 Code

Start, watch and steer pi, OpenCode and Claude Code on the P53 from a phone
over Tailscale, and check benchmark progress with `bench/status.sh`:

```bash
./install/opencode.sh && ./install/t3code.sh
install/t3-service.sh && t3 pair
```

See [docs/17](docs/17-phone-access-t3code.md) for pairing, which models to
pick, and security notes.

For the full voice-to-spec-to-training loop built on this, see
[docs/18](docs/18-voice-led-ml-workflow.md).

## Agents on local models

The original pi_sandbox: running coding agents against local models, swapping models and inference engines, and measuring them on your own hardware. No API keys, no cloud round-trips.

The documented default is [Qwen3-Coder-30B-A3B-Instruct](https://huggingface.co/Qwen/Qwen3-Coder-30B-A3B-Instruct) via [llama.cpp](https://github.com/ggml-org/llama.cpp), with wired-up alternates for [Qwen3-Coder-Next-80B](https://huggingface.co/Qwen/Qwen3-Next-80B-A3B-Instruct), [gpt-oss-20b](https://huggingface.co/openai/gpt-oss-20b), and [GLM-4.5-Air](https://huggingface.co/zai-org/GLM-4.5-Air). See [docs/02-models.md](docs/02-models.md) for the trade-offs and what didn't work.

![pi + Qwen3-Coder demo](demo/pi-qwen.gif)

### Why this stack

- **Local models on Apple Silicon are practical now.** A modern MoE in Q5 quant (~12–20 GB) runs at 50–60 tok/s decode on an M1 Max with no cloud round-trip. Coding-agent latency is workable; cost is electricity.
- **pi is an OpenAI-API-compatible coding agent**, so it talks to a local inference server (llama.cpp, mistral.rs, vLLM, …) the same way it talks to any cloud provider. Drop-in by design.
- **llama.cpp** has the most mature Metal backend and ships precompiled via Homebrew — no Xcode required. The repo also has scaffolding to swap in [mistral.rs](docs/07-engines.md) as a Rust-native alternative.
- **Sandbox by intent.** The scripts and configs make it cheap to try a new model: download a GGUF, drop in a serve wrapper, add a `models.json` entry, run `tool-call-test`. The [Tested and rejected](docs/02-models.md#tested-and-rejected) section is what that workflow's failure cases look like in practice.

### Tested on

- Apple M1 Max, 64 GB RAM, macOS 26.3 (`arm64`)
- llama.cpp via Homebrew (`b9100`)
- pi `0.74.0`
- Quant: `Qwen3-Coder-30B-A3B-Instruct-Q5_K_M.gguf` (~21 GB on disk, ~37 GB resident with the default 131 k context)

Measured throughput on this hardware (M1 Max, llama.cpp `b9100`, `-fa 1 -ngl 99 -r 3`):

| test                | Qwen3-Coder-30B-A3B<br>(Q5_K_M, 20 GiB) | Qwen3-Coder-Next-80B-A3B<br>(Q3_K_M, 36 GiB) | gpt-oss-20b<br>(MXFP4, 11 GiB) | GLM-4.5-Air<br>(UD-Q3_K_XL, 51 GiB) |
| ------------------- | --------------------------------------: | -------------------------------------------: | -----------------------------: | ----------------------------------: |
| pp512 (prefill)     |                          593.80 ± 4.38 |                               407.39 ± 0.89 |                **755.59 ± 0.90** |                       160.62 ± 1.25 |
| pp2048              |                          554.40 ± 0.51 |                               398.95 ± 3.05 |                **741.53 ± 1.33** |                       150.45 ± 1.76 |
| pp8192              |                          409.13 ± 7.86 |                               381.04 ± 1.87 |                **650.61 ± 7.65** |                       116.98 ± 0.47 |
| tg128 (decode)      |                           50.76 ± 0.21 |                                31.93 ± 0.10 |                 **59.67 ± 0.46** |                        20.57 ± 0.08 |
| tg512               |                           50.00 ± 0.11 |                                31.94 ± 0.26 |                 **60.40 ± 0.31** |                        19.82 ± 0.30 |
| pp8192+tg128        |                          356.51 ± 2.71 |                               323.00 ± 2.03 |                **544.15 ± 3.87** |                       104.77 ± 1.50 |

See [docs/05-benchmarking.md](docs/05-benchmarking.md) for raw output, sweep parameters, and a full "reading the numbers" breakdown.

Should work on any Apple Silicon Mac with ≥ 32 GB RAM. Bigger context windows or higher-bit quants need more.

**Linux/CPU path (X270-class):** Validated on a ThinkPad X270 (i7-7600U, 14 GiB, no GPU, Ubuntu 26.04) running [Qwen3-4B-Instruct-2507](https://huggingface.co/unsloth/Qwen3-4B-Instruct-2507-GGUF) Q4_K_M (~2.5 GB) via apt-shipped llama.cpp. `tool-call-test` passes *and* real pi sessions reliably emit structured tool calls — 4B-Instruct-2507 is non-thinking by design, so there's no thinking-vs-speed trade-off. Decode is ~3.3 tok/s; first-turn prefill is the pain point, mitigated by `--cache-reuse 256` (turn-2+ skips the system-prompt portion). Setup walkthrough in [docs/12-linux-cpu.md](docs/12-linux-cpu.md); design notes — including why smaller Qwen3-1.7B and Qwen2.5-Coder-1.5B were tried and rejected — in [docs/TODO_x270.md](docs/TODO_x270.md).

**Linux/GPU-hybrid path (P53-class):** Validated on a ThinkPad P53 (i7-9850H, 91 GiB RAM, Quadro RTX 4000 8 GB, Ubuntu 26.04) running [Nemotron 3.5 Lightning](https://ollama.com/library/nemotron-3.5-lightning) (30B MoE, **3B active**, Q4_K_M ~25 GB) via **ollama ≥ 0.32**, split ~80/20 CPU/GPU. The sparse MoE sidesteps the machine's earlier verdict that 8 GB VRAM caps you at (inadequate) 7B agents: ~20 tok/s decode, structured tool calls parse cleanly, and real pi sessions pass multi-step write→execute — the gate every 7B failed. One-shot setup: `./install/nemotron-lightning-ollama.sh`, then `pi --provider local-ollama --model nemotron-3.5-lightning-64k`. Caveat: it's reliable as an *executor* (tool use, grounded summaries of files it read) but only ~50%-accurate as an *analyst* — verify its review/audit claims before acting on them. Full test record (including that caveat's evidence and the ollama 0.32.9 regression that broke `qwen2.5-coder` tool-calling) in [docs/13-p53-vulkan-gpu.md](docs/13-p53-vulkan-gpu.md).

**Ollama path (this M1 Max, for harnesses that speak Ollama):** validated with **ollama 0.33.2**, which serves a native Anthropic API — so Claude Code and pi can both point at `:11434`. Across five models × both harnesses, **pi is 3–25× faster than Claude Code on the same model** (Claude Code re-prefills its full tool schemas every call), and `gpt-oss:20b` is the only model that passed every run in both. `qwen3-coder:30b` wins the synthetic gate but intermittently emits unparsed XML tool calls on real tasks. Note `OLLAMA_CTX_SIZE` is ignored by the server: pin `num_ctx` in a Modelfile instead — worth 20 GB of resident memory. Full record in [docs/14-ollama-harness-comparison.md](docs/14-ollama-harness-comparison.md).

### How the pieces fit

```
┌─────────┐    HTTP /v1/chat/completions   ┌──────────────┐    Metal    ┌──────────┐
│   pi    │ ──────────────────────────────▶│ llama-server │ ──────────▶ │   GPU    │
│ (agent) │                                │  (llama.cpp) │             │ (M-chip) │
└─────────┘                                └──────────────┘             └──────────┘
                                                  ▲
                                                  │ reads
                                                  ▼
                                         ~/models/...Q5_K_M.gguf
```

pi sees an OpenAI-compatible endpoint. llama-server does the actual inference on Metal. Your model file sits on disk and is memory-mapped at load time.

### Setup and daily-use workflow

The full lifecycle — system setup → model install → daily use → model switching — looks like this. Diagram authored by **GLM-4.5-Air running locally in pi**, using the project's `mermaid` skill (`format.sh` + `validate.sh` iterate loop) — see [docs/codebase-workflow.mmd](docs/codebase-workflow.mmd) for the source.

```mermaid
flowchart TD
    A[Start: System Setup] --> B[Install Prerequisites]
    B --> C[Install llama.cpp via Homebrew]
    B --> D[Install pi via curl]
    B --> E[Install uv via curl]

    C --> F[Clone Repository]
    D --> F
    E --> F

    F --> G[Run uv sync]
    G --> H[Base Install: ./install/base.sh]
    H --> I[Copy helper scripts to ~/bin]
    H --> J[Copy pi provider config to ~/.pi/agent/]

    I --> K[Choose Model & Install]
    J --> K

    K --> L{Model Selection}
    L --> M[Qwen3-Coder-30B<br>./install/qwen3-coder-30b.sh]
    L --> N[Qwen3-Coder-Next-80B<br>./install/qwen3-coder-next-80b.sh]
    L --> O[GPT-OSS-20B<br>./install/gpt-oss-20b.sh]
    L --> P[GLM-4.5-Air<br>./install/glm-4.5-air.sh]

    M --> QWEN30B_DOWNLOAD["Download Model (~21 GB)"]
    N --> QWENNEXT_DOWNLOAD["Download Model (~38 GB)"]
    O --> GPTOSS_DOWNLOAD["Download Model (~12 GB)"]
    P --> GLMAIR_DOWNLOAD["Download Model (~55 GB)"]

    QWEN30B_DOWNLOAD --> U[Daily Use Workflow]
    QWENNEXT_DOWNLOAD --> U
    GPTOSS_DOWNLOAD --> U
    GLMAIR_DOWNLOAD --> U

    U --> V[Terminal 1: Start Server]
    U --> W[Terminal 2: Test & Run pi]

    V --> X{Choose Server Script}
    X --> Y[qwen-serve<br>Qwen3-Coder-30B-A3B]
    X --> Z[qwennext-serve<br>Qwen3-Coder-Next-80B-A3B]
    X --> AA[gptoss-serve<br>GPT-OSS-20B]
    X --> AB[glmair-serve<br>GLM-4.5-Air]

    Y --> AC[llama-server with Qwen flags]
    Z --> AD[llama-server with Next flags]
    AA --> AE[llama-server with GPT-OSS flags]
    AB --> AF[llama-server with GLM flags]

    AC --> AG[Server running on port 8080]
    AD --> AG
    AE --> AG
    AF --> AG

    W --> AH[Smoke Test: qwen-test]
    W --> AI[Tool Call Test: tool-call-test]
    W --> AJ[Run pi: pi --model <alias>]

    AH --> AK[Reply with hello]
    AI --> AL[Verify structured tool_calls]
    AJ --> AM[Interactive pi session]

    AK --> AN[✓ Server working]
    AL --> AN
    AN --> AM

    AM --> AO[Code with pi<br>Exit with /exit or Ctrl-D]

    AO --> AP{Switch Models?}
    AP --> |Yes| AQ[Terminal 1: serve-stop]
    AP -->|No| AR[Continue using current model]

    AQ --> AS[Free port 8080]
    AS --> AT[Choose different server script]
    AT --> X

    AR --> AU[Daily workflow complete]

    style A fill:#e1f5fe
    style U fill:#f3e5f5
    style X fill:#fff3e0
    style AP fill:#e8f5e8
```

### Daily use (llama.cpp on Apple Silicon)

Two commands in two terminals:

```bash
# Terminal 1 — start the server (leave it running)
qwen-serve

# Terminal 2 — drop into pi against the local model
cd /path/to/your/project
pi --model qwen3-coder-30b-a3b
```

Exit pi with `/exit` or Ctrl-D. The server keeps running across pi sessions; stop it with Ctrl-C or `serve-stop`. Switch models with `serve-stop` then a different `*-serve`.

### P53 (8 GB GPU): pi and Emacs on ollama

Set up once:

```bash
./install/qwen36.sh                    # Qwen3.6-35B-A3B → qwen3.6-35b-64k
ollama pull qwen4:35b-a3b-q4_K_M       # Qwen4 (36 GB, needs ollama ≥ 0.40.21)
printf 'FROM qwen4:35b-a3b-q4_K_M\nPARAMETER num_ctx 65536\n' > Modelfile.qwen4
ollama create qwen4-35b-64k -f Modelfile.qwen4
./install/nemotron-lightning-ollama.sh # optional, small and fast
./install/emacs-doom.sh                # Doom + agent-shell + pi-acp
```

**pi in a terminal.** ollama serves models on demand, so no server step is needed:

```bash
cd /path/to/your/project
pi --model local-ollama/qwen3.6-35b-64k             # everyday default
pi --model local-ollama/qwen4-35b-64k               # harder tasks, slower
pi --model local-ollama/nemotron-3.5-lightning-64k  # second opinion, ~20 tok/s
```

Switch models inside pi with `/model`, or pass
`--models local-ollama/qwen3.6-35b-64k,local-ollama/qwen4-35b-64k` and cycle
with Ctrl-P.

**pi in Emacs (agent-shell):**

| Keys | Starts |
|---|---|
| `SPC o p` | pi on Qwen3.6 (the default) |
| `SPC o M` | pi on a model you pick: Qwen3.6, Qwen4, llama.cpp Qwen3.6, Nemotron |
| `SPC o P` | pi on llama.cpp; run `scripts/qwen36-vulkan-serve` first |
| `SPC o c` | Claude Code, unchanged |

To change the default, set `my/pi-ollama-model` in `emacs/doom/pi-local.el`.

Python files in Emacs get Eglot with ty and Ruff through
[eglot-python-preset](https://github.com/mwolson/eglot-python-preset); see
[docs/15](docs/15-emacs-agent-shell.md#python-eglot-with-ty-and-ruff).

**Which model:**

| Use case | Model |
|---|---|
| Everyday work | Qwen3.6, which runs fully on the GPU at 37 tok/s |
| Hard multi-step coding | Qwen4, which passed 6 of 9 Terminal-Bench tasks to Qwen3.6's 4 but runs at 11 tok/s |
| Long tasks under a time limit | Qwen3.6 |
| A second try when a Qwen gets stuck | Nemotron, which passed 5 of 9, including the two tasks the Qwens found hardest |

Inkling2 Mini (4/9) and Satyrn Mellum2.1 (2/9) were also tested and are not
recommended on this machine. The test results behind these choices, and the
llama.cpp setup for both, are in
[docs/16](docs/16-local-model-benchmarks.md#recommended-models-p53-8-gb-gpu-as-of-2026-12-07).

## Docs

**Agentic data science**

- **[18 — Voice-led ML workflow](docs/18-voice-led-ml-workflow.md)** — voice in T3 Code or Emacs, pi, OpenCode or Claude Code, OpenSpec, the skore, marimo pair and MLflow skills, marimo for plots and tables, Positron as backup.
- **[20 — The ML steps on a local model](docs/20-local-model-ml-run.md)** — pi on Qwen3.6 35B taking one experiment through the skore steps: four runs, what passed, what it misreported, why the skills overflow a 64k context, and the brief that got all nine steps through.
- **[21 — Silent failures in agentic data science](docs/21-silent-failures-agentic-ds.md)** — review of Li et al. (2026) and the papers around it: half of agent-built pipelines carry a failure the score hides, and what that means for this repo's plan, skore-skills and MLflow loop, with eight changes to make.
- **[22 — Statistical harnesses](docs/22-statistical-harnesses.md)** — skill sets and papers on statistical harnesses, and a proof of concept for building one for a specific kind of work from a cited literature review: `build-statistical-harness` skill, practices template, `ds_checks.calibration`.

**Front ends**

- **[15 — Emacs + agent-shell](docs/15-emacs-agent-shell.md)** — Doom Emacs front end for pi on local models, plus the pi vs agent-shell comparison.
- **[17 — Phone access with T3 Code](docs/17-phone-access-t3code.md)** — T3 Code server over Tailscale, phone pairing, Pi and OpenCode providers, benchmark status from the phone.
- **[19 — T3 Code or Orca](docs/19-t3code-vs-orca.md)** — the two phone front ends for coding agents compared: Android, agents, more than one machine, driving a phone, security, and why this repo stays on T3 Code.

**Agents on local models**

- **[01 — Quickstart](docs/01-quickstart.md)** — install llama.cpp + pi + uv, download the default model, first run.
- **[02 — Models](docs/02-models.md)** — the four working candidates, tested-and-rejected, next trials, choosing a quant.
- **[03 — Serving](docs/03-serving.md)** — the `*-serve` scripts and helpers (`qwen-test`, `tool-call-test`, `serve-stop`, `fetch-template`).
- **[04 — Tool calling](docs/04-tool-calling.md)** — chat-template fix, verification flow, `pi-web-access` extension, future MCP for git/GitHub.
- **[05 — Benchmarking](docs/05-benchmarking.md)** — `llama-bench` sweeps, raw output for all four models, reading the numbers.
- **[06 — Troubleshooting](docs/06-troubleshooting.md)** — common failure modes (slow downloads, npm permissions, OOM at load, Metal wired-memory cap, template bugs).
- **[07 — Alternative engines](docs/07-engines.md)** — mistral.rs (primary alternate), candle-vllm, Crane, vllm-mlx.
- **[08 — Recording the demo](docs/08-demo.md)** — `vhs` script for the README GIF.
- **[09 — Skills](docs/09-skills.md)** — what a skill is, where pi looks for them, adding project-local and global skills, reusing Claude Code / Codex skills.
- **[10 — Extensions](docs/10-extensions.md)** — TypeScript extensions, install patterns, what's wired into this repo (`pi-web-access` + the `pi-hooks` bundle), writing your own, skill vs. extension recap.
- **[11 — Prompt engineering](docs/11-prompt-engineering.md)** — evidence-based prompt tips per local model, reasoning levels, prompting via skills and extensions, empirical findings from this sandbox.
- **[16 — Local model benchmarks](docs/16-local-model-benchmarks.md)** — Qwen3.6, Qwen4, Nemotron, Inkling and Mellum on the P53: speed, Terminal-Bench, Python tasks, published scores, recommended models.

## Layout of this repo

```
agentic-ds-workbench/
├── README.md           # this file — summary + docs index
├── LICENSE             # MIT
├── AGENTS.md           # system-prompt guidance pi loads (tool-use nudges for small models)
├── ds/                 # the data science workspace: notebooks, experiments, journal, audit, ds_checks, tests
├── .agents/skills/     # project skills: mlflow, leakage-review, build-statistical-harness (the skore skills are installed, not committed)
├── docs/               # detailed docs, one per stage
│   ├── 01-quickstart.md … 11-prompt-engineering.md   # the Apple-Silicon walkthrough
│   ├── 12-linux-cpu.md          # ThinkPad X270 (CPU-only) target
│   ├── 13-p53-vulkan-gpu.md     # ThinkPad P53 (8 GB Vulkan GPU / ollama) target
│   ├── TODO_skills.md / TODO_x270.md                 # design notes & open threads
│   └── codebase-workflow.mmd    # source for the README mermaid diagram
├── install/            # one-shot install scripts (idempotent)
│   ├── stats-skills.sh               # third-party statistical skills, pinned: PyMC, methodology, analytics (docs/22)
│   ├── base.sh                       # copies scripts + models.json into place
│   ├── qwen3-coder-30b.sh            # default coder model, ~21 GB   [Apple Silicon]
│   ├── qwen3-coder-next-80b.sh       # long-context coder, ~38 GB    [Apple Silicon]
│   ├── gpt-oss-20b.sh                # fastest, generalist, ~12 GB   [Apple Silicon]
│   ├── glm-4.5-air.sh                # largest, agent-tuned, ~55 GB  [Apple Silicon]
│   ├── all-models.sh                 # base + all four models in sequence
│   ├── vllm-metal.sh / vllm-mlx.sh   # alternative engines (Python, no Xcode)
│   ├── qwen3-4b.sh / qwen3-1.7b.sh / qwen-coder-3b.sh / qwen-coder-1.5b.sh   # X270/CPU
│   ├── qwen-coder-vulkan.sh / nemotron-vulkan.sh     # P53 llama.cpp/Vulkan path
│   ├── qwen-ollama.sh                # P53 ollama path: Qwen2.5-Coder-7B
│   └── nemotron-lightning-ollama.sh  # P53 ollama path: Nemotron 3.5 Lightning (pi default)
├── scripts/
│   ├── qwen-serve / qwennext-serve / gptoss-serve / glmair-serve   # Apple-Silicon llama-server
│   ├── vllm-metal-serve / vllm-mlx-serve                           # alternative engines
│   ├── qwen3-4b-serve / qwen3-1.7b-serve / qwen-coder-3b-serve / qwen-coder-1.5b-serve  # X270
│   ├── nemotron-vulkan-serve / nemotron-vulkan-test / qwen-coder-vulkan-serve           # P53
│   ├── serve-stop      # kill whatever llama-server is on port 8080
│   ├── qwen-test       # one-shot chat-completion smoke test
│   ├── tool-call-test  # model-agnostic check that pi-style tool_calls fire
│   ├── fetch-template  # fetch Qwen's official chat template (fixes tool calls)
│   └── repo-lint       # bash -n every script + jq-validate models.json (CI runs this)
├── bench/
│   ├── throughput.sh        # llama-bench wrapper for pp/tg tok/s
│   └── engine-compare.py    # cross-engine comparison harness
├── demo/
│   ├── pi-qwen.tape    # vhs script for the README demo
│   └── smoke.tape      # minimal vhs script to verify the toolchain
├── config/
│   └── models.json     # pi provider config (symlinked to ~/.pi/agent/ by base.sh)
└── src/ + Cargo.toml   # placeholder Rust crate — nothing runs through it (see docs/07-engines.md)
```

## Credits

- [Qwen team](https://qwenlm.github.io/) for the base model
- [Unsloth](https://huggingface.co/unsloth) for the GGUF quants used here
- [ggml-org/llama.cpp](https://github.com/ggml-org/llama.cpp) for the inference engine
- [pi](https://pi.dev) for the agent

## Further reading

Three upstream catalogs that source the skills and extensions referenced in [docs/09-skills.md](docs/09-skills.md):

- [anthropics/skills](https://github.com/anthropics/skills) — Anthropic's official skills (docx, pdf, mcp-builder, skill-creator, frontend-design, …).
- [badlogic/pi-skills](https://github.com/badlogic/pi-skills) — community pi skills (brave-search, browser-tools, Google APIs, transcribe, vscode, youtube-transcript).
- [qualisero/awesome-pi-agent](https://github.com/qualisero/awesome-pi-agent) — meta-catalog of pi extensions, skills, tools, and prompt templates across the ecosystem.

## License

MIT — see [LICENSE](LICENSE).

## Acknowledgments

This README was co-written by Claude Code and the Qwen3-Coder-30B-A3B model with Pi. The workflow diagram above was authored by **GLM-4.5-Air running locally in pi** via the project's `mermaid` skill — first-pass attempts on smaller models (gpt-oss-20b) failed the iterate-on-validator-feedback loop; GLM-Air converged with one steering message. See [docs/11-prompt-engineering.md](docs/11-prompt-engineering.md) for the model-vs-task fit table this empirically supports.
