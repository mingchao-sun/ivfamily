# Plausibly Exogenous Instruments: data and setup

Shows how far the exclusion restriction can fail before the conclusion changes.

*Open the sample data from File > Open > Data Library > Instrumental Variables Family; the library lists each data set by the bold name below.*

## Sample data

| Field | Set to |
|---|---|
| Dataset | **Cigarette demand (Stock and Watson)** |
| Outcome | lq |
| Endogenous regressors | lp |
| Excluded instruments | tdiff, tax_r |
| Exogenous controls | li |
| Standard Errors | Robust (HC1) |
| delta | 0.05 |

Expected: the 2SLS estimate is -1.277; with direct effects up to 0.05 per instrument the union interval is [-7.00, 4.76]; the tipping delta is 0.0074.

### Plausibly Exogenous Instruments: method notes

#### What it does

The exclusion restriction says the instruments affect the outcome only through the endogenous regressors. If each instrument instead has a direct effect g, the 2SLS coefficient shifts by a known amount per unit of g. Following Conley, Hansen and Rossi (2012) this shows how conclusions change when g is allowed to be non-zero.

#### Results

- **Tipping delta**: the smallest bound on the direct effects (every instrument between -delta and delta) for which the union of confidence intervals contains zero. Judge it against the size of a direct effect you think plausible.
- **Union of confidence intervals**: the union over all direct effects in the box of the confidence intervals, computed at the corners of the box with the chosen standard errors (as the Stata command plausexog does); it widens roughly linearly with delta.
- **Local-to-zero approximation**: direct effects are treated as normal with a given mean and standard deviation; the estimate is shifted by the implied bias and the variance is enlarged. It gives a narrower interval than the union when the prior is informative.

#### Limits

Normal critical values are used. All excluded instruments share the same bound; one endogenous regressor is the usual case but several are reported separately.
