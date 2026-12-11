# 22 — Statistical harnesses for specific kinds of data science work

An agent is a model plus a harness. A *statistical harness* extends the harness with
methodology: it steers the agent toward sound splits, metrics, calibration and
validation, and checks the result (Probabl, *State of Tabular AI Report 2026*, ch. 5).
The skore skills are a general one for tabular ML. This doc covers what exists, and a
proof of concept for building a harness for **one specific kind of work** from cited
best practice, using a searchable library of your own books and papers as the source.

## What exists (December 2026)

**Skill sets for agents**

| Project | Scope | Notes |
|---|---|---|
| [skore-skills](https://github.com/probabl-ai/skore-skills) (Probabl, BSD-3) | Tabular ML: frame, explore, design, build, smoke test, evaluate, audit | The general harness this repo runs (docs/18). |
| [pymc-agent-skills](https://github.com/pymc-devs/pymc-agent-skills) | Bayesian modelling with PyMC and PyTensor | PyMC Labs measured working models in 93% of runs with a modelling skill, 60% without ([post](https://www.pymc-labs.com/blog-posts/improving-ai-agent-performance-with-domain-skills)). |
| [kedro-skills](https://github.com/kedro-org/kedro-skills) | Kedro pipeline conventions | Structure rather than statistics. |
| [data-analytics-skills](https://github.com/nimrodfisher/data-analytics-skills) | Analytics tasks for Claude and Codex | Task recipes; little validation. |
| [agent-skills: data-scientist](https://github.com/magnus919/agent-skills/blob/main/data-scientist/SKILL.md) | Test choice, experimental design, causal inference, regression, Bayesian workflow | Reference files; says it does not make the agent a domain expert. |

Most community "data scientist" skills are general prompts. The ones that measurably
help are narrow and backed by checks.

**Papers**

- Debray and Varoquaux (2026), [We're teaching agents the skills of data science](https://www.probabl.ai/blog/teaching-agents-data-science-skills/): what a statistical harness must do: encode methodology, check, and keep the human on decisions.
- Li et al. (2026), [The Silent Failures in Agentic Data Science](https://arxiv.org/abs/2610.14115): why a harness is needed (docs/21).
- Guo et al. (2024), [DS-Agent](https://arxiv.org/abs/2402.17453): retrieving past solutions (case-based reasoning) as the agent's methodology source.
- Roy et al. (2026), [CEDAR](https://arxiv.org/abs/2601.06606): context engineering for data science agents.
- Liu and Liu (2026), [DS-Lighting](https://arxiv.org/abs/2608.28590): making the harness explicit rather than implicit in prompts.
- [Skill-based Agentic Evaluation for Real-time Data Science Tasks](https://arxiv.org/abs/2609.16487) (2026): evaluating agents by the skills they apply.
- [From Multi-Agent to Single-Agent: When Is Skill Distillation Beneficial?](https://arxiv.org/abs/2604.01608) (2026): when packaging know-how as skills helps.

No paper yet builds a harness *from a literature review* of the use case. That is the
proof of concept below.

## Proof of concept: templates + library → practices → harness

A harness for one kind of work is built from **(a) existing harnesses as the
best-practice template** (skore-skills, and the PyMC, statistical-methodology and
analytics skills from `install/stats-skills.sh`) and **(b) a review of the R, Python and
statistics books and articles in your own library** for the use case, which adds the
rules and the R and Python functions the general skills do not know.

```mermaid
flowchart LR
    T[a. Existing harnesses: skore, PyMC, methodology, analytics skills] --> D
    A[Use case and brief] --> B[Questions: reference standard, metrics, split, calibration, uncertainty, drift, R and Python functions]
    B --> C[b. Library review of R, Python and statistics sources: verified quotes]
    C --> D[practices.toml: rule, source, stage, how enforced]
    D --> E1[Journal decisions]
    D --> E2[Evaluation reports]
    D --> E3[Checks in ds_checks]
    D --> E4[Review questions]
    E1 & E2 & E3 & E4 --> F[Run with and without the harness on data and traps]
    F --> G[Gaps as open questions for the domain expert]
```

1. **Source the practices.** Put the use case's books and papers in a retrieval service
   that returns quotes it has checked against the page (any RAG over your own archive
   works; the requirement is that every quote is verified). Ask the standard questions
   in the `build-statistical-harness` skill. The output is a cited review, with a section
   on where sources disagree and what the archive does not cover.
2. **Turn findings into practices.** Each finding becomes one entry in
   `ds/harness/practices.toml` (template: `ds/harness/practices.template.toml`) with the
   rule, its source, the stage and how it is enforced: a `check`, a journal `decision`,
   a `report` every evaluation includes, or a `review` question.
3. **Wire them in.** Checks go into `scripts/check` or the audit, decisions into the
   framing table, reports into evaluation, review questions into `leakage-review`.
   `ds_checks.calibration` is the first use-case check: per-label calibration-in-the-large,
   slope, ECE, Brier, and a flag for labels with too few events to judge.
4. **Measure the harness.** Run the same task with and without it, on the data and on a
   trap that breaks one practice, and count what each run catches.

**Worked example: calibrated multi-label classification reviewed by experts** (coding
documents into a large label set, where a person accepts or rejects each suggestion).
A review of a dozen sources gave, among others: routine labels are not a gold standard,
so measure agreement between experts first; micro-averaged scores hide rare labels;
calibration must be checked per label and most labels have too few events for a precise
curve; random splits are internal validation only; conformal coverage is marginal; drift
must be watched on inputs while labels arrive late. The template holds six of these as
practices, each with its source.

## Status

Proof of concept. The skill, the template and `ds_checks.calibration` (with tests) are
in place; the with-and-without comparison has not been run yet.
