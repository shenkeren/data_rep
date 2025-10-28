/* This code generates Table 7 using masked returns for top decile portfolios

 It imports and merges four files containing: 
 - masked top decile returns 
 - FF5+MOM factors
 - NBER expansion/recession dates
 - Baker and Wurgler investor sentiment measure
 
 It then estimates portfolio alphas under different regimes
 
 */

 
 
* IMPORT 

clear 
import excel "portfolio_returns_fake.xlsx", sheet("Sheet 1") firstrow

ren portf_dates Date
sort Date
save top_decile_portfolio_returns, replace

clear 
import excel "factors.xlsx", sheet("Sheet 1") firstrow
sort Date
save factors, replace

clear
import excel "NBER_expansion_recession.xlsx", sheet("Sheet 1") firstrow
sort Date
save NBER_expansion_recession, replace

clear
import excel "Sentiment.xlsx", sheet("Sheet 1") firstrow

ren SENT_ORTH sent_orth

drop if sent_orth==.

egen median_sent_orth=median(sent_orth)

gen high_orth=0
replace high_orth=1 if sent_orth>median_sent_orth

drop if yearmo<199101
tostring yearmo, gen(Date)
drop yearmo
sort Date
save Sentiment, replace

 
* MERGE

clear
use top_decile_portfolio_returns

merge 1:1 Date using factors, nogen

merge 1:1 Date using NBER_expansion_recession, nogen

merge 1:1 Date using Sentiment, nogen



gen GBRf=GB*100-Rf
gen RFRf=RF*100-Rf
gen ENETRf=ENET*100-Rf
gen OLSRf=OLS*100-Rf
gen EWRf=EW*100-Rf
gen AWRf=AW*100-Rf

sort Date
gen time =_n
tsset time

gen Recession =0
replace Recession =1 if Expansion==0

gen low_orth =0
replace low_orth =1 if high_orth==0


* REGRESSIONS

* Expansions and Recessions

newey  GBRf MktRf SMB HML RMW CMA MOM  Expansion Recession, nocons lag(12)

scalar coef_Expansion1 = round(_b[Expansion],0.001)
scalar se_Expansion1 = round(_se[Expansion],0.001)
scalar t_Expansion1 = coef_Expansion1/se_Expansion1

scalar coef_Recession1 = round(_b[Recession],0.001)
scalar se_Recession1 = round(_se[Recession],0.001)
scalar t_Recession1 = coef_Recession1/se_Recession1

newey  RFRf MktRf SMB HML RMW CMA MOM  Expansion Recession, nocons lag(12)

scalar coef_Expansion2 = round(_b[Expansion],0.001)
scalar se_Expansion2 = round(_se[Expansion],0.001)
scalar t_Expansion2 = coef_Expansion2/se_Expansion2

scalar coef_Recession2 = round(_b[Recession],0.001)
scalar se_Recession2 = round(_se[Recession],0.001)
scalar t_Recession2 = coef_Recession2/se_Recession2

* Expansions only 

newey  GBRf MktRf SMB HML RMW CMA MOM  Expansion , lag(12)
scalar coef_Expansion3 = round(_b[Expansion],0.001)
scalar se_Expansion3 = round(_se[Expansion],0.001)
scalar t_Expansion3 = coef_Expansion3/se_Expansion3

newey  RFRf MktRf SMB HML RMW CMA MOM  Expansion , lag(12)
scalar coef_Expansion4 = round(_b[Expansion],0.001)
scalar se_Expansion4 = round(_se[Expansion],0.001)
scalar t_Expansion4 = coef_Expansion4/se_Expansion4


* High and Low (sentiment orthogonalized with respect to macroeconomic variables)

newey  GBRf MktRf SMB HML RMW CMA MOM  high_orth low_orth, nocons lag(12)

scalar coef_high_orth1 = round(_b[high_orth],0.001)
scalar se_high_orth1 = round(_se[high_orth],0.001)
scalar t_high_orth1 = coef_high_orth1/se_high_orth1

