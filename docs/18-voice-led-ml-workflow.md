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

Status on 2026-12-08: each part is installed and checked on its own. The
whole chain has not yet been run end to end on a local model.

## The parts

| Layer | Tool | Set up in |
|---|---|---|
| Voice and remote control | T3 Code phone app | [docs/17](17-phone-access-t3code.md) |
| Desk front end | Emacs with agent-shell | [docs/15](15-emacs-agent-shell.md) |
| Agent harness | pi (default), OpenCode, Claude Code | README, `install/opencode.sh` |
| Spec first | OpenSpec | `install/agent-tools.sh` |
| ML skills | skore-skills, marimo pair, MLflow | `install/marimo-mlflow.sh`, `ds/AGENTS.md` |
| Viewing results | marimo notebook, MLflow UI | `scripts/ds-serve` |
| Backup IDE | Positron | below |

## Start a session

On the P53:

```bash
scripts/tmux-run ds scripts/ds-serve     # MLflow on :5000, marimo on :2718, localhost only
scripts/t3-serve                         # T3 Code server, Tailscale only
```

The `ds/` folder is its own T3 Code project (`t3 project add --title
"pi_sandbox ds" ds`), so a thread started there picks up `ds/AGENTS.md`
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
  `ssh -L 2718:127.0.0.1:2718 -L 5000:127.0.0.1:5000 honeyball`.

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
positron /mnt/data/projects/pi_sandbox/ds
```

It opens the same `ds/` project, uv environment and MLflow runs. marimo
notebooks open there as plain Python files or in the VS Code-style
notebook editor, not Positron's own. Whether Posit Assistant can use the
local Ollama models is untested.

## Limits

- One GPU runs one local model at a time: one local agent thread at a time.
  Claude Code threads are not limited by this.
- Qwen3.6 passed 15 of 34 Python benchmark tasks
  ([docs/16](16-local-model-benchmarks.md)); the spec step is there to
  catch misread requirements, the most common failure.
- Don't run this while a benchmark is using the GPU.
