# Compare IV Estimators: data and setup

Runs several estimators on the same data and shows them side by side.

*Open the sample data from File > Open > Data Library > Instrumental Variables Family; the library lists each data set by the bold name below.*

## Sample data

| Field | Set to |
|---|---|
| Dataset | **Simulated weak instruments** |
| Outcome | y |
| Endogenous regressors | x |
| Excluded instruments | z1, z2, z3 |
| Exogenous controls | w |
| Standard Errors | Robust (HC1) |

With weak instruments 2SLS is pulled towards OLS and LIML and Fuller differ from it; with the true coefficient 0.5 the estimators spread out.

### Compare IV Estimators: method notes

#### What it does

Estimates the same equation with OLS, 2SLS, LIML, Fuller (modified LIML) and optionally two-step GMM, with the chosen standard errors, and reports the endogenous coefficients and intervals in a table and a forest plot.

#### How to read it

- OLS versus IV: a large gap suggests endogeneity (or invalid or weak instruments).
- 2SLS versus LIML and Fuller: LIML and Fuller are less biased with many or weak instruments; a large gap warns that the instruments are weak.
- The last column gives the overidentification test of each IV estimator where it is defined (2SLS and two-step GMM).
