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

**pi does not ask before running tools.** pi-acp forwards permission questions only when a pi
extension raises them. Use it in git repos with clean trees. Emacs is also not a sandbox.

## Model candidates (2026-12-02)

| Model | Shape | Q4 size | Published score (vendor) | Fit here |
|---|---|---|---|---|
| Qwen3.6-35B-A3B | MoE, 3B active | ~22 GB | TB 2.0 51.5, SWE-V 73.4 | default Qwen: experts in RAM |
| Qwen3.8-27B | dense | ~18 GB | TB 2.1 73.0 | untested here (download failed its checksum); dense, expect single-digit tok/s |
| Inkling-2-Mini | MoE, 5.4B effective | ~17-20 GB | TB 2.1 71.6 *in pi 0.83* | **does not load on the 8 GB GPU** with ollama 0.40.19, see below |
| Qwen3.8-Flash-Next | 125B MoE | 47 GB + 28 GB (IQ3) | - | loadable in 91 GB RAM, tight |

TB 2.0 and TB 2.1 scores are not comparable. Independent Qwen3.6-35B-A3B runs in pi on TB 2.0:
36.0% (redhat-et, NVFP4, N=87) and 24.6% +/- 3.2 (little-coder, which extends pi).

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

## Interim results, Qwen3.6-35B-A3B (2026-12-02, ollama 0.40.19)

Incomplete: the run was stopped early. Samples are small; do not rank models or harnesses on them.

Speed: mostly 28-40 tok/s decode, ~210-280 tok/s prefill on larger chunks. Tool calls 3/3.

FizzBuzz, 5 trials each, a model download running alongside, median agent seconds:

| | pi 0.84.1 | pi 1.7.0 |
|---|---|---|
| pi | 5/5, 18.1 | 5/5, 16.1 |
| emacs-pi (startup excluded) | 5/5, 17.0 | 4/5, 14.9 |

Emacs startup adds about 3-5 s. One extra pair on pi 1.7.0, run while the CPU was overloaded, went 1/2 (slow).
Both failures (2 of 12 on 1.7.0, 0 of 10 on 0.84.1) were the **model miscopying the random
working-directory name**: it wrote to and ran from the wrong folder, then reported success.
Cause not established (version or chance). Check which files it wrote.

Terminal-Bench 2.0, pi 1.7.0, hand-picked coding/debugging tasks, one attempt, 3x time limit
(45 min; the standard limit is 15). The oracle passed 9 of 10; `build-cython-ext` is excluded.

| Task | Result | Solving time |
|---|---|---|
| fix-git | pass | 58 s |
| git-leak-recovery | pass | 60 s |
| cobol-modernization | pass, over the standard limit | 1176 s |
| cancel-async-tasks | fail (5 of 6 checks) | 49 s |
| build-cython-ext | excluded (failed; oracle failed too) | 528 s |

So 3 of 4 valid tasks within 45 min, 2 of 4 within 15. Not run or not finished:
kv-store-grpc, polyglot-c-py, headless-terminal, sqlite-db-truncate, pypi-server.

A single `adaptive-rejection-sampler` smoke run timed out in both pi and Claude Code (0.0 each);
package installs during a download, and for pi a shared GPU, make those runs unusable.

Lessons: keep the VPN state fixed and avoid downloads during runs (tasks install packages inside
their time limit), keep other sessions off the model, and give agent setup more time
(`--agent-setup-timeout-multiplier 5`). Harbor installs the latest pi, not your local version.

### Inkling-2-Mini

