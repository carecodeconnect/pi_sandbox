# Emacs (Doom) + agent-shell + pi on local models — P53

```
Emacs/agent-shell --ACP--> pi-acp --RPC--> pi --HTTP--> ollama (:11434) or llama-server (:8080)
```

`pi-acp` translates between agent-shell's protocol (ACP) and pi's RPC mode.

## Install

```bash
install/qwen36.sh                # model via ollama (~23 GB) + pi config
install/qwen36.sh --llamacpp     # optional: GGUF for llama-server too
install/emacs-doom.sh            # pi-acp + Doom config
```

With an existing Doom config, `emacs-doom.sh` only adds `pi-local.el` (symlink) and one
`load!` line, after a backup. On a fresh machine it installs a pinned Doom plus `emacs/doom/`:
Gruvbox dark soft as default theme, pinned agent-shell/acp/shell-maker.
Fresh-machine bootstrap is **not yet tested** on a clean machine.

| Key | Starts |
|---|---|
| `SPC o c` | Claude Code (your normal login) |
| `SPC o p` | pi, Qwen3.6 via ollama |
| `SPC o P` | pi, Qwen3.6 via llama.cpp (run `scripts/qwen36-vulkan-serve` first) |
| `SPC o M` | pi, choose a model |
| `SPC o L` | Claude Code on a local ollama model |
| `SPC o o` | OpenCode, Qwen3.6 via ollama (needs `install/opencode.sh`) |
| `SPC o O` | OpenCode, choose a model |

**pi does not ask before running tools.** pi-acp forwards permission questions only when a pi
extension raises them. Use it in git repos with clean trees. Emacs is also not a sandbox.

## Python: Eglot with ty and Ruff

