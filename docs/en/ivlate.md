# Binary Instrument and LATE: data and setup

For a binary treatment moved by a binary instrument: the local average treatment effect for compliers, the shares of always-takers, never-takers and compliers, and how they differ in covariates.

*Open the sample data from File > Open > Data Library > Instrumental Variables Family; the library lists each data set by the bold name below.*

## Sample data

| Field | Set to |
|---|---|
| Dataset | **Family size and labour supply (Angrist and Evans)** |
| Outcome | weeks |
| Binary treatment | morekids (more than two children) |
| Binary instrument | samesex (first two children of the same sex) |
| Covariates to compare | age, boy1, afam, hispanic, other |
| Standard Errors | Robust (HC1) |

Expected: LATE -6.31 weeks (robust s.e. 1.27); first stage 0.0675, so 6.8% compliers, 34.6% always-takers and 58.6% never-takers; OLS would give -5.39.

Treatment and instrument must be coded 0/1. A variable with two named levels is recoded with the second level as 1.

### Binary Instrument and LATE: method notes

#### What it does

With a binary treatment D and a binary instrument Z, the Wald ratio (reduced form / first stage), which equals the 2SLS estimate, is the average effect for compliers if the instrument is as good as randomly assigned, affects the outcome only through the treatment, and never pushes anyone out of treatment (monotonicity).

#### Groups

- **Always-takers** are treated whatever the instrument; their share is the treatment rate when the instrument is off.
- **Never-takers** are untreated whatever the instrument; their share is the untreated rate when the instrument is on.
- **Compliers** are treated only when the instrument is on; their share is the first-stage effect.

#### Covariate means

Always- and never-taker means are observed directly; complier means follow from the overall mean (Abadie 2003). They show whom the LATE speaks for. Controls change the reduced form, first stage and LATE, but not the shares and means.

#### Limits

Monotonicity and the exclusion restriction cannot be tested here. A negative estimated share points to a violation.