scalar coef_low_orth1 = round(_b[low_orth],0.001)
scalar se_low_orth1 = round(_se[low_orth],0.001)
scalar t_low_orth1 = coef_low_orth1/se_low_orth1

newey  RFRf MktRf SMB HML RMW CMA MOM  high_orth low_orth, nocons lag(12)

scalar coef_high_orth2 = round(_b[high_orth],0.001)
scalar se_high_orth2 = round(_se[high_orth],0.001)
scalar t_high_orth2 = coef_high_orth2/se_high_orth2

scalar coef_low_orth2 = round(_b[low_orth],0.001)
scalar se_low_orth2 = round(_se[low_orth],0.001)
scalar t_low_orth2 = coef_low_orth2/se_low_orth2

* High (sentiment orthogonalized with respect to macroeconomic variables) only

newey  GBRf MktRf SMB HML RMW CMA MOM  high_orth , lag(12)

scalar coef_high_orth3 = round(_b[high_orth],0.001)
scalar se_high_orth3 = round(_se[high_orth],0.001)
scalar t_high_orth3 = coef_high_orth3/se_high_orth3

newey  RFRf MktRf SMB HML RMW CMA MOM  high_orth , lag(12)

scalar coef_high_orth4 = round(_b[high_orth],0.001)
scalar se_high_orth4 = round(_se[high_orth],0.001)
scalar t_high_orth4 = coef_high_orth4/se_high_orth4

* Significance

local varlist t_Expansion1 t_Expansion2 t_Expansion3 t_Expansion4 t_Recession1 t_Recession2 t_high_orth1 t_high_orth2 t_high_orth3 t_high_orth4 t_low_orth1 t_low_orth2 

foreach var of local varlist {
    gen star_`var' = ""
    
    replace star_`var' = "*" if abs(`var') > 1.645
    replace star_`var' = "**" if abs(`var') > 1.960
    replace star_`var' = "***" if abs(`var') > 2.576
}




* GENERATE TABLE

putexcel set "Table7(fakedata).xlsx", replace

putexcel (B1:D1), merge 
putexcel (E1:G1), merge 

putexcel A1 = " "                 B1 = "Panel A. Business Cycle" E1 = "Panel B. Investor Sentiment", hcenter  


putexcel A2 = " "					B2 = "Expansion" 		  C2 = "Recession" 		D2 ="Expansion− Recession" 	E2= "High" 	F2 = "Low" 	G2 = "High − Low"  , hcenter 


putexcel A3 = "Gradient boosting" B3 = "`=coef_Expansion1'`=star_t_Expansion1'" 	C3 = "`=coef_Recession1'`=star_t_Recession1'" D3 = "`=coef_Expansion3'`=star_t_Expansion3'" E3 = "`=coef_high_orth1'`=star_t_high_orth1'"  F3 = "`=coef_low_orth1'`=star_t_low_orth1'" G3 = "`=coef_high_orth3'`=star_t_high_orth3'", hcenter 
		 
		 
putexcel A4 = ""                  B4 = "(`=se_Expansion1')" C4 = "(`=se_Recession1')" D4 ="(`=se_Expansion3')" E4 = "(`=se_high_orth1')" F4 = "(`=se_low_orth1')" G4 ="(`=se_high_orth3')", hcenter 



putexcel A5 = "Random forests" 	  B5 = "`=coef_Expansion2'`=star_t_Expansion2'" 	C5 = "`=coef_Recession2'`=star_t_Recession2'" D5 = "`=coef_Expansion4'`=star_t_Expansion4'" E5 = "`=coef_high_orth2'`=star_t_high_orth2'"  F5 = "`=coef_low_orth2'`=star_t_low_orth2'" G5 = "`=coef_high_orth4'`=star_t_high_orth4'", hcenter  

putexcel A6 = ""                  B6 = "(`=se_Expansion2')" C6 = "(`=se_Recession2')" D6 ="(`=se_Expansion4')" E6 = "(`=se_high_orth2')" F6 = "(`=se_low_orth2')" G6 ="(`=se_high_orth4')", hcenter 
		 


		 
putexcel close


 