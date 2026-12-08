# Exploratory data analysis — Palmer penguins

## Dataset at a glance

<iframe src="data_analysis_penguins.html" width="100%" height="640"></iframe>

## Modelling implications

- **Size.** 344 rows, 8 columns, no duplicate rows. With so few rows, a single
  train/test split would be noisy: cross-validation is the candidate scheme.
- **Target balance.** `species` has no missing values: 152 Adelie (44%), 124 Gentoo
  (36%) and 68 Chinstrap (20%). The classes are uneven enough that folds should
  keep the class proportions, and a metric averaged per class is a candidate so
  Chinstrap counts as much as Adelie.

  ![Number of penguins per species](target_distribution.png)

- **Features separate the species well.** Gentoo have longer flippers (mean 217 mm
  against 190 mm for Adelie and 196 mm for Chinstrap), shallower bills (15.0 mm
  against 18.3 and 18.4) and more body mass (5076 g against 3701 and 3733).
  Adelie have shorter bills (38.8 mm against 48.8 for Chinstrap and 47.5 for
  Gentoo). Adelie and Chinstrap overlap on everything except bill length, so that
  pair is where errors are likely. A linear model is a credible baseline.

  ![Measurements by species](bivariate_grid.png)

- **Island is strongly tied to species.** All 68 Chinstrap are on Dream and all 124
  Gentoo on Biscoe; only Adelie live on all three islands (44 Biscoe, 56 Dream,
  52 Torgersen). It is a legitimate feature if the island is known when predicting,
  but it reflects where these birds were sampled.
- **Missing values.** 11 rows are incomplete: `sex` is missing in 11 (6 Adelie,
  5 Gentoo), and 2 of those also lack all four measurements. Imputation is a
  candidate pipeline step; dropping rows is not needed.
- **Scales differ.** Body mass is in thousands of grams and bill depth in tens of
  millimetres, so a linear model is a candidate for scaling.
- **Year** takes three values (2007 to 2009) with the same spread in each species
  and carries no visible signal.
- **Leakage.** No column was flagged: no feature has a missing-value rate that
  differs by class by 50 points or more.

## Open questions

- Is the island known at prediction time, and should a model be allowed to rely
  on it? A model that leans on island would not transfer to other sites.
- Should `year` be a feature at all?
