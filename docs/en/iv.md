# IV Regression: data and setup

Estimates the effect of one or more endogenous regressors on an outcome, using excluded instruments that move the regressors but affect the outcome only through them.

*Open the sample data from File > Open > Data Library > Instrumental Variables Family; the library lists each data set by the bold name below.*

## Sample data 1: cigarette demand

| Field | Set to |
|---|---|
| Dataset | **Cigarette demand (Stock and Watson)** |
| Outcome | lq |
| Endogenous regressors | lp |
| Excluded instruments | tdiff, tax_r |
| Exogenous controls | li |
| Standard Errors | Robust (HC1) |

Expected: the price elasticity is -1.277 with robust s.e. 0.250, the robust first-stage F is about 210, and the overidentification test does not reject (Hansen J = 0.361, p = 0.548).

## Sample data 2: returns to schooling

| Field | Set to |
|---|---|
| Dataset | **College distance and wages** |
| Outcome | wage |
| Endogenous regressors | education |
| Excluded instruments | distance, tuition |
| Exogenous controls | gender, ethnicity (Nominal), unemp |
| Standard Errors | Robust (HC1) |

Expected: the IV estimate of the return to a year of education is 0.915 (robust s.e. 0.163) against 0.0055 for OLS, and the Hansen J test rejects strongly (J = 111.6): at least one of the two instruments is not valid for this outcome.

## Data layout

One row per observation. Outcome, endogenous regressors and instruments must be numeric. Controls may be numeric or nominal (nominal variables become dummies). Absorbed fixed effects and cluster variables may be nominal, ID or numeric.

- You need at least as many excluded instruments as endogenous regressors.
- Rows with a missing value in any used variable are dropped and counted.
- Weights are analytic weights (as in Stata's *aweight*): rescaling them changes nothing.

### IV Regression: method notes

#### What it does

Instrumental-variable regression estimates the coefficients of endogenous regressors using excluded instruments. The table of second-stage estimates shows the endogenous regressors and, if ticked, the controls. With one binary instrument for a binary treatment, the estimate is a local average treatment effect for compliers.

#### Options

- **Estimator**: 2SLS; LIML (less biased with many or weak instruments); Fuller with parameter alpha (alpha = 1 is the usual choice); a general k-class (k = 1 is 2SLS, k = 0 is OLS); two-step efficient GMM (needs robust or cluster-robust errors).
- **Standard Errors**: classical; robust (HC1); cluster-robust on the first cluster variable; two-way cluster-robust using both. With few clusters (about 30 or fewer) cluster-robust errors can be unreliable.
- **Small-Sample Corrections**: on, the variance is scaled as in Stata's *small* option and tests use t and F distributions; off, large-sample normal and chi-square.
- **Absorbed fixed effects**: one or two sets, removed by within transformation; their degrees of freedom are counted except when nested in the first cluster variable.
- **Weights**: analytic weights.

#### How to read the results

- **OLS compared with IV**: a large difference suggests the regressor is endogenous (or the instrument is weak or invalid).
- **First stage**: F tests the excluded instruments jointly. Below about 10 the instruments are weak and 2SLS can be badly biased; use the weak-instrument-robust analyses (planned) or LIML/Fuller.
- **Overidentification test**: Sargan with classical errors, Hansen J with robust or cluster errors. Rejection says that at least one instrument is invalid or the effects differ across instruments; it cannot say which. It is shown only when there are more instruments than endogenous regressors and, for cluster errors, more clusters than instruments.

#### Limits

Instrument validity (independence and the exclusion restriction) cannot be tested, only probed. Not included yet: weak-instrument-robust confidence sets, Kleibergen-Paap and effective F statistics, endogeneity tests and sensitivity to exclusion-restriction violations.
