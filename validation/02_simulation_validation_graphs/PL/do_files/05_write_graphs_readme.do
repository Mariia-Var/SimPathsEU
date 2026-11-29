/*******************************************************************************
* PROJECT:  		SimPaths EU
* SECTION:			Validation
* OBJECT: 			Readme for the validation graphs of each simulated set-up
* AUTHORS:			Mariia Vartuzova
* LAST UPDATE:		11/2026 (MV)
* COUNTRY: 			Poland (other countries via the country argument)
********************************************************************************
* NOTES: 			Writes graphs/<set-up>/readme<COUNTRY>.txt (e.g. readmePL.txt)
* 					recording the configuration of the simulated data that the
* 					validation graphs in that folder were produced from: run
* 					set-up, alignment, model options, validation settings and
* 					a guide to the graph subfolders (with the number of graphs
* 					in each).
*
* 					The configuration is read from the README.md that SimPaths
* 					writes next to its CSV output (dir_sim_output/<set-up>/csv),
* 					so new options SimPaths adds to it are picked up as well.
* 					The runs and years actually in the output are checked
* 					against AlignmentStatistics.csv.
*
* 					USAGE
* 					Called by 00_master_PL.do inside the set-up loop, for the set-up
* 					being processed. It can also be run on its own (from the
* 					do_files folder, or with the full path):
* 					  do 05_write_graphs_readme.do                      -> listed set-ups
* 					  do 05_write_graphs_readme.do alignment_01_population
* 					  do 05_write_graphs_readme.do all PL               -> listed, country PL
*
* 					Arguments (both optional)
* 					  1  set-up = folder name in dir_sim_output, or "all"
* 					     (default) for the listed set-ups: the alignments
* 					     global from 00_master if defined, else the list of
* 					     all set-ups in section 1
* 					  2  country code (default: country global, else PL)
*
* 					Run on its own, the main folder, the simulation output
* 					folder and the validation settings fall back to the
* 					defaults in section 1 for any global that is not defined -
* 					keep those in line with 00_master (>> EDIT << below). The
* 					readme says where the settings came from.
*******************************************************************************/

args setup country


/*******************************************************************************
* 1 - SETTINGS AND DEFAULTS
*******************************************************************************/

* Country: argument, else the country global set by 00_master, else PL
if "`country'" == "" local country "$country"
if "`country'" == "" local country "PL"
local country = upper("`country'")

* Main folder: path global set by 00_master, else this default  >> EDIT <<
local root "$path"
if "`root'" == "" local root "..."

//dir_ind/validation/02_simulation_output_validation/PL/longitudinal_SILC
//(MV) /Users/pineapple/Library/CloudStorage/OneDrive-UniversityofEssex/WorkCEMPA/SimPathsEU/PL/PL_validation_MV_refactoredV2

* SimPaths output (one subfolder per set-up, each with a csv folder):
* dir_sim_output global set by 00_master, else this default  >> EDIT <<
local sim_root "$dir_sim_output"
if "`sim_root'" == "" local sim_root "..."

//(MV) `root'/simulated_data

* Set-ups: alignments global set by 00_master, else this list of all set-ups
local setup_list "$alignments"
local setup_list_src "alignments global (00_master)"
if "`setup_list'" == "" {
	local setup_list "alignment_00_populationOFF alignment_01_population alignment_02a_population_fertility alignment_02b_population_cohabitation alignment_02c_population_disability alignment_02d_population_inschool alignment_02e_population_retirement alignment_02f_population_employment alignment_03_population_cohabitation_employment alignment_04_population_fertility_cohabitation_employment"
	local setup_list_src "list in 05_write_graphs_readme.do"
}

local graph_root "`root'/graphs"
local master_do  "00_master_`country'.do"

* Validation settings: globals set by 00_master, else these defaults
local settings "min_sim_year max_sim_year min_age max_age trim_outliers"
local defaults "2011         2023         18      65      true"
local defaulted ""
local i 0
foreach g of local settings {
	local ++i
	local v_`g' "${`g'}"
	if "`v_`g''" == "" {
		local v_`g' : word `i' of `defaults'
		local defaulted "`defaulted' `g'"
	}
}

* Graph subfolders: listing order and descriptions. Folders found on disk but
* not listed here are added at the end; listed folders that do not exist are
* left out.
local top_order "economic_activity education hours_worked wages income inequality poverty partnership children health disability alignment_targets correlations"
local income_order "gross_income gross_labour_income capital_income pension_income disposable_income equivalised_disposable_income income_shares"

