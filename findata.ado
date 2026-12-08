*! version 0.7.0  08dec2026  Thomas P. Romano
*! findata: load FinData (World Bank Financial Development Data) from Data360

program define findata, rclass
    version 14.0
    syntax [, CLEAR ALL SERies(string) COUNtries(string)                ///
        YEARs(numlist integer) AGGregates LONG REFRESH noCACHE URL(string)]

    * ---- option checks -------------------------------------------------
    if c(changed) & "`clear'" == "" error 4

    if "`all'" != "" & `"`series'"' != "" {
        di as err "options {bf:all} and {bf:series()} may not be combined"
        exit 198
    }

    if `"`url'"' == "" {
        local url "https://data360files.worldbank.org/data360-data/data/WB_FINDATA"
    }

    * The 16 indices, in the order of the FinData website file
    local indices OFD FI FM FI_depth FI_access FI_eff FM_depth FM_access ///
        FM_eff BK NB EM DM Depth Access Efficiency

    * index: the 16 indices (FD_FDI_OVRL.csv, about 25 MB)
    * full:  indices and indicators (WB_FINDATA.csv, about 130 MB)
    local which "index"
    if "`all'" != "" local which "full"
    foreach s of local series {
        local isindex 0
        foreach i of local indices {
            if lower("`s'") == lower("`i'") local isindex 1
        }
        if !`isindex' local which "full"
    }
    if "`which'" == "full" local file "`url'/WB_FINDATA.csv"
    else                   local file "`url'/FD_FDI_OVRL.csv"

    * ---- local copy --------------------------------------------------------
    * Downloads are kept in the folder findata inside PLUS, so that later
    * calls load in seconds. -refresh- downloads again; -nocache- skips it.
    * The number in the file name changes when the stored layout changes.
    if "`cache'" != "nocache" {
        local cachedir  "`c(sysdir_plus)'findata"
        local cachefile "`cachedir'/findata_`which'_2.dta"
        capture mkdir "`cachedir'"
        mata: st_local("ok", strofreal(direxists(st_local("cachedir"))))
        if "`ok'" != "1" {
            di as err "could not create the folder `cachedir' for the local copy"
            di as err "specify {bf:nocache} to download without keeping a local copy"
            exit 603
        }
    }

    * The data are loaded from, and saved through, a temporary file, so that
    * a later -save, replace- by the user cannot overwrite the local copy.
    tempfile work
    capture confirm file "`cachefile'"
    if "`cache'" != "nocache" & "`refresh'" == "" & !_rc {
        quietly copy "`cachefile'" "`work'", replace
        use "`work'", clear
        local dldate : char _dta[findata_date]
        di as txt "(using the copy of FinData downloaded on `dldate';" ///
            " specify {bf:refresh} to download it again)"
    }
    else {
        _findata_download `"`file'"' `"`indices'"'
        local dldate "`c(current_date)'"
        char _dta[findata_date] "`dldate'"
        if "`cache'" != "nocache" {
            quietly compress
            quietly save "`work'"
            quietly copy "`work'" "`cachefile'", replace
            di as txt "(saved a local copy: `cachefile')"
        }
    }

    * ---- aggregates ------------------------------------------------------
    * Regional, income-group and world aggregates are dropped unless
    * -aggregates- is specified; then -type- tells them apart from economies.
    local regions AFE AFW EAS ECS LCN MEA NAC SAS
    local incomes HIC UMC LMC LIC
    quietly generate str12 type = "Economy"
    foreach a of local regions {
        quietly replace type = "Region" if cncode == "`a'"
    }
    foreach a of local incomes {
        quietly replace type = "Income group" if cncode == "`a'"
    }
    quietly replace type = "World" if cncode == "WLD"
    if "`aggregates'" == "" {
        quietly drop if type != "Economy"
        drop type
    }

    * ---- filters -------------------------------------------------------
    if `"`series'"' != "" {
        _findata_keep series `series'
    }
    if `"`countries'"' != "" {
        _findata_keep cncode `countries'
    }
    if "`years'" != "" {
        tempvar k
        quietly generate byte `k' = 0
        foreach y of local years {
            quietly replace `k' = 1 if year == `y'
        }
        quietly keep if `k'
        drop `k'
    }
    if _N == 0 {
        di as err "no observations match the options specified"
        exit 2000
    }

    local idvars cncode cn
    if "`aggregates'" != "" local idvars cncode cn type

    label variable year "Year"
    if "`aggregates'" != "" {
        label variable cncode "Economy or aggregate code"
        label variable cn     "Economy or aggregate name"
        label variable type   "Economy, region, income group or world"
    }
    else {
        label variable cncode "ISO 3 country code"
        label variable cn     "Country name"
    }

    * ---- long --------------------------------------------------------------
    if "`long'" != "" {
        order series series_name `idvars' year value unit
        sort series cncode year
        label variable series      "Series code"
        label variable series_name "Series name"
        label variable value       "Value"
        label variable unit        "Unit of measure"

        * Drop descriptive variables that take the same value in every
        * observation (e.g. series_name when one series is loaded). Their
        * value goes into the dataset notes and the label of -value-.
        local dropped
        local vlabel
        local vunit
        foreach v in series series_name unit {
            quietly count if `v' != `v'[1]
            if r(N) == 0 {
                local dropped `dropped' `v'
                notes _dta: `v' = `=`v'[1]' for all observations.
                if "`v'" == "series_name" local vlabel "`=series_name[1]'"
                if "`v'" == "unit"        local vunit  "`=unit[1]'"
            }
        }
        if "`vlabel'" != "" & "`vunit'" != "" local vlabel "`vlabel' (`vunit')"
        else if "`vunit'" != ""               local vlabel "Value (`vunit')"
        if "`vlabel'" != "" label variable value `"`vlabel'"'
        if "`dropped'" != "" drop `dropped'
    }

    * ---- wide (default) ----------------------------------------------------
    else {
        isid series cncode year
        preserve
        quietly bysort series: keep if _n == 1
        local slist
        forvalues i = 1/`=_N' {
            local s = series[`i']
            local slist `slist' `s'
            local lab_`s'  = series_name[`i']
            local unit_`s' = unit[`i']
        }
        restore

        keep `idvars' year series value
        quietly reshape wide value, i(cncode year) j(series) string
        rename value* *
        foreach s of local slist {
            label variable `s' `"`lab_`s''"'
            notes `s': Unit: `unit_`s''
        }

        * column order of the FinData website file; any series not in this
        * list follows at the end
        local siteorder `indices'                                          ///
            SCOIMF01 SCOIMF02 SCOBIS01 SCOFIN01 SCOFIN02 SCOFIN03 SCOESS02 ///
            SCOESS01 SCOFIT01 SCOFIT02 SCOFIT04 SCOFIT03 SCOFSI01 SCOFSI02 ///
            SCONBF01 SCONBF02 SCONBF03 SCOSEX01 SCOSEX02 SCOPIT01 SCOPIT02 ///
            SCOSEX04 SCOPIT03 SCOPIT04 SCOSEX03 SCOBBG02 SCOBBG01 SCOBIS02 ///
            SCOBIS03 SCODEA01 SCODEA02 SCODEA03 SCOBBG03 SCOIMF03 SSUAXC01 ///
            SSUAXC02 SSUAXC03 SSUESS01 SSUESS02 SSUESS03 SSUFAS01 SSUFAS02 ///
            SSUFAS03 SSUFAS04 SSUFAS05 SSUFAS06 SSUFIN01 SSUFIT01 SSUFIT02 ///
            SSUFIT10 SSUFIT11 SSUFIT12 SSUFIT13 SSUFIT14 SSUFSI01 SSUFSI02 ///
            SSUIMF01 SSUIMF02 SSUIMF03 SSUIRS01 SSUOTH01 SSUOTH02 SSUREM01 ///
            SSUSUS01 SSUSUS02 SSUSUS03 SSUSUS04
        local present
        foreach s of local siteorder {
            capture confirm variable `s', exact
            if !_rc local present `present' `s'
        }
        order cn cncode `=cond("`aggregates'" != "", "type", "")' year `present'
        sort cncode year
    }

    char _dta[findata_date]
    notes _dta: FinData downloaded from `file' on `dldate'.

    quietly count
    di as txt "(" as res r(N) as txt " observations; FinData downloaded on `dldate')"
    di as txt "Please cite: Bertay, Feyen, Mare, Marzluf and Sourrouille (2026)." ///
        " The Financial Development Data: Methodology for Measuring Financial" ///
        " Development. Washington, DC: World Bank Group."

    return local source "`file'"
    return local date   "`dldate'"
