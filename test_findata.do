* test_findata.do: run after installing findata (or from the folder holding findata.ado)
* Expected counts are from the release downloaded on 8 Dec 2026.
* Timers: 1 = indices, fresh download   2 = indices, local copy
*         3 = all, fresh download       4 = all, local copy

clear all
set more off
timer clear

* 1. Default: all 16 indices, long (fresh download, then local copy)
timer on 1
findata, refresh clear
timer off 1

timer on 2
findata, clear
timer off 2

describe
tab series
* indicator and unit_measure are the same for all indices, so they are dropped
capture confirm variable indicator
assert _rc
capture confirm variable unit_measure
assert _rc
confirm variable series series_name segment dimension iso3 economy year value
quietly levelsof series
assert r(r) == 16
assert _N == 57513

* 1b. Main index, long: only identifiers and value are left
findata, main clear
describe
confirm variable iso3 economy year value
assert c(k) == 4
notes

* 2. Main index, economies only, wide
findata, main noaggregates wide clear
quietly levelsof iso3
assert r(r) == 147
summarize year fdi

* 3. Filters
findata, segments(FI FM) countries(ken uga) years(2010/2024) clear
tab series iso3
assert inlist(iso3, "KEN", "UGA") & inrange(year, 2010, 2024)

* 4. Everything, wide (fresh download, then local copy)
timer on 3
findata, all wide refresh clear
timer off 3

timer on 4
findata, all wide clear
timer off 4

describe, short
assert c(k) == 86

* 5. Option conflicts should fail with error 198
capture findata, main all clear
assert _rc == 198

* 6. -save, replace- must not overwrite the local copy
findata, main clear
capture save, replace
findata, clear
assert _N == 57513

display as result "All tests passed."
timer list