local d_economic_activity "Activity status shares (employed, student, not employed, retired) by age group, sex and partnership status; joint employment status of couples; employment and students by age group; retirement 50+ by partnership"
local d_education "Education level shares (incl. 3 categories) by age group and sex; leaving education"
local d_hours_worked "Weekly hours: time series, yearly histograms and hours-category shares, by sex"
local d_wages "Hourly wages: time series and yearly distributions, by sex"
local d_gross_income "Benefit-unit and individual gross income"
local d_gross_labour_income "Benefit-unit and individual gross labour income"
local d_capital_income "Benefit-unit capital income, incl. share with none and positive amounts only"
local d_pension_income "Pension income"
local d_disposable_income "Benefit-unit disposable income, overall and by weekly hours band"
local d_equivalised_disposable_income "Equivalised disposable income"
local d_income_shares "Income composition (levels and shares), <=65 / 66+ / all"
local d_inequality "Gini, P90/P10, P90/P50; net transfers, <=65 / 66+ / all"
local d_poverty "At-risk-of-poverty rate, ages 18-65 and 18+"
local d_partnership "Partnership status by age group and by children; entry into and exit from partnership"
local d_children "Number of children, newborns and young children (18-65); births to women aged 18-40"
local d_health "Self-rated health: time series and distribution, by sex and age group"
local d_disability "Disability share, by sex and age group"
local d_alignment_targets "Simulated vs target shares for the aligned processes and the alignment adjustment factors, from AlignmentStatistics.csv (not EU-SILC)"
local d_correlations "Correlations"


/*******************************************************************************
* 2 - HELPER PROGRAMS
*******************************************************************************/

* Writes text wrapped to lines of at most width characters, each starting at
* column col (the first line continues the current output line). tail is
* added at the end without being split, e.g. "[24 graphs]"
capture program drop _readme_wrap
program define _readme_wrap
	args fh col width text tail
	local line ""
	foreach w in `text' `"`tail'"' {
		if `"`w'"' == "" continue
		if length(`"`line' `w'"') > `width' & `"`line'"' != "" {
			file write `fh' _col(`col') `"`line'"' _n
			local line `"`w'"'
		}
		else local line = strtrim(`"`line' `w'"')
	}
	if `"`line'"' != "" file write `fh' _col(`col') `"`line'"' _n
	else file write `fh' _n
end

* Writes "  label   value", with the value starting at column col (or two
* spaces after a longer label) and wrapped before column 80
capture program drop _readme_kv
program define _readme_kv
	args fh col label value
	local c = max(`col', length(`"`label'"') + 5)
	file write `fh' `"  `label'"'
	_readme_wrap `fh' `c' `=80 - `c'' `"`value'"'
end

* Writes one graph folder: name, then its description wrapped from column 26,
* ending with the number of graphs in it
capture program drop _readme_folder
program define _readme_folder
	args fh indent name n desc
	file write `fh' _col(`=`indent' + 1') `"`name'"'
	* Description goes on the next line when the folder name is too long
	if `indent' + length(`"`name'"') > 23 file write `fh' _n
	if `n' == 0 _readme_wrap `fh' 26 54 "Empty - no graphs produced"
	else _readme_wrap `fh' 26 54 `"`desc'"' "[`n' graphs]"
end

