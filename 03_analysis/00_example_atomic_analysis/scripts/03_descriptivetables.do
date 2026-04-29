/*------------------------------------------------------------------------------

Project:	
	
Purpose:	

Name:		.do

Date:		

Author:		A. Izzo
		
------------------------------------------------------------------------------*/

clear all 
set more off

local dir `c(pwd)'
	if substr("`dir'",1,21) == "/Users/alessandroizzo"{
	global user "/Users/alessandroizzo"
	}
	


global dirdb "$user/Dropbox/swim solo relay" // Project's folder on dropbox DATA ONLY
	global ds "$dirdb/data" // folder with .dta datasets
global dirrepo "$user/research/swimming_sr/swimming_sr_repo" // Project's folder. repository.
	global code "$dirrepo/code" // codes folder
	global figures "$dirrepo/04_output/figures" // figures folder
	global tables "$dirrepo/04_output/tables" // tables folder
*	global figures "$user/Dropbox/Applicazioni/Overleaf/projectname/output/figures" // figures folder, overleaf
*	global tables "$user/Dropbox/Applicazioni/Overleaf/projectname/output/tables" // tables folder, overleaf
/*------------------------------------------------------------------------------
	
------------------------------------------------------------------------------*/
use "$ds/working/swimresults.dta", clear

/*
*same sample as in regressions
reghdfe time relay , absorb(athlete style ) vce(cluster athlete finals)
gen sample=0
replace sample=1 if e(sample)==1
keep if sample==1
*/

preserve
*	keep if finals==1
*keep if lenght==100
*wo (hist time if relay==1, color(cranberry)) (hist time if relay==0, color(lavender)) , ///
*legend(label (1 "Relay") label (2 "Individual") pos(6) row(1) size(2)) xlabel(, notick nogrid labgap(1) labsize(3) format(%10.0fc)) ylabel(, notick nogrid labgap(1) labsize(3) format(%10.2fc)) xtitle("Seconds", size(2)) ytitle("") xsize(11) ysize(10)
restore






/*------------------------------------------------------------------------------
	set groups of variables
------------------------------------------------------------------------------*/
global cov_athletes " female age doesfinals"
global cov_performancecont " time time100 time200"
global cov_performancedummies "  relay finals semifinals heats freestyle backstroke medley"




/*------------------------------------------------------------------------------
	Athlete-level descriptives
------------------------------------------------------------------------------*/

* identify athlets that appear in both relay and individual events
preserve

bysort athlete countrycode year: egen doesfinals = max(finals)
lab var doesfinals "Does finals"

duplicates drop athlete countrycode year , force
	foreach var in  $cov_athletes  {
		local l_`var' : var label `var'
	
		sum `var', det
		local `var'_mean: display %10.2fc `r(mean)'
		local `var'_obs: display %8.0fc `r(N)'
		local `var'_sd: display %5.2fc `r(sd)'
		local `var'_min: display %10.0fc `r(min)'
		local `var'_med: display %10.0fc `r(p50)'
		local `var'_max: display %10.0fc `r(max)'
	}
restore	



/*------------------------------------------------------------------------------
	Descriptives (Tab)
------------------------------------------------------------------------------*/
preserve
gen time100=.
replace time100=time if lenght==100
lab var time100 "Time 100m"
gen time200=.
replace time200=time if lenght==200
lab var time200 "Time 200m"
foreach var in $cov_performancecont {
	local l_`var' : var label `var'

	sum `var', det
	local `var'_mean: display %10.2fc `r(mean)'
	local `var'_obs: display %8.0fc `r(N)'
	local `var'_sd: display %5.2fc `r(sd)'
	local `var'_min: display %10.2fc `r(min)'
	local `var'_med: display %10.2fc `r(p50)'
	local `var'_max: display %10.2fc `r(max)'
}

foreach var in $cov_performancedummies  {
	local l_`var' : var label `var'

	sum `var', det
	local `var'_mean: display %10.2fc `r(mean)'
	local `var'_obs: display %8.0fc `r(N)'
	local `var'_sd: display %5.2fc `r(sd)'
	local `var'_min: display %10.0fc `r(min)'
	local `var'_med: display %10.0fc `r(p50)'
	local `var'_max: display %10.0fc `r(max)'
}



restore



global table_name "$tables/descriptives/t_sumstats"
* Table start
file open holder using "$table_name.tex", write replace text
file write holder " \begin{table}[H]" _n
file write holder " \centering " _n
file write holder " \caption{Summary statistics} " _n
file write holder " \label{tab:t_sumstats} " _n
file write holder " \begin{adjustbox}{max width=\textwidth} " _n
file write holder "\begin{tabular}{lcccccc} " _n
file write holder " \toprule" _n
file write holder "& Mean & Obs & s.d. & Min & Median & Max  \\" _n

file write holder " \midrule" _n
file write holder " & \multicolumn{6}{c}{Athletes}\\ " _n
foreach v in $cov_athletes  {
	file write holder "`l_`v'' & ``v'_mean' & ``v'_obs' & ``v'_sd' & ``v'_min'  & ``v'_med' & ``v'_max' \\" _n 
}
file write holder " \cmidrule(lr){2-7} " _n
file write holder " & \multicolumn{6}{c}{Performances}\\ " _n

foreach v in $cov_performancecont $cov_performancedummies  {
	file write holder "`l_`v'' & ``v'_mean' & ``v'_obs' & ``v'_sd' & ``v'_min'  & ``v'_med' & ``v'_max' \\" _n 
}
file write holder " \cmidrule(lr){2-7} " _n
file write holder " & \multicolumn{6}{c}{Countries}\\ " _n

foreach v in $cov_simul  {
	file write holder "`l_`v'' & ``v'_mean' & ``v'_obs' & ``v'_sd' & ``v'_min'  & ``v'_med' & ``v'_max' \\" _n 
}
file write holder " \bottomrule" _n
file write holder "\end{tabular}" _n
file write holder "\end{adjustbox}" _n
file write holder " \par" _n
file write holder " \begin{minipage}{\textwidth}" _n
file write holder "  \baselineskip9pt {\scriptsize \vspace{0.1cm} {\it Notes.} Panel A reports summary statistics at athlete $ \times $ competition - level, with the same athlete allowed to participate in multiple olympic games. In meadly events, the first lap is always backstroke. }" _n
file write holder " \end{minipage}" _n
file write holder "\end{table}" _n
file close holder







use "$ds/working/swimresults.dta", clear

gen lol=.
replace lol=0 if inlist(countrycode, "USA", "GER", "FRA")
replace lol=1 if inlist(countryname, "China", "Italy", "Korea")


reghdfe time relay##lol , absorb(lenght finals) vce(robust)


