"""Short explanations shown with each plot and table: what it is and why it is there."""

EXPLAINERS = {
    "summary_table": (
        "Summary by species",
        "One row per species: how many birds were measured and their average bill, "
        "flipper and body size. It is the first look at the data, to see how balanced "
        "the three groups are and whether the species differ enough in size for a "
        "model to tell them apart.",
    ),
    "bill_plot": (
        "Bill length and depth by species",
        "Each dot is one penguin, placed by the length and depth of its bill. The "
        "three species form three separate clouds, which is why two simple "
        "measurements already go a long way towards identifying a bird, and why a "
        "simple model is worth trying first.",
    ),
    "flipper_plot": (
        "Flipper length by species",
        "The spread of flipper lengths within each species. Gentoo stand clearly "
        "apart, while Adelie and Chinstrap overlap. This shows which pair of species "
        "a model is most likely to confuse, and that flipper length alone is not enough.",
    ),
    "comparison_table": (
        "Model comparison (table)",
        "The score of each model at predicting species, best first. Macro F1 gives "
        "each species equal weight, so the rarer Chinstrap counts as much as Adelie. "
        "The value after ± is how much the score varied across the five test folds; "
        "a gap between two models smaller than that is not a real difference.",
    ),
    "comparison_plot": (
        "Model comparison (plot)",
        "The same scores as a picture. The majority-class model ignores the "
        "measurements and always answers Adelie; it marks the floor any useful model "
        "must clear. Logistic regression and gradient boosting both land near the "
        "top, so the simpler one is the sensible choice.",
    ),
}
