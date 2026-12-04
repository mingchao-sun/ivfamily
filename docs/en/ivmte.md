# Marginal Treatment Effects: data and setup

When people choose the treatment, the effect differs between people and the ones at the margin of choosing differ from the rest. The marginal treatment effect (MTE; Heckman and Vytlacil, 2005) is the average effect for people who are just indifferent between treatment and no treatment, as a function of their unobserved *resistance* u to treatment (u near 0: those who take the treatment even if it is unattractive to most). It needs a binary treatment and instruments that move the propensity to take it over a wide range. The treatment effect parameters (ATE, ATT, ATUT) are averages of the MTE.

*Open the sample data from File > Open > Data Library > Instrumental Variables Family; the library lists each data set by the bold name below.*

## Sample data

| Field | Set to |
|---|---|
| Dataset | **Simulated schooling choice (marginal treatment effects)** |
| Outcome | logwage |
| Binary treatment (0/1) | college |
| Instruments | distance, tuition |
| Covariates | score, female |
| Degree of the polynomial | 1 |
| First stage | Probit |
| Bootstrap samples | 300 |

6,000 people, 54% go to college; returns fall with the unobserved resistance to going (the true marginal effect is 0.45 + 0.10 score - 0.30 times the normal quantile of u, so the true ATE is 0.453, the ATT about 0.65 and the ATUT about 0.22). Expected: the propensity score has mean 0.540 (treated 0.660, untreated 0.398) and ranges from 0.000 to 0.995. ATE 0.455 (s.e. 0.041, interval 0.376 to 0.535), ATT 0.610 (0.068), ATUT 0.274 (0.091), 2SLS 0.498 (0.044). The marginal effect falls from 0.762 at u = 0.05 to 0.626 at 0.25, 0.455 at 0.50, 0.285 at 0.75 and 0.149 at 0.95. Test of essential heterogeneity: chi-square 4.14, p 0.042; of observed heterogeneity: p 0.001. With the degree 2 polynomial: ATE 0.440 (s.e. 0.070), ATT 0.601, ATUT 0.251 and the test of essential heterogeneity has p 0.12: higher degrees are less precise and need more data.

## Data layout

One row per person. The treatment is 0/1 (or two-level text, the second level being treated). Instruments must not affect the outcome except through the treatment and must be unrelated to the unobserved resistance, given the covariates. Rows with missing values are dropped.

### Marginal Treatment Effects: method notes

#### The model

The treatment is taken when the propensity score P(Z, X) exceeds an unobserved resistance U uniformly distributed on (0, 1). The marginal treatment effect MTE(x, u) is the average effect for people with covariates x and resistance u. Under the instrument assumptions it is the derivative of the mean outcome with respect to the propensity score (local instrumental variables). Following the Stata command mtefe, the mean outcome is modelled as E[Y | X, P = p] = X b0 + p X (b1 - b0) + K(p), K(p) a polynomial in p from the power 2 to the power L + 1, so that MTE(x, u) = x (b1 - b0) + k(u) is a polynomial of degree L in u that is the same for all x (separability).

#### Parameters

- **ATE**: the average of the MTE over u from 0.01 to 0.99 at the mean of the covariates. **ATT** and **ATUT**: averages with weights Pr(P > u) / E[P] and Pr(P ≤ u) / (1 - E[P]) at the mean of the covariates among the treated and the untreated (weights p and 1 - p).
- **2SLS** is shown for comparison: it is a weighted average of the marginal effects, with weights that depend on the instruments, and generally differs from the ATE.

#### Inference

A bootstrap of units (or of clusters) repeats the first stage and the second stage; standard errors and normal intervals come from it. The tests are Wald tests with the bootstrap covariance matrix: essential heterogeneity (the coefficients of the polynomial K(p)) and observed heterogeneity (the covariates in b1 - b0). A flat MTE means that all parameters coincide with the 2SLS estimate.

#### Limits

The MTE is identified only over the range of the propensity score; outside the range the curve extrapolates the polynomial (dashed in the plot), and the ATE, ATT and ATUT rely on that extrapolation when the instruments are not strong enough to push the scores close to 0 and 1. Higher degrees are more flexible and less precise. Use strong, valid instruments with a continuous component; the method does not test their validity. Binary treatment only; no sampling weights. The point estimates are those of mtefe for the polynomial model (probit first stage by default); bootstrap standard errors differ from its robust ones, which ignore the first stage.