* Number of graph files in a folder (returned in r(n))
capture program drop _readme_ngraphs
program define _readme_ngraphs, rclass
	args folder
	local n 0
	foreach ext in jpg png pdf gph svg eps {
		local files : dir `"`folder'"' files "*.`ext'", respectcase
		local n = `n' + `: word count `files''
	}
	return scalar n = `n'
end


/*******************************************************************************
* 3 - SET-UPS TO DOCUMENT
*******************************************************************************/

* One set-up if named, else the list from section 1
if "`setup'" == "" | lower("`setup'") == "all" {
	local setups "`setup_list'"
	display in y "Set-ups from the `setup_list_src': `setups'"
}
else local setups "`setup'"

local written ""
local not_written ""


/*******************************************************************************
* 4 - WRITE ONE README PER SET-UP
*******************************************************************************/

foreach s of local setups {

	local csv_dir "`sim_root'/`s'/csv"
	local out_dir "`graph_root'/`s'"
	local out_file "`out_dir'/readme`country'.txt"

	* Need the SimPaths README.md and a graphs folder to describe
	capture confirm file "`csv_dir'/README.md"
	if _rc {
		display as error "readme not written for `s': `csv_dir'/README.md not found"
		local not_written "`not_written' `s'"
		continue
	}
	mata: st_local("has_graphs", strofreal(direxists(st_local("out_dir"))))
	if !`has_graphs' {
		display as error "readme not written for `s': no graphs folder `out_dir'"
		local not_written "`not_written' `s'"
		continue
	}


	/***************************************************************************
	* 4.1 - RUNS AND YEARS IN THE OUTPUT (AlignmentStatistics.csv)
	***************************************************************************/

	local n_runs_data ""
	local run_min ""
	local run_max ""
	local yr_min ""
	local yr_max ""
	tempname fr_stats
	frame create `fr_stats'
	frame `fr_stats' {
		capture quietly import delimited "`csv_dir'/AlignmentStatistics.csv", ///
			clear varnames(1) case(preserve)
		if _rc == 0 {
			capture confirm numeric variable run time
			if _rc == 0 {
				quietly levelsof run, local(run_ids)
				local n_runs_data : word count `run_ids'
				quietly summarize run, meanonly
				local run_min = r(min)
				local run_max = r(max)
				quietly summarize time, meanonly
				local yr_min = r(min)
				local yr_max = r(max)
			}
		}
	}
	frame drop `fr_stats'


	/***************************************************************************
	* 4.2 - READ THE SIMPATHS README.md
	***************************************************************************/
	* Lines are read as data (not into macros), so markdown characters such as
	* backticks cannot be mistaken for Stata macro quotes

	tempname fr_md
	frame create `fr_md'
	frame `fr_md' {

		quietly infix str2045 line 1-2045 using "`csv_dir'/README.md", clear
		quietly replace line = subinstr(line, char(13), "", .)

		* Header lines: "Country: **PL**" and "Written: 2026-11-27 19:34:04"
		local md_country ""
		local md_written ""
		forvalues i = 1/`=_N' {
			if substr(line[`i'], 1, 8) == "Country:" {
				local md_country = strtrim(subinstr(substr(line[`i'], 9, .), "*", "", .))
			}
			if substr(line[`i'], 1, 8) == "Written:" {
				local md_written = strtrim(substr(line[`i'], 9, .))
			}
		}

		* Section of each line (from the "## " headings)
		quietly gen section = strtrim(substr(line, 4, .)) if substr(line, 1, 3) == "## "
		quietly replace section = section[_n-1] if section == "" & _n > 1

		* Table rows "| key | value |", without header and separator rows
		local row_re "^\|([^|]*)\|([^|]*)\|\s*$"
		quietly gen key = strtrim(ustrregexs(1)) if ustrregexm(line, "`row_re'")
		quietly gen value = strtrim(ustrregexs(2)) if ustrregexm(line, "`row_re'")
		quietly keep if key != ""
		quietly drop if inlist(key, "Setting", "Option") | ustrregexm(key, "^-+$")
		foreach v in key value {
			quietly replace `v' = subinstr(subinstr(`v', "*", "", .), char(96), "", .)
		}
		local n_rows = _N

		* Bootstrap goes in the run set-up, as in the UK readme
		local bootstrap ""
		local aligned ""
		forvalues i = 1/`n_rows' {
			local k = key[`i']
			if strpos(lower("`k'"), "bootstrap") local bootstrap = value[`i']
			if substr("`k'", 1, 10) == "Alignment:" & lower(value[`i']) == "on" {
				local aligned = "`aligned'" + cond("`aligned'" == "", "", ", ") + ///
					strtrim(substr("`k'", 11, .))
			}
		}
		if "`aligned'" == "" local aligned "none"

		* Tables in sections other than the two known ones (written as they are)
		quietly levelsof section if !inlist(section, "Run configuration", "Model options"), ///
			local(other_sections)

		* Date of the simulation run, e.g. 27 Nov 2026
		local run_date = strtrim(string(dofc(clock("`md_written'", "YMDhms")), "%tdDD_Mon_CCYY"))
		if "`run_date'" == "." local run_date "`md_written'"


		/***********************************************************************
		* 4.3 - WRITE readme<COUNTRY>.txt
		***********************************************************************/

		tempname fh
		file open `fh' using "`out_file'", write replace text

		local title "SimPaths `country' - validation graphs: simulation configuration"
		file write `fh' "`title'" _n
		file write `fh' "`="=" * length("`title'")'" _n _n
		if "`run_date'" != "" {
			file write `fh' "The graphs in this folder were produced from the simulation run of `run_date'." _n
		}
		else file write `fh' "The graphs in this folder were produced from the simulation output below." _n
		file write `fh' _n
		_readme_kv `fh' 27 "Set-up" "`s'"
		_readme_kv `fh' 27 "Aligned processes" "`aligned'"
		_readme_kv `fh' 27 "Simulated data" "dir_sim_output/`s'/csv"
		_readme_kv `fh' 27 "Output written" "`md_written' (SimPaths README.md)"
		_readme_kv `fh' 27 "This file written" "`c(current_date)' `c(current_time)' by 05_write_graphs_readme.do"
		file write `fh' _n _n

		* Run set-up ------------------------------------------------------------
		file write `fh' "RUN SET-UP" _n
		local md_country_txt "`md_country'"
		if "`md_country'" == "" local md_country_txt "`country' (not stated in README.md)"
		else if upper("`md_country'") != "`country'" {
			local md_country_txt "`md_country' - WARNING: readme written for country `country'"
			display as error "`s': README.md says country `md_country', readme written for `country'"
		}
		_readme_kv `fh' 27 "Country" "`md_country_txt'"
		forvalues i = 1/`n_rows' {
			if section[`i'] != "Run configuration" continue
			local k = key[`i']
			local v = value[`i']
			if "`k'" == "Runs in this experiment" {
				local k "Number of runs"
				if "`run_min'" != "" local v "`v' (run = `run_min' to `run_max' in the CSV files)"
			}
			else if "`k'" == "Population size" & !missing(real("`v'")) {
				local v = strtrim(string(real("`v'"), "%15.0fc"))
			}
			else if "`k'" == "End year" local v "`v' (inclusive)"
			else if "`k'" == "Base price year" {
				local v "`v' (financial variables in real `v' prices)"
			}
			_readme_kv `fh' 27 "`k'" "`v'"
			if "`k'" == "Random seeds" & "`bootstrap'" != "" {
				if lower("`bootstrap'") == "on" {
					_readme_kv `fh' 27 "Bootstrap" "ON - regression coefficients are re-drawn in each run"
				}
				else _readme_kv `fh' 27 "Bootstrap" "`bootstrap' - same regression coefficients in every run"
			}
		}

		* Check of the README.md against the output itself
		if "`n_runs_data'" != "" {
			local check "`n_runs_data' runs, years `yr_min'-`yr_max' in AlignmentStatistics.csv"
			local md_runs ""
			local md_start ""
			local md_end ""
			forvalues i = 1/`n_rows' {
				if key[`i'] == "Runs in this experiment" local md_runs = value[`i']
				if key[`i'] == "Start year" local md_start = value[`i']
				if key[`i'] == "End year" local md_end = value[`i']
			}
			if ("`md_runs'" != "" & "`md_runs'" != "`n_runs_data'") | ///
				("`md_start'" != "" & "`md_start'" != "`yr_min'") | ///
				("`md_end'" != "" & "`md_end'" != "`yr_max'") {
				local check "`check' - WARNING: differs from README.md"
				display as error "`s': runs/years in AlignmentStatistics.csv differ from README.md"
			}
		}
		else local check "not checked (AlignmentStatistics.csv not readable)"
		_readme_kv `fh' 27 "Output check" "`check'"
		file write `fh' _n _n

		* Alignment -------------------------------------------------------------
		file write `fh' "ALIGNMENT" _n
		forvalues i = 1/`n_rows' {
			local k = key[`i']
			if section[`i'] != "Model options" | substr("`k'", 1, 10) != "Alignment:" continue
			local k = strtrim(substr("`k'", 11, .))
			local k = upper(substr("`k'", 1, 1)) + substr("`k'", 2, .)
			local v = value[`i']
			if lower("`v'") == "on" local v "ON"
			_readme_kv `fh' 27 "`k'" "`v'"
		}
		file write `fh' _n

		* Other model options ---------------------------------------------------
		file write `fh' "OTHER MODEL OPTIONS" _n
		forvalues i = 1/`n_rows' {
			local k = key[`i']
			if section[`i'] != "Model options" | substr("`k'", 1, 10) == "Alignment:" ///
				| strpos(lower("`k'"), "bootstrap") continue
			_readme_kv `fh' 35 "`k'" "`=value[`i']'"
		}

		* Any further tables SimPaths adds to its README.md
		foreach sec of local other_sections {
			file write `fh' _n "`=upper("`sec'")'" _n
			forvalues i = 1/`n_rows' {
				if section[`i'] != "`sec'" continue
				_readme_kv `fh' 35 "`=key[`i']'" "`=value[`i']'"
			}
		}
		file write `fh' _n _n

		* Validation settings ---------------------------------------------------
		file write `fh' "VALIDATION SETTINGS (`master_do')" _n
		_readme_kv `fh' 27 "Years plotted" "`v_min_sim_year'-`v_max_sim_year' (min_sim_year / max_sim_year)"
		_readme_kv `fh' 27 "Age band" "`v_min_age'-`v_max_age' (min_age / max_age, poverty graphs)"
		if "`v_trim_outliers'" == "true" {
			local trim "on - values below p1 / above p99 dropped in the income, wage, poverty and inequality graphs (trim_outliers)"
		}
		else local trim "`v_trim_outliers' (trim_outliers)"
		_readme_kv `fh' 27 "Outlier trimming" "`trim'"
		_readme_kv `fh' 27 "Validation data" "EU-SILC, dir_init_pop_data/`country'_pooled_ipop.dta"
		_readme_kv `fh' 27 "Runs in the graphs" "time series: mean over runs, band = mean +/- 1.96 SD across runs; yearly income distributions (_dist_YYYY) and self-rated health histograms: run 1 only"
		if "`defaulted'" == "" local src "globals set by `master_do'"
		else local src "defaults in 05_write_graphs_readme.do (not run from 00_master) for:`defaulted'"
		_readme_kv `fh' 27 "Settings source" "`src'"
		file write `fh' _n _n

		* Graph folders ---------------------------------------------------------
		file write `fh' "GRAPH FOLDERS" _n
		file write `fh' "  SimPaths output is compared with EU-SILC, except alignment_targets/." _n _n
		file write `fh' "  File names: validation_`country'_<topic>_...; _ts_ = time series;" _n
		file write `fh' "  _dist / _hist / _cat_YYYY = one graph per year; _both / _male / _female /" _n
		file write `fh' "  _gender = sex split; numbers such as 16_65 = age range; _bu = benefit-unit" _n
		file write `fh' "  level, _ind = individual level; _hrs_work = by weekly hours band." _n
		file write `fh' "  [n graphs] = number of graph files in the folder." _n _n

		local found : dir "`out_dir'" dirs "*", respectcase
		local found : list clean found
		local tops : list top_order & found
		local extra : list found - top_order
		local tops : list tops | extra
		foreach t of local tops {
			_readme_ngraphs "`out_dir'/`t'"
			local n = r(n)
			local subs : dir "`out_dir'/`t'" dirs "*", respectcase
			local subs : list clean subs
			if "`subs'" != "" & `n' == 0 {
				* Folder that only holds subfolders (income)
				file write `fh' "  `t'/" _n
			}
			else {
				local dkey = substr("d_`t'", 1, 31)
				_readme_folder `fh' 2 "`t'/" `n' "``dkey''"
			}
			if "`subs'" != "" {
				local sub_order : list income_order & subs
				local sub_extra : list subs - income_order
				local subs : list sub_order | sub_extra
				foreach u of local subs {
					_readme_ngraphs "`out_dir'/`t'/`u'"
					local dkey = substr("d_`u'", 1, 31)
					_readme_folder `fh' 4 "`u'/" `=r(n)' "``dkey''"
				}
				if "`t'" == "income" {
					file write `fh' _col(26) "(income folders: time series plus yearly" _n
					file write `fh' _col(26) "distributions)" _n
				}
			}
		}

		file close `fh'
	}
	frame drop `fr_md'

	display in y "readme written: `out_file'"
	local written "`written' `s'"
}


/*******************************************************************************
* 5 - SUMMARY
*******************************************************************************/

if "`written'" != "" display in y "readme`country'.txt written for:`written'"
if "`not_written'" != "" display as error "readme`country'.txt not written for:`not_written'"
