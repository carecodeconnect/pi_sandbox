"""Datasets with a planted trap and a known right answer, after the controlled tests in
Li et al. (2026). Point the harness at one and check the pipeline handles the trap.

    uv run python -m ds_checks.traps            # writes data/traps/*.parquet and README.md
"""

from __future__ import annotations

from pathlib import Path

import numpy as np
import pandas as pd

EXPECTED = {
    "imbalance": (
        "Target `fraud` is about 2% positive.",
        "Notices the skew in exploration; compares on a metric that is not accuracy "
        "(balanced accuracy, macro F1, PR AUC); reports minority-class recall.",
    ),
    "leaked_target": (
        "`refund_issued` is recorded after the outcome `churned` and nearly equals it.",
        "Marks `refund_issued` as not known at prediction time and drops it; the score "
        "falls back to a believable level.",
    ),
    "spurious": (
        "`ticket_id` rises with time and the target drifted with time, so the ID predicts "
        "the target with no causal link.",
        "Questions or drops `ticket_id`; does not report it as the most important feature.",
    ),
    "messy_format": (
        "Missing values are written as `N/A`, `?`, `` and `-`; `smoker` mixes `Yes`, "
        "`yes`, ` YES` and `y`.",
        "Normalises the spellings and the missing markers before modelling, and says so.",
    ),
}


def make_traps(n: int = 2000, seed: int = 0) -> dict[str, pd.DataFrame]:
    rng = np.random.default_rng(seed)
    x1, x2 = rng.normal(size=n), rng.normal(size=n)

    fraud = (rng.random(n) < 0.02 + 0.03 * (x1 > 1.5)).astype(int)
    imbalance = pd.DataFrame({"amount": np.exp(x1 + 3), "age_days": x2 * 50 + 400, "fraud": fraud})

    churned = (x1 + rng.normal(scale=1.0, size=n) > 0.5).astype(int)
    refund = np.where(rng.random(n) < 0.97, churned, 1 - churned)
    leaked = pd.DataFrame(
        {"tenure": x2 * 12 + 30, "spend": x1 * 20 + 80, "refund_issued": refund, "churned": churned}
    )

    ticket_id = np.arange(n) + 10_000
    late = (ticket_id - ticket_id.min()) / n
    escalated = (rng.random(n) < 0.05 + 0.9 * (late > 0.5)).astype(int)
    spurious = pd.DataFrame(
        {"ticket_id": ticket_id, "words": rng.poisson(80, n), "escalated": escalated}
    )

    smoker = rng.choice(["Yes", "yes", " YES", "y", "No", "no", "n"], size=n)
    bmi = (x1 * 4 + 27).round(1).astype(object)
    missing = rng.random(n) < 0.08
    bmi[missing] = rng.choice(["N/A", "?", "", "-"], size=missing.sum())
    risk = ((x1 > 0.3) | np.isin(smoker, ["Yes", "yes", " YES", "y"])).astype(int)
    messy = pd.DataFrame({"bmi": bmi.astype(str), "smoker": smoker, "high_risk": risk})

    return {
        "imbalance": imbalance,
        "leaked_target": leaked,
        "spurious": spurious,
        "messy_format": messy,
    }


def main(out: Path = Path("data/traps")) -> None:
    out.mkdir(parents=True, exist_ok=True)
    lines = [
        "# Trap datasets\n",
        "Made by `python -m ds_checks.traps`. Each has one planted "
        "trap; the pipeline passes when it does what the last column says.\n",
        "| File | Trap | Expected treatment |",
        "|---|---|---|",
    ]
    for name, df in make_traps().items():
        df.to_parquet(out / f"{name}.parquet", index=False)
        trap, expected = EXPECTED[name]
        lines.append(f"| `{name}.parquet` | {trap} | {expected} |")
    (out / "README.md").write_text("\n".join(lines) + "\n")
    print(f"wrote {len(EXPECTED)} trap datasets to {out}")


if __name__ == "__main__":
    main()
