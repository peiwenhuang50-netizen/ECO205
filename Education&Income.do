* Education and income
* Input: ACS_2024_Final_15000.csv

clear all

* 1. Data
import delimited using "ACS_2024_Final_15000.csv", clear varnames(1) case(lower) encoding("utf-8")

* Sample restrictions
keep if inrange(agep,25,64)
keep if inlist(schl,21,22,23,24)
keep if pincp > 0 & !missing(pincp)

* Create variables
gen master = (schl == 22)
gen professional = (schl == 23)
gen doctorate = (schl == 24)
gen female = (sex == 2) if inlist(sex,1,2)
gen age2 = agep^2
gen ln_income = ln(pincp)
gen disability = (dis == 1) if inlist(dis,1,2)
gen hispanic = inrange(hisp,2,24) if inrange(hisp,1,24)

* Estimated education years (mapping; not observed years)
gen byte edu_years = .
replace edu_years = 16 if schl == 21
replace edu_years = 18 if schl == 22
replace edu_years = 19 if schl == 23
replace edu_years = 22 if schl == 24

* Common sample for all six models
keep if !missing(ln_income,master,professional,doctorate,edu_years,agep,age2,female,disability,rac1p,hispanic,state,employed,esr)
keep if inrange(rac1p,1,9)
keep if employed == 1

assert !missing(ln_income,master,professional,doctorate,edu_years,agep,age2,female,disability,rac1p,hispanic,state)
assert employed == 1
assert pincp > 0 & !missing(pincp)
count

* 2. Regressions

* Method 1: Dummy variables
* D1: Education only
reg ln_income master professional doctorate, vce(robust)
est store D1

* D2: Add age and gender
reg ln_income master professional doctorate c.agep female, vce(robust)
est store D2

* D3: Add other controls
reg ln_income master professional doctorate c.agep female disability i.rac1p hispanic i.state , vce(robust)
est store D3

* Joint test of education dummies
est restore D1
test master professional doctorate
est restore D2
test master professional doctorate
est restore D3
test master professional doctorate

* Results: Dummy models
est table D1 D2 D3, b(%9.4f) se(%9.4f) stats(N r2)

* Income differences relative to bachelor's degree (D3)
est restore D3
nlcom (Master_pct: 100*(exp(_b[master])-1)) ///
      (Professional_pct: 100*(exp(_b[professional])-1)) ///
      (Doctorate_pct: 100*(exp(_b[doctorate])-1))

* Method 2: Estimated education years
* C1: Education years only
reg ln_income c.edu_years, vce(robust)
est store C1

* C2: Add age and gender
reg ln_income c.edu_years c.agep female, vce(robust)
est store C2

* C3: Add other controls
reg ln_income c.edu_years c.agep female disability i.rac1p hispanic i.state, vce(robust)
est store C3

* Test education-years coefficient in each model
est restore C1
test edu_years
est restore C2
test edu_years
est restore C3
test edu_years

* Results: Education-years models
est table C1 C2 C3, b(%9.4f) se(%9.4f) stats(N r2)

* Income change for one additional estimated education year (C3)
est restore C3
nlcom (Education_year_pct: 100*(exp(_b[edu_years])-1))

* Results: All six models
est table D1 D2 D3 C1 C2 C3, b(%9.4f) se(%9.4f) stats(N r2)

* D3: ordinary OLS and variance test; compare with the main file robust result.
reg ln_income master professional doctorate agep female disability i.rac1p hispanic i.state
estimates store D3_OLS
hettest, rhs iid
estimates table D3_OLS D3, keep(master professional doctorate) b(%9.4f) se(%9.4f) stats(N r2)


* C3: ordinary OLS and variance test; compare with the main file robust result.
reg ln_income edu_years agep female disability i.rac1p hispanic i.state
estimates store C3_OLS
hettest, rhs iid
estimates table C3_OLS C3, keep(edu_years) b(%9.4f) se(%9.4f) stats(N r2)

*test age2 

* D4: Quadratic age model (Education Dummies)
reg ln_income master professional doctorate agep c.age2 female disability i.rac1p hispanic i.state, vce(robust)
est store D4

* C4: Quadratic age model (Education Years)
reg ln_income edu_years agep c.age2 female disability i.rac1p hispanic i.state, vce(robust)
est store C4

*interaction

* D5: Education dummy × Age 
reg ln_income ib21.schl##c.agep c.age2 female disability i.rac1p hispanic i.state, vce(robust)
est store D5

* C5: Education years × Age
reg ln_income c.edu_years##c.agep c.age2 female disability i.rac1p hispanic i.state, vce(robust)
est store C5

* D6: Education dummies × Gender
reg ln_income ib21.schl##i.female agep age2 disability i.rac1p hispanic i.state, vce(robust)
est store D6

* C6: Education years × Gender
reg ln_income c.edu_years##i.female agep c.age2 disability i.rac1p hispanic i.state, vce(robust)
est store C6

*Difference between Md & PhD
estimates restore D3
lincom professional - doctorate, level(95)

