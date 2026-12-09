# findata

`findata` loads **FinData**, the World Bank Group's Financial Development Data, into Stata from the bulk files the World Bank publishes on Data360. It is plain Stata (version 14 or later), with no Python or other packages needed.

## Installation

```stata
net install findata, from("https://raw.githubusercontent.com/ThomasRomano98/findata/main/") replace
```

## Usage

```stata
findata, clear                       // the 16 indices: cn cncode year OFD FI FM ...
findata, all clear                   // the 16 indices and the 67 indicators
findata, series(OFD FI FM) countries(KEN UGA) years(2010/2024) clear
findata, series(OFD) aggregates long clear
```

Variable names follow the data file on the FinData website: `cn`, `cncode` and `year`, then one variable per series (`OFD`, `FI`, `FM`, `FI_depth`, …, `SCOIMF01`, …). Regional, income-group and world aggregates are excluded unless you specify `aggregates`. The first call downloads the data; later calls use a local copy (`refresh` downloads again). See `help findata` for all options.

## Citation

When using FinData, cite both the database and the methodological note:

Bertay, Ata Can; Feyen, Erik; Mare, Davide Salvatore; Marzluf, Jose; Sourrouille, Diego M. 2026. *The Financial Development Data: Methodology for Measuring Financial Development*. Washington, DC: World Bank Group.

## Data inquiries

For questions about FinData, its methodology, indicators or data, please write to [findata@worldbankgroup.org](mailto:findata@worldbankgroup.org).

## Terms of use

The use of World Bank datasets, including FinData, is governed by the [Terms of Use for Datasets](https://www.worldbank.org/en/about/legal/terms-of-use-for-datasets). The use of the Data360 files that `findata` downloads is governed by the [World Bank Terms and Conditions](https://www.worldbank.org/en/about/legal/terms-and-conditions). Check the definitions of each series in the FinData metadata and methodological note before use.

## Suggestions and problems

Please make any enhancement suggestions and/or report any problems at the [Issues and Suggestions page](https://github.com/ThomasRomano98/findata/issues). An R version is available at [findata-r](https://github.com/ThomasRomano98/findata-r).
