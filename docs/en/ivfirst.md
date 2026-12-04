# First Stage and Weak Instruments: data and setup

Checks whether the excluded instruments are strong enough to identify the endogenous regressors.

*Open the sample data from File > Open > Data Library > Instrumental Variables Family; the library lists each data set by the bold name below.*

## Sample data

| Field | Set to |
|---|---|
| Dataset | **Simulated two endogenous regressors** |
| Outcome | y |
| Endogenous regressors | x1, x2 |
| Excluded instruments | z1, z2, z3, z4 |
| Exogenous controls | w |
| Standard Errors | Robust (HC1) |

Same variable roles as IV Regression. Rows with missing values are dropped.

### First Stage and Weak Instruments: method notes

#### What it does

Instruments are weak when they explain little of the endogenous regressors once the controls are removed. Weak instruments make 2SLS biased towards OLS and its standard errors and tests unreliable.

#### Statistics

- **F (one regressor at a time)**: Wald test that the excluded instruments are jointly zero in the first stage, using the chosen standard errors. **Partial R2** is the share of the regressor's variation explained by the excluded instruments after the controls.
- **Conditional F (Sanderson-Windmeijer)**: with several endogenous regressors a large joint statistic can hide a regressor that is not separately identified; this F removes the other regressors first.
- **Cragg-Donald Wald F**: the smallest eigenvalue of the first-stage F matrix under homoskedastic errors; equals the first-stage F with one regressor.
- **Kleibergen-Paap rk Wald F**: the analogue allowing heteroskedastic or cluster errors (shown with robust or cluster standard errors). The chi-square version tests underidentification.
- **Effective F (Montiel Olea and Pflueger)**: a heteroskedasticity-robust F for one endogenous regressor whose critical values do not depend on the error structure. The simplified critical values (valid for 2SLS and LIML, 5% level, bias thresholds 5, 10, 20 and 30% of the benchmark) are shown; the sharper 2SLS- and LIML-specific values are not computed.

#### Reduced form

The outcome regressed on the excluded instruments and controls. If the reduced form is weak or zero, an IV estimate is not informative.

#### Limits

Stock-Yogo critical values and weak-instrument-robust confidence sets (Anderson-Rubin, CLR) are not part of this analysis.