`emacs/doom/python-local.el` sets up Python language support with
[eglot-python-preset](https://github.com/mwolson/eglot-python-preset)
(pinned to v1.2.2). Opening a Python file starts Eglot with one connection
that combines two tools through `rass`:

- **ty** for types, navigation, completion and hover.
- **Ruff** for lint diagnostics, fixes, formatting and import sorting.

Tools in a project's `.venv/bin` are used first, then the global ones. A uv
project is found from its `pyproject.toml`, so `ds/` gets its own server, and
a script with PEP 723 metadata gets its own uv environment.

`install/emacs-doom.sh` links the file, adds its `load!` line and package
line to an existing Doom config, and installs the tools with
`uv tool install ty ruff rassumfrassum`. Needs Emacs 30.2 or later.

| Keys | Action |
|---|---|
| `g d` | go to definition |
| `K` | documentation |
| `SPC c a` | code action, including Ruff fixes |
| `SPC c r` | rename |
| `SPC m f` | format the buffer with Ruff |

## Go, Rust, TypeScript and web

```bash
./install/emacs-langs.sh     # Go toolchain, gopls, dlv, golangci-lint, TypeScript, Prettier; no sudo
./install/emacs-doom.sh      # links lang-local.el and syncs the packages
```

Switched on in `init.el`: `(lsp +eglot)`, `(go +lsp)`, `(rust +lsp)`, `(javascript +lsp)`,
`web` (web-mode for HTML and templates), `json`, `yaml`, `docker`, `debugger` and
`format`. Opening a file starts its language server through Eglot.

| Language | Server | Linter | Tests |
|---|---|---|---|
| Python | ty and Ruff through rass | Ruff | pytest, run with `uv run pytest` from the nearest `pyproject.toml` |
| Go | gopls | golangci-lint, go vet | `go test` |
| Rust | rust-analyzer | clippy through cargo | `cargo test` |
| TypeScript, JavaScript | TypeScript 7's own server (`tsc --lsp`), or typescript-language-server for 5 and 6 | the server's diagnostics | Jest |

Tests are under the localleader, `SPC m t`, in every language:

| Key | Python | Go | Rust | TypeScript |
|---|---|---|---|---|
| `SPC m t a` | all tests | all tests | all tests | all tests |
| `SPC m t f` | this file | this file | | this file |
| `SPC m t t` | test at point | rerun last | test at point | test at point |
| `SPC m t s` | | test at point | | |
| `SPC m t r` | rerun last | | | rerun last |

Shared keys: `SPC c a` code action, `SPC c r` rename, `SPC c d` definition, `SPC c f`
format (Ruff, gofmt, rustfmt, Prettier), `SPC c x` list problems, `SPC d d` start the
debugger (dape; Go uses dlv), `SPC d b` toggle a breakpoint.

Checked on 2026-12-08 on small sample projects: each server connects, the TypeScript
server reports a deliberate type error, and the Go, Rust and Python tests run and
pass from these keys. Jest and the debugger are installed and bound but were not
run. Format on save is off; add `+onsave` to `format` in `init.el` to turn it on.

## Data science files and pull requests

| Tool | What it does here | Keys |
|---|---|---|
| code-cells | Python files split by `# %%` lines (the skore experiment, audit and data-analysis scripts): move between cells, send one to a REPL | `SPC m c n` / `c p` next and previous, `SPC m c e` run |
| csv-mode | CSV and TSV files shown as aligned columns | `C-c C-a` realign |
| quarto-mode | `.qmd` documents, Markdown with runnable code chunks | |
| Forge | pull requests and issues inside Magit (`(magit +forge)`) | in the status buffer: `N` opens the Forge menu, `N f f` fetches |
| mermaid-mode | diagrams as text (`.mmd`), such as `docs/ds-workflow.mmd` | `C-c C-c` draw, `C-c C-f` draw a file |
| feature-mode | acceptance scenarios in plain words (`.feature`) | `SPC m t a` run the scenarios |
| docker | containers and images (`M-x docker`), Dockerfile editing | |
| gptel | a chat buffer on any model, from Doom's `llm` module | `M-x gptel` |

marimo notebooks are plain Python too, but they are edited through the running
notebook (the marimo-pair skill), so code-cells stays off in them. Forge needs a
GitHub token the first time; it asks and stores it through `auth-source`.

## Project sidebar and icons

| Key | Action |
|---|---|
| `SPC o e` | open or close the project sidebar (treemacs) |
| `SPC o E` | show the current file in the sidebar |

Doom's usual key for the sidebar, `SPC o p`, starts pi in this config, so the sidebar
is on `SPC o e`. In the sidebar: `RET` opens, `TAB` expands a folder, `c f` and `c d`
create a file or folder, `R` renames, `d` deletes, `q` closes.

Icons come from two font sets, installed by `install/emacs-doom.sh` into
`~/.local/share/fonts`: nerd-icons (`M-x nerd-icons-install-fonts`), which Doom uses
for the sidebar, modeline and completion lists, and all-the-icons
(`M-x all-the-icons-install-fonts`), for packages that still ask for it. Restart Emacs
after the fonts are first installed.

Emoji are shown as images by emojify, in text and in the comments and strings of
code; plain-text faces such as `:)` are left alone. The image set is downloaded once
by the install script (`M-x emojify-download-emoji`).

## Git: Magit

Magit is part of this Doom config (`magit` under `:tools` in `init.el`), so there is
nothing to install. Use it to review what an agent changed before you commit it:
agents here do not commit on their own (`ds/AGENTS.md`).

| Key | Action |
|---|---|
| `SPC g g` | status of the repository: changed, staged and untracked files |
| `SPC g /` | all Magit commands |
| `SPC g L` | history of the current file |
| `SPC g B` | blame: who last changed each line |
| `SPC g s` / `SPC g r` | stage / revert the change under the cursor |
| `SPC g ]` / `SPC g [` | next / previous change in the file |

In the status buffer: `TAB` opens a file's diff, `s` and `u` stage and unstage a
file or a single hunk, `c c` commits, `P p` pushes, `F p` pulls, `b b` switches
branch, `l l` shows the log, `q` closes.

A way to review agent work: let the agent finish in agent-shell or T3 Code, press
`SPC g g`, read each diff with `TAB`, stage only the hunks you accept with `s`,
discard the rest with `x`, then `c c`. T3 Code can also commit and open the pull
request from its thread; Magit is for when you want to choose hunk by hunk.

Pull requests are not handled here: Forge (`(magit +forge)` in `init.el`) is not
enabled. Use T3 Code or `gh`.

## Models and results

Model candidates, speed and tool-call checks, Terminal-Bench and Python
results, and the recommended model for each use case are in
[16 — Local model benchmarks](16-local-model-benchmarks.md). In short:
Qwen3.6 (`SPC o p`) for everyday work, Qwen4 (`SPC o M`) for hard tasks you
can leave running.

## Is pi better than Claude Code here?

Outside evidence is mixed. Claude Code's first request is about 10x larger (28.4k vs 2.8k tokens,
one measurement), which should hurt on slow prefill. But success differences between harnesses
are small or go either way by model, and Claude Code was faster per task in one same-model
comparison (Qwen3.6-35B-A3B: 245 s vs 309 s). Nothing found covers 8 GB VRAM with offload, or
Emacs agent-shell overhead. Hence the local benchmarks.

