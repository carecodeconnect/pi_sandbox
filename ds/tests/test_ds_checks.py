"""The leakage scan finds the planted traps and leaves a clean table alone."""

import numpy as np
import pandas as pd

from ds_checks.leakage_scan import scan
from ds_checks.traps import make_traps

TRAPS = make_traps(n=600)


def flagged(df: pd.DataFrame, target: str, **kw) -> set[str]:
    return {f.column for f in scan(df, target, **kw)}


def test_flags_a_column_recorded_after_the_outcome():
    assert "refund_issued" in flagged(TRAPS["leaked_target"], "churned")
    assert "tenure" not in flagged(TRAPS["leaked_target"], "churned")


def test_flags_a_spurious_id_that_tracks_the_target():
    assert "ticket_id" in flagged(TRAPS["spurious"], "escalated", threshold=0.85)


def test_leaves_a_clean_table_alone():
    rng = np.random.default_rng(1)
    df = pd.DataFrame({"a": rng.normal(size=400), "b": rng.normal(size=400)})
    df["y"] = (df.a + rng.normal(scale=2, size=400) > 0).astype(int)
    assert flagged(df, "y") == set()


def test_counts_test_rows_that_are_also_in_train():
    df = TRAPS["leaked_target"]
    findings = scan(df.iloc[:400], "churned", test=df.iloc[300:])
    rows = [f for f in findings if f.column == "<rows>"]
    assert rows and abs(rows[0].score - 1 / 3) < 0.01  # 100 of the 300 test rows


def test_traps_carry_their_trap():
    assert TRAPS["imbalance"].fraud.mean() < 0.06
    messy = TRAPS["messy_format"]
    assert {"N/A", "?", "", "-"} & set(messy.bmi)
    assert messy.smoker.str.strip().str.lower().nunique() < messy.smoker.nunique()
