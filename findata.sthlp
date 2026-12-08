{smcl}
{* *! version 0.7.0  08dec2026}{...}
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
{synopt:{it:(default)}}the 16 financial development indices{p_end}
{synopt:{opt all}}the 16 indices and the 67 indicators{p_end}
{synopt:{opt ser:ies(codes)}}only the listed indices or indicators, e.g. {cmd:series(OFD FI FM)}{p_end}

{syntab:Filters}
{synopt:{opt coun:tries(codes)}}ISO 3 country codes, e.g. {cmd:countries(KEN UGA)}{p_end}
{synopt:{opt year:s(numlist)}}years, e.g. {cmd:years(2010/2024)}{p_end}
{synopt:{opt agg:regates}}also load regional, income-group and world aggregates{p_end}

{syntab:Output}
{synopt:{opt long}}one observation per series, economy and year{p_end}
{synopt:{opt clear}}replace the data in memory{p_end}
{synopt:{opt refresh}}download FinData again instead of using the local copy{p_end}
{synopt:{opt nocache}}do not keep a local copy{p_end}
{synopt:{opt url(string)}}alternative location of the FinData files{p_end}
{synoptline}


{title:Description}

{pstd}
{cmd:findata} downloads FinData, the World Bank Group's Financial Development
Data, from the World Bank's Data360 platform and loads it into memory. By
default it loads the 16 financial development indices for every economy, with
one observation per economy and year and one variable per index, as in the data
file on the FinData website.

{pstd}
Variable names follow the FinData website file: {cmd:cn} (country name),
{cmd:cncode} (ISO 3 code) and {cmd:year}, then one variable per series:

{p2colset 9 24 26 2}{...}
{p2col:{cmd:OFD}}Overall Financial Development index{p_end}
{p2col:{cmd:FI}, {cmd:FM}}Financial Institutions and Financial Markets indices{p_end}
{p2col:{cmd:FI_depth} ...}depth, access and efficiency indices of each pillar
({cmd:FI_depth}, {cmd:FI_access}, {cmd:FI_eff}, {cmd:FM_depth}, {cmd:FM_access}, {cmd:FM_eff}){p_end}
{p2col:{cmd:BK}, {cmd:NB}}Banks and Non-Bank Financial Institutions indices{p_end}
{p2col:{cmd:EM}, {cmd:DM}}Equity Markets and Debt Markets indices{p_end}
{p2col:{cmd:Depth} ...}Financial Depth, Access and Efficiency indices
({cmd:Depth}, {cmd:Access}, {cmd:Efficiency}){p_end}
{p2col:{cmd:SCO}{it:xxx}{cmd:01} ...}the 34 core indicators{p_end}
{p2col:{cmd:SSU}{it:xxx}{cmd:01} ...}the 33 supplementary indicators{p_end}
{p2colreset}{...}

{pstd}
Each variable is labelled with the series name; its unit of measure is in the
variable's notes (type {cmd:notes}).


{title:Options}

{phang}
{opt all} loads the 16 indices and all 67 indicators. This downloads the full
FinData file (about 130 MB) the first time.

{phang}
{opt series(codes)} loads only the listed series, using the codes above, for
example {cmd:series(OFD FI FM)} or {cmd:series(OFD SCOIMF01)}. Codes are not
case sensitive. Listing any indicator downloads the full FinData file the first
time.

{phang}
{opt countries(codes)} keeps only the listed economies (ISO 3 codes).

{phang}
{opt years(numlist)} keeps only the listed years.

{phang}
{opt aggregates} also loads the regional, income-group and world aggregates,
which are excluded by default. They are added to the economies, with their
code in {cmd:cncode} and their name in {cmd:cn}; the variable {cmd:type} tells
them apart ({cmd:Economy}, {cmd:Region}, {cmd:Income group} or {cmd:World}).

{phang}
{opt long} gives one observation per series, economy and year, with the
variables {cmd:series}, {cmd:series_name}, {cmd:cncode}, {cmd:cn}, {cmd:year},
{cmd:value} and {cmd:unit}. Variables that take the same value in every
observation, such as {cmd:series_name} when only one series is loaded, are
dropped; their value is recorded in the dataset notes and in the label of
{cmd:value}.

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

{pstd}All 16 indices{p_end}
{phang2}{cmd:. findata, clear}{p_end}

{pstd}Overall, financial institutions and financial markets indices for Kenya and Uganda since 2010{p_end}
{phang2}{cmd:. findata, series(OFD FI FM) countries(KEN UGA) years(2010/2024) clear}{p_end}

{pstd}All indices and indicators{p_end}
{phang2}{cmd:. findata, all clear}{p_end}

{pstd}Overall index for economies and aggregates, long format{p_end}
{phang2}{cmd:. findata, series(OFD) aggregates long clear}{p_end}


{title:Notes}

{pstd}
The first call downloads FinData from Data360, which can take a few minutes:
the index file is about 25 MB and the full file about 130 MB. {cmd:findata}
then keeps a copy in the folder {cmd:findata} inside your PLUS directory (type
{cmd:sysdir} to see where), so later calls load in seconds. It shows the date
of the copy it uses. Specify {opt refresh} to download FinData again.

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
{synopt:{cmd:r(date)}}date the data were downloaded{p_end}


{title:Citation}

{pstd}
When using FinData, cite both the database and the methodological note:

{pstd}
Bertay, Ata Can; Feyen, Erik; Mare, Davide Salvatore; Marzluf, Jose;
Sourrouille, Diego M. 2026. {it:The Financial Development Data: Methodology for}
{it:Measuring Financial Development}. Washington, DC: World Bank Group.

{pstd}
Indicate the version or download date of the data used.


{title:Author}

{pstd}
Thomas P. Romano, World Bank{p_end}
