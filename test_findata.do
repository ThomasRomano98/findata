* test_findata.do: run after installing findata
* Expected counts are from the release downloaded on 8 Dec 2026.
* Timers: 1 = indices, fresh download   2 = indices, local copy
*         3 = all, fresh download       4 = all, local copy

clear all
set more off
timer clear

* 1. Default: 16 indices, wide, economies only (fresh download, then local copy)
timer on 1
findata, refresh clear
timer off 1

timer on 2
findata, clear
timer off 2

describe
* same first columns, labels and country names as the FinData website file
unab first : *
assert "`: word 1 of `first''" == "cn" & "`: word 2 of `first''" == "cncode" & "`: word 3 of `first''" == "year"
confirm variable OFD FI FM FI_depth FI_access FI_eff FM_depth FM_access FM_eff ///
    BK NB EM DM Depth Access Efficiency, exact
assert c(k) == 3 + 16
assert "`: variable label OFD'" == "Overall Financial Development index"
assert "`: variable label cn'" == "Country name"
assert cn == "Viet Nam" if cncode == "VNM"
notes OFD
* balanced panel: 147 economies x 2000-2024, no aggregates
quietly levelsof cncode
assert r(r) == 147
assert _N == 147 * 25
assert !inlist(cncode, "WLD", "HIC", "AFE")
summarize OFD

* 2. Long format with aggregates: 16 series x 160 economies and aggregates x 25 years
findata, long aggregates clear
assert _N == 64000
count if !missing(value)
assert r(N) == 57513
tab type if series == "OFD" & year == 2024

* 3. Selected series, countries and years
findata, series(ofd fi fm) countries(ken uga) years(2010/2024) clear
describe
assert c(k) == 3 + 3
assert _N == 2 * 15
assert inlist(cncode, "KEN", "UGA") & inrange(year, 2010, 2024)

* 4. Long format with one series: constant variables are dropped
findata, series(OFD) long clear
assert c(k) == 4
assert _N == 147 * 25
notes

* 5. Everything (fresh download, then local copy)
timer on 3
findata, all refresh clear
timer off 3

timer on 4
findata, all clear
timer off 4

describe, short
assert c(k) == 3 + 83
assert _N == 216 * 45
assert "`: variable label SCOIMF01'" == "Private credit by deposit money banks to GDP (%)"

* 6. Errors: conflicting options, unknown series or country
capture findata, all series(OFD) clear
assert _rc == 198
capture findata, series(XYZ) clear
assert _rc == 111
capture findata, countries(AFE) clear
assert _rc == 111

* 7. -save, replace- must not overwrite the local copy
findata, series(OFD) clear
capture save, replace
findata, long aggregates clear
assert _N == 64000

display as result "All tests passed."
timer list