ollama asks for a 13.8 GB CUDA compute buffer at 64k context, 8.5 GB with batch 64; at 16k the
7.3 GB buffer fits but nothing else does. CPU-only works at 5.8 tok/s. This matches llama.cpp
[#32910](https://github.com/ggml-org/llama.cpp/issues/32910); the proposed fix
[#33256](https://github.com/ggml-org/llama.cpp/pull/33256) was unmerged and is untested here. A
pi-tuned adapter exists ([harness-hub](https://huggingface.co/harness-hub/Inkling-2-Mini-pi-adapted),
self-reported results), blocked by the same bug.

## Interim results, Qwen4-35B-A3B (2026-12-04, ollama 0.40.21)

`qwen4:35b-a3b-q4_K_M` (36 GB), with a 64k-context variant `qwen4-35b-64k`
(`PARAMETER num_ctx 65536`). It needs ollama ≥ 0.40.21. The ollama.com pull
dropped with `unexpected EOF` about every 40–50 minutes. Each retry resumed,
and the download needed 7 tries (~6 h).

| P53 (RTX 4000 8 GB), ~3k-token prompt + 400 decode | Qwen4-35B-A3B | Qwen3.6-35B-A3B |
|---|---|---|
| Placement (`ollama ps`) | 77% CPU / 23% GPU | 5% CPU / 95% GPU |
| Load time | 73 s | 19 s |
| Prefill | 126 tok/s | 243 tok/s |
| Decode | 11 tok/s | 37 tok/s |
| Tool-call test | 3/3 | 3/3 |

On FizzBuzz (`bench/harness-compare.py`, 5 trials), Qwen4 passed 5/5 in each
harness:

- **pi:** median 15.5 s.
- **agent-shell (`emacs-pi`):** median 23.4 s of agent time, or 26.1 s
  including Emacs startup.

Qwen3.6 on pi 1.7.0 had a median of 16.1 s for pi and 14.9 s for emacs-pi.

On this 8 GB card Qwen4 is about 3× slower to decode than Qwen3.6, because
most of its weights stay on the CPU. The n-gram embeddings are likely part of
the reason. Its accuracy on these small checks matches Qwen3.6.

### Terminal-Bench 2.0, five models (pi, 3× time limit)

Each model ran the same 9 tasks once, with a 45-minute limit per task.

- **Run dates:** Qwen4, Nemotron and Inkling ran on 2026-12-06, and Mellum on
  2026-12-07. Qwen3.6's first 4 tasks ran on 2026-12-02 (ollama 0.40.19) and
  its other 5 on 2026-12-06 (0.40.21).
- **Servers:** Qwen4, Nemotron and Qwen3.6 ran on ollama. Inkling and Mellum
  ran on llama.cpp; see the setup notes below.

| Task | Qwen4-35B-A3B | Nemotron 3.5 Lightning | Qwen3.6-35B-A3B | Inkling2 Mini | Satyrn Mellum2.1 |
|---|---|---|---|---|---|
| fix-git | ✅ 2.4 min | ✅ 4.5 min | ✅ 1 min | ❌ timeout | ❌ 4 min |
| git-leak-recovery | ✅ 2.8 min | ✅ 4.6 min | ✅ 1 min | ✅ 10 min | ✅ 3 min |
| pypi-server | ✅ 3.2 min | ❌ timeout | ✅ 3 min | ✅ 7 min | ❌ timeout |
| kv-store-grpc | ✅ 2.4 min | ✅ 3.2 min | ❌ 3.4 min | ✅ 6 min | ❌ timeout |
| headless-terminal | ✅ 6.2 min | ❌ 11 min | ❌ timeout | ✅ 42 min | ❌ 36 min |
| sqlite-db-truncate | ✅ 18 min | ❌ 19 min | ❌ 30 min | ❌ 41 min | ❌ 6 min |
| cobol-modernization | ❌ timeout (45 min) | ✅ 46 min, tests passed at timeout | ✅ 19.6 min | ❌ timeout | ❌ timeout |
| polyglot-c-py | ❌ timeout (46 min) | ❌ timeout | ❌ 34 min | ❌ 30 min | ❌ 16 min |
| cancel-async-tasks | ❌ 8 min | ✅ 5 min | ❌ | ❌ timeout | ✅ 5 min |
| **Passed** | **6/9** | **5/9** | **4/9** | **4/9** | **2/9** |

All five models passed 3/3 tool-call tests. Speeds were measured on a prompt
of about 3k tokens with 400 tokens of output:

| | Mellum | Qwen3.6 | Qwen4 | Inkling |
|---|---|---|---|---|
| Prefill | 1,446 tok/s | 243 tok/s | 126 tok/s | 117 tok/s |
| Decode | 60 tok/s | 37 tok/s | 11 tok/s | 10 tok/s (about 8 in long agent sessions) |

Nemotron decodes at about 20 tok/s.

- **Nemotron:** its results swing more than the Qwens'. It solved some hard
  tasks and missed some easy ones.
- **Inkling:** too slow on this card. Three of its five failures were
  timeouts, including fix-git, which the other models solved in 1–5 min.
- **Mellum:** the fastest model, but with only 2.5B active parameters it
  failed easy tasks quickly or looped until the timeout. Satyrn's fine-tune
  targets Python 3.15 knowledge and has no RL stage in v0.2.0.

This is one trial per task, so treat a gap of 1–2 tasks as a lead, not a firm
result. Raw jobs are in `/mnt/data/pi_sandbox-run-20261202/jobs-coding/`.

### Setup notes: Inkling and Mellum on llama.cpp (P53)

The CUDA 12.3 toolkit wouldn't configure with this machine's compilers, and
CUDA 12.9 fails on the newer glibc headers of Ubuntu 26.04 (`mathcalls.h:
error: exception`). The fix needs no system change:

1. Make a local copy of CUDA 12.9, with `bin/` and `include/` copied and the
   other directories linked.
2. In the copy's `crt/math_functions.h`, add `noexcept (true)` to the
   declarations of `sinpi`, `sinpif`, `cospi`, `cospif`, `rsqrt` and `rsqrtf`.
3. Build with g++-14:

```bash
cmake -S llama.cpp -B llama.cpp/build -DGGML_CUDA=ON -DCMAKE_CUDA_ARCHITECTURES=75 \
  -DCUDAToolkit_ROOT=$CUDA_LOCAL -DCMAKE_CUDA_COMPILER=$CUDA_LOCAL/bin/nvcc \
  -DCMAKE_CUDA_HOST_COMPILER=/usr/bin/g++-14 -DCMAKE_C_COMPILER=gcc-14 -DCMAKE_CXX_COMPILER=g++-14
cmake --build llama.cpp/build -j16 --target llama-server llama-bench
```

**Inkling** (`unsloth/Inkling-2-Mini-GGUF`, `UD-Q4_K_M`, 16.6 GB):

- **Fix needed:** it requires llama.cpp PR #33256 (commit `cebe437`).
  Mainline asks for a 5.5–6.8 GB buffer for the looped layers at any
  micro-batch, so it runs out of memory on 8 GB.
- **Best short-context split:** `-ncmoe 16`, at 13.7 tok/s.
- **For 64k context:** use `-ncmoe 20` with an 8-bit KV cache:

```bash
llama-server -m Inkling-2-Mini-UD-Q4_K_M.gguf -ngl 99 -ncmoe 20 -ub 256 -fa on \
  -c 65536 -ctk q8_0 -ctv q8_0 --jinja
```

**Mellum** (`satyrn-ai/Mellum2.1-12B-A2.5B-Thinking-v0.2.0-GGUF`, Q4_K_M,
8 GB) runs on mainline llama.cpp and uses 7.1 GB of the GPU:

```bash
llama-server -m Mellum2.1-12B-A2.5B-Thinking.Q4_K_M.gguf -ngl 99 -ncmoe 8 -fa on -c 65536 --jinja
```

For Terminal-Bench, bind the server to `--host 172.17.0.1 --port 8080` and run
`ENDPOINT=http://172.17.0.1:8080 bench/terminal-bench.sh pi <alias> …`.

## Recommended models (P53, 8 GB GPU, as of 2026-12-07)

| Use case | Model (pi id) | Why |
|---|---|---|
| Everyday interactive work in Emacs (`SPC o p`) | `local-ollama/qwen3.6-35b-64k` | Fits on the GPU at 37 tok/s with a 19 s load. Reliable on short edits, git chores and small scripts. |
| Harder multi-step coding you can leave running (`SPC o M`) | `local-ollama/qwen4-35b-64k` | Best score: 6/9 Terminal-Bench tasks, at 11 tok/s and a 73 s load. Needs ollama ≥ 0.40.21. |
| Long tasks under a deadline | `local-ollama/qwen3.6-35b-64k` | Qwen4 ran out of time on both long tasks. Qwen3.6 finished cobol-modernization in 20 min. |
| Second opinion when the Qwens get stuck | `local-ollama/nemotron-3.5-lightning-64k` | 5/9 at about 20 tok/s. It passed cobol-modernization and cancel-async-tasks, which Qwen4 failed, but timed out on pypi-server, which both Qwens solved in 3 min. Earlier runs: reliable executor, weaker analyst. |

Not recommended here:

- **Inkling2 Mini:** 4/9. It needs an unmerged llama.cpp fix and gets about
  8 tok/s on this card, so it timed out even on easy tasks. Qwen4 is as fast
  and passed more.
- **Satyrn Mellum2.1-12B-A2.5B v0.2.0:** 2/9. It's very fast, at 60 tok/s,
  but too weak for agent work. It might suit quick Python questions; that
  wasn't tested.
- **Qwen3.8-27B and its Satyrn fine-tune:** dense and slow on this machine,
  and the base model scored 5.6 on Terminal-Bench 4.1. Not tested.
- **Poolside Laguna-S-2.1 (cited in Mozilla's llamafile notes):** 118B MoE
  with 8B active, about 65–70 GB, and mostly on the CPU here. Expected to be
  the slowest. Not tested.

The Emacs default stays Qwen3.6. Pick Qwen4 from `SPC o M`.