estimates restore D5
* Does the professional–doctorate gap vary with age?
test 23.schl#c.agep = 24.schl#c.agep

* Compare the two degrees at selected ages
lincom 23.schl - 24.schl ///
    + 30*(23.schl#c.agep - 24.schl#c.agep)

lincom 23.schl - 24.schl ///
    + 40*(23.schl#c.agep - 24.schl#c.agep)

lincom 23.schl - 24.schl ///
    + 50*(23.schl#c.agep - 24.schl#c.agep)
	
* Does the professional–doctorate gap vary with gender?
estimates restore D6
test 23.schl#1.female = 24.schl#1.female

* Section 4.2: Joint tests of the three degree interactions
estimates restore D5
testparm i.schl#c.agep

estimates restore D6
testparm i.schl#i.female

* Section 4.3: Professional degree minus doctorate, controlling for age squared
estimates restore D4
lincom professional - doctorate, level(95)

* Section 4.3: Professional degree minus doctorate within each sex
estimates restore D6
* Men (female = 0)
lincom 23.schl - 24.schl, level(95)
* Women (female = 1)
lincom 23.schl - 24.schl + 23.schl#1.female - 24.schl#1.female, level(95)
*Figure

* Figures for Section 4.1

capture mkdir "figures"

* Left panel: D1–D3
coefplot ///
    (D1, label("D1: Education only") mcolor(navy) ///
        ciopts(lcolor(navy))) ///
    (D2, label("D2: + Age and gender") mcolor(maroon) ///
        ciopts(lcolor(maroon))) ///
    (D3, label("D3: + Other controls") mcolor(forest_green) ///
        ciopts(lcolor(forest_green))), ///
    keep(master professional doctorate) ///
    order(master professional doctorate) ///
    coeflabels( ///
        master = "Master's" ///
        professional = "Professional degree" ///
        doctorate = "Doctorate") ///
    levels(95) ///
    xline(0, lpattern(dash) lcolor(gs10)) ///
    xtitle("Coefficient relative to bachelor's degree") ///
    title("A. Educational attainment: D1-D3") ///
    legend(rows(3) size(small)) ///
    graphregion(color(white)) ///
    name(fig_D123, replace)

* Right panel: C1–C3
coefplot ///
    (C1, label("C1: Education only") mcolor(navy) ///
        ciopts(lcolor(navy))) ///
    (C2, label("C2: + Age and gender") mcolor(maroon) ///
        ciopts(lcolor(maroon))) ///
    (C3, label("C3: + Other controls") mcolor(forest_green) ///
        ciopts(lcolor(forest_green))), ///
    keep(edu_years) ///
    coeflabels(edu_years = "Education years") ///
    levels(95) ///
    xline(0, lpattern(dash) lcolor(gs10)) ///
    xtitle("Coefficient per mapped education year") ///
    title("B. Education years: C1-C3") ///
    legend(rows(3) size(small)) ///
    graphregion(color(white)) ///
    name(fig_C123, replace)

* Combine into one figure
graph combine fig_D123 fig_C123, ///
    cols(2) ///
    xsize(13) ysize(6) ///
    title("Education and personal income") ///
    note("Dependent variable: log personal income. Bars show 95% confidence intervals." ///
         "Other controls: disability, race, Hispanic origin, and state." ///
         "Horizontal scales differ between panels.") ///
    graphregion(color(white)) ///
    name(fig_main_models, replace)

graph export "figures/Figure_3_1_Main_Models.png", ///
    width(3000) replace

* Figures for Section 4.2

capture mkdir "figures"

* Figure 1: Education differences across age (D5)

* Re-estimate D5 to refresh the estimation sample
reg ln_income ib21.schl##c.agep c.age2 female disability ///
    i.rac1p hispanic i.state, vce(robust)
estimates store D5

* Differences relative to bachelor's degree at each age
* Other covariates are averaged over the estimation sample
margins, dydx(schl) at(agep=(25(1)64)) level(95)

marginsplot, ///
    xdimension(agep) ///
    plotdimension(_deriv) ///
    recast(line) ///
    recastci(rarea) ///
    plot1opts(lcolor(navy) lwidth(medthick)) ///
    plot2opts(lcolor(maroon) lwidth(medthick)) ///
    plot3opts(lcolor(forest_green) lwidth(medthick)) ///
    ci1opts(color(navy%12) lwidth(none)) ///
    ci2opts(color(maroon%12) lwidth(none)) ///
    ci3opts(color(forest_green%12) lwidth(none)) ///
    xlabel(25(5)60 64) ///
    yline(0, lcolor(gs10) lpattern(dash)) ///
    xtitle("Age") ///
    ytitle("Difference in log personal income") ///
    title("Education-related income differences across age") ///
    subtitle("Relative to bachelor's degree: Model D5") ///
    legend(order( ///
        4 "Master's" ///
        5 "Professional degree" ///
        6 "Doctorate") rows(1) size(small)) ///
    note("Shaded areas indicate 95% confidence intervals." ///
         "Estimates describe cross-sectional associations.") ///
    graphregion(color(white)) ///
    name(fig_age, replace)

graph export "figures/Figure1_Education_Age.png", ///
    width(2400) replace

* Figure 2: Education differences by gender (D6)

* Re-estimate D6 to refresh the estimation sample
reg ln_income ib21.schl##i.female agep age2 disability ///
    i.rac1p hispanic i.state, vce(robust)
estimates store D6

* Within each gender, compare each degree with bachelor's
margins, dydx(schl) at(female=(0 1)) level(95)

marginsplot, ///
    xdimension(_deriv) ///
    plotdimension(female) ///
    recast(scatter) ///
    recastci(rcap) ///
    plot1opts(mcolor(navy) msymbol(O) msize(medium)) ///
    plot2opts(mcolor(maroon) msymbol(D) msize(medium)) ///
    ci1opts(lcolor(navy)) ///
    ci2opts(lcolor(maroon)) ///
    yline(0, lcolor(gs10) lpattern(dash)) ///
    xtitle("Educational attainment") ///
    ytitle("Difference in log personal income") ///
    title("Education-related income differences by gender") ///
    subtitle("Relative to bachelor's degree within each gender: Model D6") ///
    legend(order(3 "Male" 4 "Female") rows(1)) ///
    note("Error bars indicate 95% confidence intervals." ///
         "Gender differences are assessed using interaction tests.") ///
    graphregion(color(white)) ///
    name(fig_gender, replace)

graph export "figures/Figure2_Education_Gender.png", ///
    width(2400) replace
	
* Section 4.3: Professional degree vs doctorate

capture mkdir "figures"

* Collect coefficient differences and confidence intervals
tempfile gap_results
tempname handle

postfile `handle' byte position double gap lower upper ///
    using `gap_results', replace

* 1. Main model: D3
estimates restore D3
quietly lincom professional - doctorate, level(95)
post `handle' (9) (r(estimate)) (r(lb)) (r(ub))

* 2. Quadratic age model: D4
estimates restore D4
quietly lincom professional - doctorate, level(95)
post `handle' (8) (r(estimate)) (r(lb)) (r(ub))

* 3. Age-specific gaps: D5
estimates restore D5

quietly lincom 23.schl - 24.schl ///
    + 30*(23.schl#c.agep - 24.schl#c.agep), level(95)
post `handle' (6) (r(estimate)) (r(lb)) (r(ub))

quietly lincom 23.schl - 24.schl ///
    + 40*(23.schl#c.agep - 24.schl#c.agep), level(95)
post `handle' (5) (r(estimate)) (r(lb)) (r(ub))

quietly lincom 23.schl - 24.schl ///
    + 50*(23.schl#c.agep - 24.schl#c.agep), level(95)
post `handle' (4) (r(estimate)) (r(lb)) (r(ub))

* 4. Gender-specific gaps: D6
estimates restore D6

quietly lincom 23.schl - 24.schl, level(95)
post `handle' (2) (r(estimate)) (r(lb)) (r(ub))

quietly lincom 23.schl - 24.schl ///
    + 23.schl#1.female - 24.schl#1.female, level(95)
post `handle' (1) (r(estimate)) (r(lb)) (r(ub))

postclose `handle'

* Draw the figure without changing the original dataset
preserve
use `gap_results', clear

twoway ///
    (rcap lower upper position if position>=8, ///
        horizontal lcolor(navy)) ///
    (scatter position gap if position>=8, ///
        mcolor(navy) msymbol(O) msize(medium)) ///
    (rcap lower upper position if inrange(position,4,6), ///
        horizontal lcolor(maroon)) ///
    (scatter position gap if inrange(position,4,6), ///
        mcolor(maroon) msymbol(D) msize(medium)) ///
    (rcap lower upper position if position<=2, ///
        horizontal lcolor(forest_green)) ///
    (scatter position gap if position<=2, ///
        mcolor(forest_green) msymbol(S) msize(medium)), ///
    ylabel( ///
        9 "D3: Main model" ///
        8 "D4: Quadratic age" ///
        6 "D5: Age 30" ///
        5 "D5: Age 40" ///
        4 "D5: Age 50" ///
        2 "D6: Men" ///
        1 "D6: Women", ///
        angle(0) labsize(small) noticks) ///
    yscale(range(0.5 9.5)) ///
    ytitle("") ///
    xline(0, lpattern(dash) lcolor(gs8)) ///
    xlabel(-0.1(0.1)0.5, format(%4.1f)) ///
    xtitle("Difference in log personal income: Professional - Doctorate", ///
        size(small)) ///
    title("Professional degree versus doctorate") ///
    subtitle("Adjusted differences and 95% confidence intervals") ///
    legend(off) ///
    note("Positive estimates indicate higher log personal income for the professional-degree group." ///
         "Age and gender differences require separate interaction tests.", ///
         size(vsmall)) ///
    graphregion(color(white)) ///
    xsize(10) ysize(6) ///
    name(fig_33, replace)

graph export "figures/Figure_3_3_Degree_Gap.png", ///
    width(3000) replace

restore
