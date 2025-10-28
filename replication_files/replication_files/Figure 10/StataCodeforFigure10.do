
******************************************************************************
*
* THIS DO FILE CREATES A DATA SET USED TO PLOT FIGURE 10
*
******************************************************************************



/* Load full history of alphas, expense ratios, and fund_assets, which have been previously masked as follows:

fake expense ratio = expense ratio * (1 + rnormal(0, 0.1))
fake fund assets = fund assets * (1 + rnormal(0, 0.1))
fake monthly alpha (6 factors) = monthly alpha (6 factors) * (1 + rnormal(0, 0.1))


*/

clear
use "fulldata_alpha6_expratio_funddassets_fake.dta"


gen ref_year=year_caldt*100+month_caldt


* 1.  CREATE ANNUAL DATASET OF GROSS ALPHAS, ASSETS AND EXPENSE RATIO

* Compute monthly gross_alpha

gen alpha6_1mo_gross=alpha6_1mo+exp_ratio/12

* Compute annual gross alphas from monthly alphas (we require at least 10 non-missing observations in the year)

sort crsp_fundno year

by crsp_fundno year: egen totobsyr=count(alpha6_1mo_gross) /* counts non-missing values */ 
by crsp_fundno year: egen annual_alpha_gross=total(alpha6_1mo_gross)


replace annual_alpha_gross=annual_alpha_gross*12/totobsyr 
replace annual_alpha_gross=. if totobsyr<10

drop totobsyr

* Compute annual net alphas from monthly alphas

sort crsp_fundno year

by crsp_fundno year: egen totobsyr=count(alpha6_1mo) /* counts non-missing values */ 
by crsp_fundno year: egen annual_alpha=total(alpha6_1mo)


replace annual_alpha=annual_alpha*12/totobsyr 
replace annual_alpha=. if totobsyr<10


keep crsp_fundno ref_year year month annual_alpha_gross annual_alpha fund_assets exp_ratio 



* 2. DEFLATE ASSETS AND COMPUTE DISECONOMIES OF SCALE


* Merge with inflation data

keep if month ==12

merge m:1 ref_year using inflation_2015


keep if _merge==3

drop _merge

* Deflate fund_assets


gen tna_2015 =fund_assets * inflation2015

gen log_tna_2015=log(tna_2015)


* Compute diseconomies of scale as in Roussanov et al. (RFS, 2015)

gen Diseconomies = 0.0048* log_tna_2015

label variable Diseconomies "Disec. of scale as in Roussanov et al. (RFS, 2015) as a function of current assets"










* 3. COMPUTE THE MEASURE OF SKILL OF ZHU (JFE, 2018, eq. 23) 

* THIS MEASURE IS THE AVERAGE ANNUAL ALPHA BEFORE FEES AND DISECONOMIES OF SCALE FROM THE FUND'S EARLIEST OBSERVATION TO THE MOST RECENT OBSERVATION



* I compute lagged values of assets, diseconomies of scale, and  expense ratios

xtset crsp_fundno year
gen L1_log_tna_2015=L.log_tna_2015
gen L1_Diseconomies=L.Diseconomies
gen L1_exp_ratio=L.exp_ratio



* Generate gross alpha  plus diseconomies of scale and compute skill

gen alphaplusdiseconomies = annual_alpha_gross+L1_Diseconomies

bysort crsp_fundno (year): gen zhu_gross_skill = sum(alphaplusdiseconomies)/ sum(alphaplusdiseconomies < .)


* Compute net skill and lag one year

xtset crsp_fundno year
gen Lzhu_gross_skill=L.zhu_gross_skill

drop zhu_gross_skill
ren Lzhu_gross_skill zhu_gross_skill

gen zhu_net_skill = zhu_gross_skill-L1_exp_ratio



* Keep data post 1989 and save

keep if ref_year>=198912

sort crsp_fundno ref_year
save annual_alphas_deflated_assets, replace




* 4. MERGE WITH ALPHAS PREDICTED USING THE FOUR DIFFERENT METHODS


* Merge with alpha predictions
* In this dataset, the prediction on 199112 is the forecast for
* alpha in 1991 and is computed using data up to 199012.

clear

import delimited "predictions_baseline_scenario_v2.csv", clear 


sort crsp_fundno ref_year
merge 1:1 crsp_fundno ref_year using annual_alphas_deflated_assets



keep if ols~=.

label variable ols "Net annual alpha pred. using OLS"
label variable enet "Net annual alpha pred. using ENET"
label variable xgb "Net annual alpha pred. using GB"
label variable rf "Net annual alpha pred. using RF"



keep year L1_log_tna_2015 zhu_net_skill ols enet xgb rf

export delimited using "data_for_Figure10.csv", replace




