# Weak-Instrument-Robust Inference: data and setup

Tests and confidence sets for the coefficient of one endogenous regressor that stay valid when the instruments are weak.

*Open the sample data from File > Open > Data Library > Instrumental Variables Family; the library lists each data set by the bold name below.*

## Sample data

| Field | Set to |
|---|---|
| Dataset | **Simulated weak instruments** |
| Outcome | y |
| Endogenous regressor | x |
| Excluded instruments | z1, z2, z3 |
| Exogenous controls | w |
| Standard Errors | Robust (HC1) |

The first-stage F is about 5. The true coefficient is 0.5; the conventional 2SLS interval is too narrow, the robust sets are wider.

### Weak-Instrument-Robust Inference: method notes

#### What it does

With weak instruments the usual 2SLS t test and interval are unreliable. The tests here keep their size whatever the instrument strength. The confidence set is every coefficient value that the test does not reject.

#### Tests

- **Anderson-Rubin (AR)**: tests that the instruments are uncorrelated with y - b x. Valid under weak identification and robust to which instruments are weak, but loses power when there are many instruments.
- **Kleibergen (K)**: a score test with one degree of freedom; more powerful than AR with many instruments but can lose power at some coefficient values, producing odd sets.
- **Conditional likelihood ratio (CLR)**: combines AR and K; its p-value is computed conditional on the rank statistic. It is the usual recommendation with heteroskedastic or clustered errors as well, using the same conditional p-value function as an approximation.

#### Options

- **Hypothesised coefficient**: the value tested in the first table.
- **Standard Errors**: classical, robust or cluster-robust moment covariances (the small-sample option affects only the 2SLS Wald interval).
- **Grid half-width**: the sets are found by evaluating the tests on a grid around the 2SLS estimate; widen the grid if a bound is shown as Inf.

#### Limits

One endogenous regressor only. The sets can be wide, disjoint or unbounded; that is information about weak identification, not an error. tF adjustments are not included.
