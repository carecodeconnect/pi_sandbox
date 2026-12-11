---
name: build-statistical-harness
description: "Build a statistical harness for one specific kind of data science work (for example calibrated multi-label classification, survival models, A/B tests, demand forecasting) from cited best practice. Use when starting a project in a domain the general skore skills do not cover in depth, or when the user asks for a harness, guardrails or checks for a particular statistical use case."
---

A harness for one kind of work is built from two sources, in this order:

- **(a) Existing harnesses, as the template.** The skore skills (tabular ML), and the
  statistical skill sets `install/stats-skills.sh` adds (PyMC modelling, priors and
  diagnostics; a statistical-methodology skill; data quality, assumptions log, A/B
  tests). Their steps, checks and report shapes are the best-practice skeleton: reuse
  them, do not rewrite them.
- **(b) A review of the R, Python and statistics books and articles in your own library**
  for this use case: what the field says about its reference standard, metrics, split,
  calibration, uncertainty and drift, and which functions in R and Python implement each
  check. This fills the template with rules the general skills do not know.

Method and sources: `docs/22-statistical-harnesses.md`.

**Every rule must cite a source**, or be marked as the project's own proposal. A rule
nobody can trace is a habit, not a harness.

## Inputs

1. The use case in one sentence, and the brief or spec if there is one. The brief wins
   over anything this skill produces.
2. The existing harnesses: `ds/AGENTS.md`, the skore skills, the skills from
   `install/stats-skills.sh`, and `ds_checks`.
3. A cited review of the use case from your library of R, Python and statistics books
   and articles (a retrieval service that returns verified quotes), or written by hand.
   Each finding needs a source and page.

## Steps

0. **Start from the template.** List the steps of the skore skills and of the
   installed statistical skills that apply, and what each leaves on disk. That list is
   the harness skeleton; the review below adds to it and never replaces a step.
1. **Ask the library review the standard questions**, and ask for the R and Python
   implementation of each check (package, function, a worked call). Skip any the brief already settles:
   - What is the reference standard, and how reliable is it (agreement between experts)?
   - Which metrics fit the decision the model supports, and which mislead?
   - How must the data be split (time, site, group) so validation is external?
   - Which calibration checks, and with how much data per label?
   - How is uncertainty reported (bootstrap intervals, conformal sets)?
   - What drifts after deployment, and how is it detected when labels arrive late?
   - What does the archive not cover? Gaps are findings.
2. **Write `harness/practices.toml`** from `harness/practices.template.toml`: one entry per
   practice, with the rule, the source and page, the stage it applies to (frame,
   explore, design, evaluate, audit, monitor) and how it is enforced:
   - `check`: code that fails or flags (a function in `ds_checks` or the project);
   - `decision`: a row the framing step must fill in the journal;
   - `report`: a number or plot every evaluation must include;
   - `review`: a question the independent review must answer.
3. **Map each practice onto the loop.** Decisions go into the framing table, reports
   into the evaluation step, checks into `scripts/check` or the audit, review questions
   into the `leakage-review` skill's list. Prefer an existing check (`ds_checks.calibration`,
   `ds_checks.leakage_scan`) to a new one.
4. **Write acceptance scenarios** in plain language (`tests/acceptance/`), one per
   `check` practice, so a reviewer who does not read code can see what is enforced.
5. **Test the harness, not only the model.** Run the same task with and without the
   harness, on the project data and on a trap dataset that breaks one practice
   (`ds_checks.traps`), and record which failures each run catches. PyMC Labs found a
   domain skill raised working models from 60% to 93% of runs; measure your own.
6. **List the gaps** the review found as open questions in the journal, for the domain
   expert.

## Output

`harness/practices.toml`, the journal rows, the wired checks, the acceptance scenarios
and a short `harness/README.md`: what the harness enforces, its sources, and what it
does not cover.
