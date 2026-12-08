# findata

`findata` loads **FinData**, the World Bank Group's Financial Development Data, into Stata, using the bulk files the World Bank publishes on Data360. It is plain Stata, with no Python or other packages needed.

## Installation

```stata
net install findata, from("https://raw.githubusercontent.com/ThomasRomano98/findata/main/") replace
```

## Usage

```stata
findata, clear                                   // all 16 indices, long format
findata, main noaggregates wide clear            // Financial Development Index, economies only
findata, segments(FI FM) countries(KEN UGA) years(2010/2024) clear
findata, all wide clear                          // all indices and indicators
```

Series names: `fdi` is the Financial Development Index; the other indices are `fdi_<segment>_<dimension>`, e.g. `fdi_fi_ac` (financial institutions access) or `fdi_bk` (banks). Indicators keep their Data360 code in lower case. See `help findata` for all options.

## Citation

World Bank (2026). *Financial Development Data (FinData)*. Washington, DC: World Bank.

Bertay, Feyen, Mare, Marzluf and Sourrouille (2026). *The Financial Development Data: Methodology for Measuring Financial Development*. Washington, DC: World Bank.
