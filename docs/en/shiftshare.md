# Shift-Share (Bartik) IV: data and setup

IV regression where the instrument is built from sector-level shocks and each region's exposure to them, with standard errors that allow for the correlation this creates between regions that have similar exposure (Adao, Kolesar and Morales, 2019).

*Open the sample data from File > Open > Data Library > Instrumental Variables Family; the library lists each data set by the bold name below.*

## Sample data: simulated regions and sectors

| Field | Set to |
|---|---|
| Dataset | **Simulated shift-share design** |
| Outcome | y |
| Endogenous regressor | d |
| Region | region |
| Sector (shock) | sector |
| Exposure share | share |
| Shock | shock |
| Controls | x1 |
| Weights | pop |
| Region cluster | state |
| Sector cluster | sector_group |

500 regions, 40 sectors, 8 sectors per region (4,000 rows); the true coefficient is 0.5. Expected: IV coefficient 0.513; standard errors 0.124 (homoskedastic), 0.145 (robust), 0.104 (state clusters), 0.188 (AKM, 8 sector groups) and AKM0 confidence set 0.046 to 1.583; first stage coefficient 0.938 with AKM s.e. 0.065 (F 207); the effective number of sectors is 39.2. OLS is -0.20 because the unobserved regional factor drives both regressor and outcome. The standard errors that ignore the shift-share structure are too small.

## Data layout

**Long form: one row per region and sector** that has a positive exposure share. Illustrative example:

| region | sector | share | shock | y | d |
|---|---|---|---|---|---|
| 1 | 3 | 0.40 | 1.2 | 0.8 | 2.1 |
| 1 | 7 | 0.60 | -0.5 | 0.8 | 2.1 |
| 2 | 3 | 1.00 | 1.2 | -0.3 | 0.4 |

- Region-level variables (outcome, regressor, controls, weights, region cluster) repeat on every row of a region; the shock and the sector cluster repeat on every row of a sector. The module checks this.
- The instrument of region l is the sum over its sectors of share times shock. Sectors with no exposure need no row.
- If the shares do not add up to the same number in every region, tick *Control for the sum of the shares*.
- Rows with missing values are dropped; a region with a missing region-level value is dropped whole.

### Shift-Share (Bartik) IV: method notes

#### What it does

A shift-share instrument combines sector-level shocks g(k) with the exposure shares s(l,k) of each region l: z(l) = sum over k of s(l,k) g(k). The coefficient is estimated by two-stage least squares with z as the instrument for the endogenous regressor, with the controls (and the weights) in both stages. Identification comes either from the exogeneity of the shares (Goldsmith-Pinkham, Sorkin and Swift, 2020) or from the quasi-random assignment of the shocks (Borusyak, Hull and Jaravel, 2022).

#### Standard errors

- **Homoskedastic, robust, region cluster**: treat regions (or clusters of regions) as independent. Regions that load on the same sectors share the same shocks, so their errors are correlated and these standard errors are typically too small.
- **AKM** (Adao, Kolesar and Morales, 2019): the variance is built from sums over sectors of the share-weighted residuals, so it allows the errors of regions with similar exposure to be correlated. Use it for inference. If you give a **sector cluster** (for example a broader industry group), the sums are taken over the groups, which also allows the shock errors of related sectors to be correlated.
- **AKM0**: the confidence set that imposes the null value of the coefficient in the variance; it has better coverage when the instrument is weak and can be unbounded.

#### Options

- **Control for the sum of the shares**: when shares do not add up to one (or to the same number) the instrument also moves with the total exposure; Borusyak et al. recommend controlling for it.
- **Value of the coefficient under the null**: the p-values test this value (default 0); AKM0 imposes it.
- **First stage and reduced form**: the regressions of the endogenous regressor and of the outcome on the instrument, with robust and AKM standard errors; F (AKM) is the squared t statistic of the first stage with the AKM s.e.

#### How to read the results

- Compare the AKM s.e. with the robust s.e.: a much larger AKM s.e. means the shift-share structure matters.
- The **effective number of sectors** is the inverse Herfindahl index of the sector exposure weights. Few effective sectors (say below 20) means the asymptotic approximations may be poor.

#### Limits

One endogenous regressor and one shift-share instrument. Sector-level shocks must be exogenous (or the shares must be); the module does not test this. Results equal the R package ShiftShareSE and the Stata command ivreg_ss.
