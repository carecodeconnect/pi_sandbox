Feature: Penguin species report
  As someone reviewing the analysis without reading code
  I want the data, the model comparison and the report pages described in plain words
  So that I can agree what "working" means before and after it is built

  Scenario: The data is complete and its gaps are known
    Given the penguin measurements are loaded
    Then there are 344 penguins
    And there are 3 species
    And 11 penguins have a missing value

  Scenario: Every plot and table says what it shows and why
    Given the report has been produced
    Then it contains 3 plots and 2 tables
    And each plot and table has an explanation of at least two sentences

  Scenario: The report can be read on a phone with no connection
    Given the report has been produced
    Then every page fits a phone screen
    And no page loads anything from the internet
    And the single-file report needs no other file

  Scenario: A useful model must beat always guessing the commonest species
    Given the three models have been scored
    Then "Logistic regression" scores higher than "Majority class"
    And "Gradient boosting" scores higher than "Majority class"
    And the best model is listed first in the comparison table
