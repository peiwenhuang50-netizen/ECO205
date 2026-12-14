# Education and Income

**Beyond the Classroom, Beyond the Paycheck — Comparing the Economic Value of Professional and Doctoral Degrees**

An ECO205 group coursework project completed on 13 December 2026. The project uses US American Community Survey microdata to examine income differences across bachelor's, master's, professional and doctoral degree holders.

[Read the final report](reports/Final_Report.pdf) / [Word report](reports/Final_Report.docx) / [Stata analysis](Education&Income.do) / [Regression output](results/stata_output.txt)

## Research questions

- Are advanced degrees associated with higher personal income after controlling for demographic characteristics and state?
- Do income gaps relative to bachelor's degree holders vary by age or sex?
- How do professional and doctoral degree holders compare directly?

## Data and methods

The final estimation sample contains 12,669 employed adults aged 25–64 with at least a bachelor's degree and positive total personal income. It includes 838 professional degree holders and 637 doctoral degree holders.

The analysis estimates twelve OLS specifications with heteroskedasticity-robust standard errors. D1–D6 use degree indicators with bachelor's degrees as the reference category. C1–C6 use assigned schooling years of 16, 18, 19 and 22 for the four degree groups. Extensions introduce quadratic age terms and interactions with age or sex. Direct coefficient comparisons use Stata's linear-combination and hypothesis tests.

The included CSV is the project's 15,000-observation analysis input. It is a derived extract from the 2024 ACS 1-Year PUMS. The full raw ACS files are excluded.

## Selected findings

| Result from the final report | Estimate |
| --- | --- |
| Master's versus bachelor's, D3 | 23.6% higher conditional geometric mean personal income |
| Professional versus bachelor's, D3 | 75.1% higher |
| Doctoral versus bachelor's, D3 | 43.5% higher |
| Professional minus doctoral log income, D3 | 0.1991, 95% CI [0.1028, 0.2954], p < 0.001 |
| Professional versus doctoral income, D3 | Approximately 22.0% higher |
| Variation in the professional–doctoral gap with age, D5 | p = 0.2919 |
| Variation in the professional–doctoral gap by sex, D6 | p = 0.0935 |

The two direct heterogeneity tests do not reject equality at the 5% level. Professional and doctoral degrees are broad ACS categories. The dataset does not isolate MD and PhD holders specifically. The estimates describe conditional associations and do not establish causal effects or net educational investment returns.

![Professional versus doctoral degree estimates](figures/Figure_3_3_Degree_Gap.png)

## Repository contents

- Education&Income.do contains the full analysis and figure code from Appendix A of the final report.
- ACS_2024_Final_15000.csv is the derived input sample.
- reports/ contains the final paper in Word and PDF formats.
- results/stata_output.txt preserves Appendix B's regression and test output.
- figures/ contains the four figures embedded in the final paper.

The public report preserves the final paper's body and references. Course submission forms, student identifiers, signature images and the marking sheet have been removed. The code and regression appendix are provided as separate files. This is a group project, presented with its coursework context.

## Run the analysis

The final coursework used Stata 19.5 and the community-contributed coefplot command. Open Stata in this repository's root directory. If needed, install the plotting dependency once:

    ssc install coefplot

Then run:

    do "Education&Income.do"

The do-file creates the figures directory and exports four PNG files. Numerical outputs archived here come from the final coursework appendix. This portfolio update has not rerun the models.

The report retains the original literature references. For the underlying survey, see the [US Census Bureau ACS PUMS documentation](https://www.census.gov/programs-surveys/acs/microdata/documentation.html).
