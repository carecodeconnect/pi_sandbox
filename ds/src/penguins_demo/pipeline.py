"""Learners for the penguins species problem, declared as skrub DataOps graphs.

Each function returns an unfitted learner. The data directory is a named source, so
the same graph runs on the full table, a smoke-test slice or a container copy.
Cross-validation is 5 shuffled folds with a fixed seed: the table is sorted by
species, so unshuffled folds would leave a species out of training.
"""

import skrub
from sklearn.dummy import DummyClassifier
from sklearn.ensemble import HistGradientBoostingClassifier
from sklearn.linear_model import LogisticRegression
from sklearn.model_selection import KFold

from penguins_demo.data import TARGET_COL, load_raw

N_SPLITS = 5
SEED = 0


def _features_and_target(data_dir_preview=None):
    """Source, feature table (marked X, with the locked folds) and target (marked y)."""
    data_dir = (
        skrub.var("data_dir", value=str(data_dir_preview))
        if data_dir_preview is not None
        else skrub.var("data_dir")
    )
    data = data_dir.skb.apply_func(load_raw)
    X = data.drop(TARGET_COL).skb.mark_as_X(
        cv=KFold(n_splits=N_SPLITS, shuffle=True, random_state=SEED)
    )
    y = data[TARGET_COL].skb.mark_as_y()
    return X, y


def _with_macro_f1(predictions):
    """Attach the comparison metric: F1 averaged over the three species."""
    return predictions.skb.with_scoring("f1_macro", name="macro_f1")


def build_learner(data_dir_preview=None):
    """Baseline: always predict the most frequent species, ignoring every feature."""
    X, y = _features_and_target(data_dir_preview)
    predictions = X.skb.apply(DummyClassifier(strategy="most_frequent"), y=y)
    return _with_macro_f1(predictions).skb.make_learner()


def build_logistic_learner(data_dir_preview=None):
    """Logistic regression on all features, with skrub's default tabular preparation."""
    X, y = _features_and_target(data_dir_preview)
    model = skrub.tabular_pipeline(LogisticRegression(max_iter=1000))
    predictions = X.skb.apply(model, y=y)
    return _with_macro_f1(predictions).skb.make_learner()


def build_boosting_learner(data_dir_preview=None):
    """Histogram gradient boosting on all features, with skrub's default preparation."""
    X, y = _features_and_target(data_dir_preview)
    model = skrub.tabular_pipeline(HistGradientBoostingClassifier(random_state=SEED))
    predictions = X.skb.apply(model, y=y)
    return _with_macro_f1(predictions).skb.make_learner()
