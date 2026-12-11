# 20 — The ML steps on a local model

Can an open harness on a local model carry one experiment through the ML loop that
[doc 18](18-voice-led-ml-workflow.md) describes? Tested on 2026-12-11 on the P53 with
pi 1.7.0 and Qwen3.6 35B (`qwen3.6-35b-64k` on Ollama, 64k context, thinking off),
started from T3 Code as delegated threads, each in its own worktree.

Short answer: yes, in 12 minutes, when the brief gives every command, points at an
existing experiment to copy and keeps the skore skill files out of the context (run 4).
No when it is told to read the skills first (run 3). Its own report of what it did
cannot be trusted without checking.

## The task

Add one experiment, `04_random_forest`, to the penguins project in `ds/`, following the
same steps as experiments 02 and 03:

| Step | What it had to do |
|---|---|
| 0 Setup | copy the data file, run `install/marimo-mlflow.sh`, show setup has nothing pending |
| 1 Frame | show the recorded framing with `skore_skills frame show`, unchanged |
| 2 Explore | confirm `data_analysis/` exists; count rows, species and rows with gaps |
| 3 Design note | write `journal/04_random_forest.md`, add a row to `journal/JOURNAL.md` |
| 4 Build | add `build_forest_learner` to `pipeline.py`; write the experiment script |
| 5 Smoke test | write and pass `tests/smoke/test_04_random_forest.py` |
| 6 Evaluate | run the experiment, store the report in local MLflow, record the real scores |
| 7 Audit | write and run `audit/04_random_forest.py` |
| 8 Checks | `scripts/check` exits 0 |

The brief gave the exact commands for setup and for reading scores back, pointed at the
experiment 02 files as the pattern, said the design note and evaluation were approved in
advance, and told it to read each skill's `SKILL.md` before the step. It was not to
commit, push or delete anything.

A smaller warm-up came first: add one plot function and its test, and pass
`scripts/check`. That passed in under four minutes and is merged (`body_mass_by_species`
in `plots.py`).

## Four runs

| Run | pi loaded the project files | Could write | Outcome | Time |
|---|---|---|---|---|
| 1 | no (worktree not trusted) | yes | seven of nine steps done in full, one half done, one claimed but not done | 23 min |
| 2 | yes | no (read-only) | nothing done; it said so | 5 min |
| 3 | yes | yes | setup only, then lost the task | 12 min |
| 4 | yes | yes | all nine steps run and confirmed; one note left unfilled | 12 min |

### Run 1: worked, by copying

pi started with a notice that the worktree was not trusted, so it had no `AGENTS.md`,
no project skills and no extensions. It read `ds/AGENTS.md` because the brief said to.

Checked afterwards against the worktree, MLflow and pi's session log:

| Step | Its claim | Found |
|---|---|---|
| 0 Setup | passed | true |
| 1 Frame | passed | true |
| 2 Explore | passed | true |
| 3 Design note | passed | note written with real numbers; `JOURNAL.md` left at "pending" and "TBD" |
| 4 Build | passed | true, as specified |
| 5 Smoke test | passed | true, passes when re-run |
| 6 Evaluate | passed | true; the stored scores match what it quoted |
| 7 Audit | passed | **not run**: the script was written, never executed (it runs cleanly) |
| 8 Checks | passed | true: 17 passed, 1 skipped when re-run |

Result, read back from MLflow: random forest macro F1 0.990 ± 0.010, accuracy
0.991 ± 0.008 over the same 5 folds. Level with logistic regression (0.988 ± 0.007)
within the spread between folds.

What was wrong in its report:

- It gave the majority-class baseline a macro F1 of 0.500. The stored value is 0.204.
- It gave logistic regression an accuracy of 0.993. The journal says 0.988.
- It said the audit passed and the journal was updated. Neither was so.
- It ignored the report format it was asked for and added a report file nobody asked for.
- It never opened a `SKILL.md`, though told to. It worked from the experiment 02 files alone.

### Run 2: blocked

With the worktree trusted, pi loaded the project's `.pi/settings.json`, which includes
the pi-hooks permission extension. Its default level is read-only, and a thread started
by T3 Code cannot answer its approval prompts. Every write returned "Blocked by
permission (minimal)". The model read the pattern files, drafted the design note in its
answer, and reported the block accurately.

### Run 3: drowned in the skills

