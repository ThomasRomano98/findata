*! version 0.6.0  08dec2026  Thomas P. Romano
*! findata: load FinData (World Bank Financial Development Data) from Data360

program define findata, rclass
    version 14.0
    syntax [, CLEAR ALL MAIN INDicators(string) COUNtries(string)       ///
        YEARs(numlist integer) SEGments(string) DIMensions(string)      ///
        noAGGregates WIDE REFRESH noCACHE URL(string)]

    * ---- option checks -------------------------------------------------
    if c(changed) & "`clear'" == "" error 4

    if "`all'" != "" & `"`indicators'"' != "" {
        di as err "options {bf:all} and {bf:indicators()} may not be combined"
        exit 198
    }
    if "`main'" != "" {
        if `"`all'`indicators'`segments'`dimensions'"' != "" {
            di as err "option {bf:main} may not be combined with {bf:all}, " ///
                "{bf:indicators()}, {bf:segments()} or {bf:dimensions()}"
            exit 198
        }
        local segments   "_T"
        local dimensions "_T"
    }

    if `"`url'"' == "" {
        local url "https://data360files.worldbank.org/data360-data/data/WB_FINDATA"
    }

    * index: the 16 indices (FD_FDI_OVRL.csv, about 25 MB)
    * full:  all indices and indicators (WB_FINDATA.csv, about 130 MB)
    if `"`all'`indicators'"' != "" {
        local which "full"
        local file  "`url'/WB_FINDATA.csv"
    }
    else {
        local which "index"
        local file  "`url'/FD_FDI_OVRL.csv"
    }

    * ---- local copy --------------------------------------------------------
    * Downloads are kept in the folder findata inside PLUS, so that later
    * calls load in seconds. -refresh- downloads again; -nocache- skips it.
    if "`cache'" != "nocache" {
        local cachedir  "`c(sysdir_plus)'findata"
        local cachefile "`cachedir'/findata_`which'.dta"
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
        _findata_download `"`file'"'
        local dldate "`c(current_date)'"
        char _dta[findata_date] "`dldate'"
        if "`cache'" != "nocache" {
            quietly compress
            quietly save "`work'"
            quietly copy "`work'" "`cachefile'", replace
            di as txt "(saved a local copy: `cachefile')"
        }
    }

    * ---- filters -------------------------------------------------------
    if `"`indicators'"' != "" {
        _findata_keep indicator `=upper(`"`indicators'"')'
    }
    if `"`segments'"' != "" {
        _findata_keep segment `=upper(`"`segments'"')'
    }
    if `"`dimensions'"' != "" {
        _findata_keep dimension `=upper(`"`dimensions'"')'
    }
    if `"`countries'"' != "" {
        _findata_keep iso3 `=upper(`"`countries'"')'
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
    if "`aggregates'" == "noaggregates" {
        * regional, income-group and world aggregates in the current release
        foreach a in AFE AFW EAS ECS HIC LCN LIC LMC MEA NAC SAS UMC WLD {
            quietly drop if iso3 == "`a'"
        }
    }

    if _N == 0 {
        di as err "no observations match the options specified"
        exit 2000
    }

    * ---- series codes and names -----------------------------------------
    * fdi = Financial Development Index; fdi_<segment>_<dimension> = other
    * indices (e.g. fdi_fi_ac); indicators keep their code in lower case
    quietly generate str32 series = lower(indicator)
    quietly replace series = "fdi"                                        ///
        + cond(segment   != "_T", "_" + lower(segment),   "")             ///
        + cond(dimension != "_T", "_" + lower(dimension), "")             ///
        if indicator == "FD_FDI_OVRL"

    tempvar sn dn
    quietly generate str40 `sn' = ""
    quietly replace `sn' = "Overall"                         if segment == "_T"
    quietly replace `sn' = "Financial institutions"          if segment == "FI"
    quietly replace `sn' = "Financial markets"               if segment == "FM"
    quietly replace `sn' = "Banks"                           if segment == "BK"
    quietly replace `sn' = "Non-bank financial institutions" if segment == "NBFI"
    quietly replace `sn' = "Equity markets"                  if segment == "EM"
    quietly replace `sn' = "Debt markets"                    if segment == "DM"
    quietly generate str20 `dn' = ""
    quietly replace `dn' = "depth"      if dimension == "DH"
    quietly replace `dn' = "access"     if dimension == "AC"
    quietly replace `dn' = "efficiency" if dimension == "EF"

    quietly generate str244 series_name = indicator_name
    quietly replace series_name = "FinData index: " + `sn'                ///
        + cond(`dn' != "", ", " + `dn', "") if indicator == "FD_FDI_OVRL"
    quietly replace series_name = "Financial Development Index" if series == "fdi"
    drop `sn' `dn' indicator_name

    order series series_name indicator segment dimension iso3 economy ///
        year value unit_measure

    label variable series       "Series code"
    label variable series_name  "Series name"
    label variable indicator    "Data360 indicator code"
    label variable segment      "Segment code"
    label variable dimension    "Dimension code"
    label variable iso3         "Economy code (ISO3 or aggregate)"
    label variable economy      "Economy"
    label variable year         "Year"
    label variable value        "Value"
    label variable unit_measure "Unit of measure"

    * ---- wide ------------------------------------------------------------
    if "`wide'" != "" {
        isid series iso3 year
        preserve
        quietly bysort series: keep if _n == 1
        local slist
        forvalues i = 1/`=_N' {
            local s = series[`i']
            local slist `slist' `s'
            local lab_`s' = series_name[`i']
        }
        restore

        keep iso3 economy year series value
        quietly reshape wide value, i(iso3 year) j(series) string
        rename value* *
        foreach s of local slist {
            label variable `s' `"`lab_`s''"'
        }
        sort iso3 year
    }
    else {
        sort series iso3 year

        * Drop descriptive variables that take the same value in every
        * observation (e.g. series_name after -main-). Their value goes into
        * the label of -value- and the dataset notes, so nothing is lost.
        * The identifiers iso3, economy and year are always kept.
        local vlabel
        local dropped
        foreach v in series series_name indicator segment dimension unit_measure {
            quietly count if `v' != `v'[1]
            if r(N) == 0 {
                local dropped `dropped' `v'
                notes _dta: `v' = `=`v'[1]' for all observations.
                if "`v'" == "series_name"  local vlabel "`=series_name[1]'"
                if "`v'" == "unit_measure" local vunit  "`=unit_measure[1]'"
            }
        }
        if "`vlabel'" != "" & "`vunit'" != "" local vlabel "`vlabel' (`vunit')"
        else if "`vunit'" != ""               local vlabel "Value (`vunit')"
        if "`vlabel'" != "" label variable value `"`vlabel'"'
        if "`dropped'" != "" drop `dropped'
    }

    char _dta[findata_date]
    notes _dta: FinData downloaded from `file' on `dldate'.

    quietly count
    di as txt "(" as res r(N) as txt " observations; FinData downloaded on `dldate')"
    di as txt "Please cite: World Bank (2026). Financial Development Data (FinData). Washington, DC."

    return local source "`file'"
    return local date   "`dldate'"
end

* Download one FinData file, import it, and leave a tidy long dataset in memory
program define _findata_download
    args file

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
        ref_area_label time_period obs_value unit_measure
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

    rename indicator_label indicator_name
    rename ev_criteria     dimension
    rename ref_area        iso3
    rename ref_area_label  economy
    rename time_period     year
    rename obs_value       value

    quietly destring year value, replace
end

* Keep observations where -var- equals one of the listed values
program define _findata_keep
    gettoken var 0 : 0
    tempvar k
    quietly generate byte `k' = 0
    foreach c of local 0 {
        quietly replace `k' = 1 if `var' == "`c'"
    }
    quietly keep if `k'
end