end

* Download one FinData file, import it, and leave a tidy long dataset in
* memory: series series_name cncode cn year value unit
program define _findata_download
    args file indices

    tempfile tmp
    local csv "`tmp'.csv"

    di as txt "Downloading `file'..."
    capture copy "`file'" "`csv'", replace
    if _rc {
        local rc = _rc
        di as err "could not download `file'"
        di as err "check your internet connection, or whether the file has moved (see option {bf:url()})"
        exit `rc'
    }

    capture noisily quietly import delimited using "`csv'", clear      ///
        varnames(1) case(lower) stringcols(_all) encoding("utf-8")    ///
        bindquotes(strict)
    local rc = _rc
    capture erase "`csv'"
    if `rc' exit `rc'

    local needed indicator indicator_label segment ev_criteria ref_area ///
        ref_area_label time_period obs_value unit_measure_label
    foreach v of local needed {
        capture confirm variable `v'
        if _rc {
            quietly ds
            di as err "unexpected file layout in `file': variable `v' not found"
            di as err "variables in file: `r(varlist)'"
            exit 111
        }
    }
    keep `needed'

    * the files have a row for every economy-year, with an empty value
    * where there are no data; drop those rows
    quietly drop if obs_value == ""

    * Series codes as in the FinData website file: indicators drop the FD_
    * prefix (FD_SCOIMF01 -> SCOIMF01); the 16 indices share the Data360 code
    * FD_FDI_OVRL and are told apart by segment and dimension.
    quietly generate str12 series = subinstr(indicator, "FD_", "", 1)
    tempvar idx seg dim
    quietly generate byte `idx' = indicator == "FD_FDI_OVRL"
    quietly generate str4 `seg' = cond(segment == "NBFI", "NB", segment)
    quietly generate str12 `dim' = ""
    quietly replace `dim' = "depth"  if ev_criteria == "DH"
    quietly replace `dim' = "access" if ev_criteria == "AC"
    quietly replace `dim' = "eff"    if ev_criteria == "EF"
    quietly replace series = `seg' + cond(`dim' != "", "_" + `dim', "") ///
        if `idx' & segment != "_T"
    quietly replace series = "OFD"        if `idx' & segment == "_T" & ev_criteria == "_T"
    quietly replace series = "Depth"      if `idx' & segment == "_T" & ev_criteria == "DH"
    quietly replace series = "Access"     if `idx' & segment == "_T" & ev_criteria == "AC"
    quietly replace series = "Efficiency" if `idx' & segment == "_T" & ev_criteria == "EF"

    tempvar known
    quietly generate byte `known' = !`idx'
    foreach i of local indices {
        quietly replace `known' = 1 if series == "`i'"
    }
    quietly count if !`known'
    if r(N) {
        di as err "unexpected segment and dimension codes for FD_FDI_OVRL in `file'"
        exit 459
    }

    * Series names: the index names of the FinData website file; for
    * indicators, the Data360 indicator name
    quietly generate str244 series_name = indicator_label
    quietly replace series_name = "Overall Financial Development index"   if series == "OFD"
    quietly replace series_name = "Financial Institutions index"          if series == "FI"
    quietly replace series_name = "Financial Markets index"               if series == "FM"
    quietly replace series_name = "Financial Institutions Depth index"    if series == "FI_depth"
    quietly replace series_name = "Financial Institutions Access index"   if series == "FI_access"
    quietly replace series_name = "Financial Institutions Efficiency index" if series == "FI_eff"
    quietly replace series_name = "Financial Markets Depth index"         if series == "FM_depth"
    quietly replace series_name = "Financial Markets Access index"        if series == "FM_access"
    quietly replace series_name = "Financial Markets Efficiency index"    if series == "FM_eff"
    quietly replace series_name = "Banks index"                           if series == "BK"
    quietly replace series_name = "Non-Bank Financial Institutions index" if series == "NB"
    quietly replace series_name = "Equity Markets index"                  if series == "EM"
    quietly replace series_name = "Debt Markets index"                    if series == "DM"
    quietly replace series_name = "Financial Depth index"                 if series == "Depth"
    quietly replace series_name = "Financial Access index"                if series == "Access"
    quietly replace series_name = "Financial Efficiency index"            if series == "Efficiency"

    rename ref_area           cncode
    rename ref_area_label     cn
    rename time_period        year
    rename obs_value          value
    rename unit_measure_label unit
    quietly replace unit = "Index score (0-100)" if `idx'

    keep series series_name cncode cn year value unit
    quietly destring year value, replace
end

* Keep observations where -var- equals one of the listed values (ignoring
* case); stop with an error if a listed value does not occur in the data
program define _findata_keep
    gettoken var 0 : 0
    tempvar k
    quietly generate byte `k' = 0
    foreach c of local 0 {
        quietly count if lower(`var') == lower("`c'")
        if r(N) == 0 {
            di as err "`c' not found in `var'"
            exit 111
        }
        quietly replace `k' = 1 if lower(`var') == lower("`c'")
    }
    quietly keep if `k'
end
