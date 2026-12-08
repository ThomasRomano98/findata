{smcl}
{* *! version 0.6.0  08dec2026}{...}
{title:Title}

{phang}
{bf:findata} {hline 2} Load FinData (World Bank Financial Development Data) from Data360


{title:Syntax}

{p 8 16 2}
{cmd:findata} [{cmd:,} {it:options}]

{synoptset 24 tabbed}{...}
{synopthdr}
{synoptline}
{syntab:What to load}
{synopt:{opt main}}Financial Development Index only{p_end}
{synopt:{opt seg:ments(codes)}}indices for the listed segments{p_end}
{synopt:{opt dim:ensions(codes)}}indices for the listed dimensions{p_end}
{synopt:{opt ind:icators(codes)}}the listed Data360 indicator codes{p_end}
{synopt:{opt all}}all indices and all indicators{p_end}

{syntab:Filters}
{synopt:{opt coun:tries(codes)}}ISO3 economy codes, e.g. {cmd:countries(KEN UGA)}{p_end}
{synopt:{opt year:s(numlist)}}years, e.g. {cmd:years(2010/2024)}{p_end}
{synopt:{opt noagg:regates}}drop regional, income-group and world aggregates{p_end}

{syntab:Output}
{synopt:{opt wide}}one variable per series, one observation per economy-year{p_end}
{synopt:{opt clear}}replace the data in memory{p_end}
{synopt:{opt refresh}}download FinData again instead of using the local copy{p_end}
{synopt:{opt nocache}}do not keep a local copy{p_end}
{synopt:{opt url(string)}}alternative location of the FinData files{p_end}
{synoptline}


{title:Description}

{pstd}
{cmd:findata} downloads FinData, the World Bank Group's Financial Development
Data, from the World Bank's Data360 platform and loads it into memory. By
default it loads all 16 financial development indices for every economy and
year, in long format.

{pstd}
All 16 indices share the Data360 indicator code {cmd:FD_FDI_OVRL} and are
distinguished by {cmd:segment} and {cmd:dimension}:

{p2colset 9 22 24 2}{...}
{p2col:Segment}{p_end}
{p2col:{cmd:_T}}overall{p_end}
{p2col:{cmd:FI}}financial institutions{p_end}
{p2col:{cmd:FM}}financial markets{p_end}
{p2col:{cmd:BK}}banks{p_end}
{p2col:{cmd:NBFI}}non-bank financial institutions{p_end}
{p2col:{cmd:EM}}equity markets{p_end}
{p2col:{cmd:DM}}debt markets{p_end}

{p2col:Dimension}{p_end}
{p2col:{cmd:_T}}overall{p_end}
{p2col:{cmd:DH}}depth{p_end}
{p2col:{cmd:AC}}access{p_end}
{p2col:{cmd:EF}}efficiency{p_end}
{p2colreset}{...}

{pstd}
For convenience, {cmd:findata} creates a {cmd:series} variable: {cmd:fdi} is the
Financial Development Index, and the other indices are named
{cmd:fdi_}{it:segment}{cmd:_}{it:dimension}, for example {cmd:fdi_fi_ac} (financial
institutions access) or {cmd:fdi_bk} (banks). Indicators keep their Data360 code
in lower case, for example {cmd:fd_scobis01}. With {opt wide}, these become the
variable names.

{pstd}
In long format, {cmd:findata} drops descriptive variables that take the same
value in every observation, for example {cmd:series_name} after {opt main}, or
{cmd:indicator} when only indices are loaded. Their value is recorded in the
dataset notes (type {cmd:notes}) and, for the series name and unit, in the
variable label of {cmd:value}. The identifiers {cmd:iso3}, {cmd:economy} and
{cmd:year} are always kept.


{title:Options}

{phang}
{opt main} loads only the Financial Development Index. It is equivalent to
{cmd:segments(_T) dimensions(_T)}.

{phang}
{opt segments(codes)} and {opt dimensions(codes)} keep only the listed segments
and dimensions. For example, {cmd:segments(FI FM) dimensions(_T)} loads the
financial institutions and financial markets indices.

{phang}
{opt indicators(codes)} loads the listed Data360 indicator codes, for example
{cmd:indicators(FD_SCOBIS01 FD_SCOIMF01)}. This downloads the full FinData file
and may take longer.

{phang}
{opt all} loads all indices and all indicators. This downloads the full FinData
file and may take longer.

{phang}
{opt countries(codes)} keeps only the listed economies (ISO3 codes, or aggregate
codes such as {cmd:WLD} or {cmd:HIC}).

{phang}
{opt years(numlist)} keeps only the listed years.

{phang}
{opt noaggregates} drops regional, income-group and world aggregates and keeps
economies only.

{phang}
{opt wide} reshapes the data to one observation per economy and year, with one
variable per series.

{phang}
{opt clear} replaces the data in memory, even if they have not been saved.

{phang}
{opt refresh} downloads FinData from Data360 again and replaces the local copy.
Use it after a new FinData release.

{phang}
{opt nocache} neither uses nor saves a local copy. Use it if {cmd:findata}
cannot create the folder for the local copy.

{phang}
{opt url(string)} sets the folder from which FinData is downloaded. It is
needed only if the files move.


{title:Examples}

{pstd}All 16 indices, long format{p_end}
{phang2}{cmd:. findata, clear}{p_end}

{pstd}Financial Development Index for economies only, one variable per index{p_end}
{phang2}{cmd:. findata, main noaggregates wide clear}{p_end}

{pstd}Financial institutions and financial markets indices for Kenya and Uganda since 2010{p_end}
{phang2}{cmd:. findata, segments(FI FM) countries(KEN UGA) years(2010/2024) clear}{p_end}

{pstd}Everything, one variable per series{p_end}
{phang2}{cmd:. findata, all wide clear}{p_end}


{title:Notes}

{pstd}
The first call downloads FinData from Data360, which can take a few minutes:
the index file is about 25 MB and the full file about 130 MB. {cmd:findata} then keeps a copy in the folder
{cmd:findata} inside your PLUS directory (type {cmd:sysdir} to see where), so
later calls load in seconds. It shows the date of the copy it uses. Specify
{opt refresh} to download FinData again.

{pstd}
Index values for past years can change between releases. Use a single release
throughout an analysis and cite the data vintage. {cmd:findata} records the
download date in the dataset notes; type {cmd:notes} to see it.


{title:Stored results}

{pstd}
{cmd:findata} stores the following in {cmd:r()}:

{synoptset 15 tabbed}{...}
{p2col 5 15 19 2: Macros}{p_end}
{synopt:{cmd:r(source)}}URL of the file downloaded{p_end}


{title:Citation}

{pstd}
World Bank (2026). {it:Financial Development Data (FinData)}. Washington, DC:
World Bank. {browse "https://www.worldbank.org/en/findata"}

{pstd}
Bertay, Feyen, Mare, Marzluf and Sourrouille (2026). {it:The Financial Development}
{it:Data: Methodology for Measuring Financial Development}. Washington, DC: World Bank.


{title:Author}

{pstd}
Thomas P. Romano, World Bank{p_end}
