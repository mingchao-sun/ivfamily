# Overidentification and Endogeneity: data and setup

Tests whether the instruments are valid and whether the regressors need instrumenting at all.

*Open the sample data from File > Open > Data Library > Instrumental Variables Family; the library lists each data set by the bold name below.*

## Sample data

| Field | Set to |
|---|---|
| Dataset | **Simulated two endogenous regressors** |
| Outcome | y |
| Endogenous regressors | x1, x2 |
| Excluded instruments | z1, z2, z4 |
| Exogenous controls | w |
| Instruments to test | z3 |
| Standard Errors | Robust (HC1) |

A variable can be in one box only: put the instruments you trust under Excluded instruments and the ones you want to test under Instruments to test; both groups are used as instruments. The same holds for Regressors to test.

The simulated instrument z3 is correlated with the error, so the overidentification test should reject and the C test for z3 should flag it.

### Overidentification and Endogeneity: method notes

#### What it does

- **Sargan / Hansen J**: with more instruments than endogenous regressors, tests that all instruments are valid. Sargan under classical errors, Hansen J (robust to heteroskedasticity or clusters) otherwise.
- **C test (difference in Hansen)**: tests the instruments listed under Instruments to test (they are used as instruments as well) while assuming the others are valid. It needs enough remaining instruments to identify the model.
- **Endogeneity test**: compares the model that treats the chosen regressors as endogenous with one that treats them as exogenous. Rejection says OLS and IV differ systematically. It is the heteroskedasticity-robust version of the Durbin-Wu-Hausman test.
- **Drop each instrument in turn**: a C test per instrument, useful to spot a single suspect instrument.

#### How to read the results

All tests are chi-square tests built as differences of Hansen J statistics and so are never negative. They need the remaining instruments to be valid; a rejection says something is wrong, not which instrument. A test that does not reject is weak evidence of validity, because these tests have low power when the instruments are weak.