## Benchmarks

```bash
bench/harness-compare.py --model MODEL --trials 3   # pi, emacs-pi (--arms adds claude, emacs-claude)
bench/terminal-bench.sh oracle -                    # check Harbor setup (uv tool install harbor)
bench/terminal-bench.sh pi MODEL -l 5               # one at a time, no downloads running
```

`harness-compare.py` is one FizzBuzz write-then-run task: it measures harness overhead, not
coding ability. Terminal-Bench (pi and claude-code arms) measures ability; its agents run
inside task containers, so agent-shell itself cannot be an arm there without an adapter.
ollama listens on 127.0.0.1 only; run `scripts/ollama-docker-bridge` alongside (Docker bridge
address only, not the LAN). Harbor runs Claude Code in bypassPermissions mode inside the task
container; pi never asks. Neither touches your own Claude Code settings.

### Result: pi terminal vs agent-shell (2026-12-02, Nemotron 3.5 Lightning, ollama 0.40.19)

FizzBuzz write-then-run, 5 trials each, alternating order, nothing downloading.

| | passed | median agent s | range |
|---|---|---|---|
| pi | 5/5 | 25.8 | 24.1-30.1 |
| emacs-pi | 5/5 | 24.2 | 19.8-28.4 |

No measurable agent-shell overhead. Emacs/session startup (~5 s) is excluded from its agent
time, while pi's startup is included in its own. Claude arms: no valid result.

## Voice: dictate with whisper.el

`SPC o v` records from the default microphone; `SPC o v` again stops,
transcribes and inserts the text at point. It works in any buffer. In an
agent-shell buffer the text lands in the prompt, so you can correct it
before `RET` sends it to the agent.

```bash
./install/whisper-el.sh      # builds whisper.cpp v1.9.6 for the CPU, downloads base.en (141 MB)
./install/emacs-doom.sh      # adds voice-local.el and the pinned whisper package
```

- Transcription is local: [whisper.el](https://github.com/natrys/whisper.el)
  runs whisper.cpp from `~/.local/share/whisper-el/`. No audio leaves the
  machine.
- It runs on the CPU with half the cores, because the 8 GB GPU is full
  whenever a local LLM is loaded.
- For better accuracy on technical words, rebuild with a larger model:
  `WHISPER_MODEL=small.en ./install/whisper-el.sh`, and start Emacs with
  the same `WHISPER_MODEL`.

Checked on 2026-12-08: whisper.cpp transcribes its sample clip correctly,
the package loads with these paths, and the microphone opens. Dictating
into a live Doom session is not yet tested.

For the phone, T3 Code has its own dictation
([docs/17](17-phone-access-t3code.md), [docs/18](18-voice-led-ml-workflow.md)).