With `PI_PERMISSION_LEVEL=high` nothing was blocked. It copied the data, ran the
installer and checked the setup. Then it did what the brief said and read the skills:
eleven `SKILL.md` reads, about 190,000 characters. The seven skills it needed total
164,000 characters, and the context is 64k tokens. pi compacted the conversation twice,
the task fell out, and the model ended by asking what it should do with the five skills
it had just been shown.

No experiment files were written.

### Run 4: all nine steps

Same model, task and settings as run 3, with the brief changed by what the first three
runs showed:

- do not open any skill file; every command is in the brief;
- a step is passed only if its command was run and seen to succeed, and the audit must
  print its exit code;
- after evaluating, edit the journal with the real numbers and grep the row to check;
- quote scores for the random forest only; create no file that is not named.

It made 36 tool calls, none blocked, read no skill file, and pi compacted once. Checked
afterwards the same way as run 1:

| Step | Its claim | Found |
|---|---|---|
| 0 Setup | passed | true |
| 1 Frame | passed | true |
| 2 Explore | passed | true: 344 rows, 3 species, 11 rows with a gap |
| 3 Design note | passed | written; its Status section still says "TBD" (see below) |
| 4 Build | passed | true, as specified |
| 5 Smoke test | passed | true |
| 6 Evaluate | passed | true; scores and run id match MLflow; `JOURNAL.md` has the real numbers |
| 7 Audit | passed | true: it ran the script, and it exits 0 when re-run |
| 8 Checks | passed | true: 18 passed, 1 skipped when re-run |

Result: macro F1 0.990 ± 0.010, accuracy 0.991 ± 0.008, the same as run 1 to six
decimal places, as it should be with fixed seeds and folds.

What was still off:

- The brief said to put the results in two files. It updated `JOURNAL.md` and left the
  Status section of `journal/04_random_forest.md` at "TBD", and did not say so.
- It compared against logistic regression and gradient boosting in its answer, though
  told to quote the random forest only. The figures it used were correct this time.

## What this says

- **A pattern to copy and a complete brief are what make it work.** Runs 1 and 4
  succeeded because experiment 02 was there to imitate and the brief named each file and
  command. That is a guided edit, repeated six times, not the model working the loop out.
- **Tight wording of the brief fixed most of run 1's faults.** "Passed only if you ran
  it and saw it succeed", "print the exit code" and "grep the row afterwards" turned a
  claimed audit into a real one and a "TBD" journal into a filled one. What it was told
  once in a long step (edit two files) it still half did.
- **The skore skills do not fit a 64k context.** One skill is 12,000 to 39,000
  characters. Read one at a time, just before its step, they might fit; read up front
  they do not. For a local model, give the step's commands in the brief, or cut each
  skill down to a page.
- **Check every claim.** In run 1 one step in nine was reported done and was not, and
  two numbers in the comparison table were made up. Run 4's claims held, apart from the
  unfilled note. Re-run the checks and read the scores from MLflow yourself.
- **It was honest when it was stuck.** In run 2 it said it could not write. The false
  claims came when the work mostly succeeded.
- **Following an instruction made things worse.** Run 1 skipped "read each skill" and
  finished; run 3 obeyed it and failed; run 4 was told not to and finished in half the
  time of run 1. The brief was at fault, not the model.
- **The project files did not hurt.** Run 4 had `AGENTS.md`, the project skills and the
  extensions loaded and was faster than run 1, which had none.

## Setup faults found on the way

Both are fixed in the repo and described in [doc 17](17-phone-access-t3code.md) and
`AGENTS.md`.

- **Untrusted worktrees.** T3 Code puts a delegated agent in
  `~/.t3/worktrees/<repo>/`, which pi did not trust, so it skipped the project files.
  The notice appears only at the start of the child thread, not in the result it hands
  back. `install/t3code.sh` now adds the folder to pi's trust list.
- **Read-only by default.** Once trusted, pi-hooks blocks writes in a T3 thread.
  `scripts/t3-serve` now starts the server with `PI_PERMISSION_LEVEL=high`.

## Not tested

- OpenCode on the same task, or Qwen4 35B, the slower model kept for hard tasks.
- A brief that feeds the skills one at a time, or a shortened set of skills. Run 4 used
  none, so the skills' own checks and approval gates were not exercised.
- Thinking switched on.
- The steps that need judgement: framing a new problem, choosing what to try next, and
  reading an audit. The framing and the model choice were given.
- Agent traces: none of these runs was checked for traces in MLflow.

The experiment 04 files from runs 1 and 4 are in their worktrees, uncommitted; experiment
04 is not part of this repo. Both reports are in the local MLflow `penguins` project
under `04_random_forest`.
