# Egyptian Emigration, 1990-2024: what the data actually shows

An end-to-end data analytics project on Egyptian emigration: doctors, engineers and graduates leaving, and what actually moves the numbers.

The headline result is uncomfortable for the standard story. The size of the Egyptian-born population abroad tracks **Gulf demand for labour** (proxied by the Brent price, r = +0.84 across seven UN measurement periods) far better than it tracks **the pound's collapse** (r = -0.36). The two largest devaluations on record sit in the two weakest periods of diaspora growth after 2000.

**[Live dashboard](https://mostafaabdoelgohary2003AI.github.io/egypt-emigration-analytics/)** (English and Arabic, switch in the top corner)

The dashboard is bilingual: a language toggle switches the whole page between English (LTR) and Arabic (RTL), including chart labels and axis direction. Arabic uses the RB typeface (Regular, Bold, Light) supplied by the project owner; the web font files are in `docs/fonts/`.

## What is in the repo

| Path | What it is |
|---|---|
| `egypt_migration.db` | SQLite database with five tables, built from the raw source files |
| `sql/queries.sql` | 12 analysis queries: headline stock, growth rates, destinations, Gulf share, drivers, students, doctors, remittances |
| `docs/index.html` | The dashboard. One file, no external dependencies, data embedded as JSON so it loads anywhere |
| `docs/_template.html` + `build_dashboard.py` | The page template and the generator that injects the data and both languages |
| `docs/data.json` | The exact series the dashboard plots |
| `data/` | Cleaned series, one file per source, plus `SOURCES.md` |
| `INSIGHTS.md` | The written analysis: five findings a hiring manager can read in five minutes |

## Sources

Every number comes from a public source, retrieved in December 2026. Each series is used for what it measures, and the README says where a series is a proxy or has a break in definition.

1. **UN DESA, International Migrant Stock 2024** (POP/DB/MIG/Stock/Rev.2024), Table 1. Egyptian-born population by destination country, 1990, 1995, 2000, 2005, 2010, 2015, 2020, 2024. This is the backbone: it measures the same thing in every round, so the trend is comparable across 34 years.
2. **World Bank, World Development Indicators** (bulk download, last updated 16 December 2026). 29 indicators for Egypt plus 16 comparator and destination countries, 1960-2025: net migration, migrant stock, remittances, unemployment, inflation, official exchange rate, GDP per capita, population, tertiary enrolment.
3. **World Bank Commodity Markets ("Pink Sheet")**, updated 3 January 2025. Brent crude monthly prices averaged to annual, 1990-2024. Used as a proxy for Gulf labour demand, because no public series of Gulf work permits issued to Egyptians exists.
4. **UNESCO Institute for Statistics**, indicator 26436. Internationally mobile students from Egypt, by destination, 1998-2026 (reported to 2023; later years are incomplete in the November 2026 release).
5. **WHO Global Health Observatory**, HWF_0001 and HWF_0002. Medical doctors per 10,000 population and headcount, Egypt, 2003-2021. The 2020 step from 6.97 to 11.11 is a definition break and is labelled as one.
6. **CAPMAS, Annual Bulletin of Egyptians Obtained Approval for Emigration and Egyptians Acquired Another Nationality 2023** (DDI-EGY-CAPMAS-MigBul-2023). Administrative approvals, 247 people in 2023. Included as evidence of how far the official flow count sits from reality, not as a flow series.

Reported professional figures (Medical Syndicate, Engineers Syndicate, Saudi Engineering Authority) come from the outlets named in `INSIGHTS.md` and are presented as ranges and claims, not as measured series.

## The definitional problem, stated up front

"How many Egyptians are abroad" has at least three defensible answers:

- **4,820,002** Egyptian-born people abroad in mid-2024 (UN DESA). Counts by country of birth.
- **11.09 million** Egyptians abroad at end-2023 (CAPMAS, citing the World Bank). Counts nationals and their descendants.
- **100,000 to 243,000** Egyptian engineers abroad, depending on which Engineers Syndicate statement you read.

The difference between the first two is not an error. It is mostly the second and third generation, who are nationals of their parents' country of origin but were not born in Egypt. This project uses the UN series for trend work because it is internally consistent, and reports the official number wherever the question is about nationals.

## Method

1. Raw files downloaded from each source and kept untouched in the pipeline (`data/raw_*`).
2. Loaded into SQLite (`egypt_migration.db`) with one table per source, typed and with the source year preserved.
3. Analysis in `sql/queries.sql`, including the period-by-period comparison of diaspora growth against the two candidate drivers.
4. Dashboard generated from `docs/data.json`, which is produced by SQL, so the page and the queries cannot drift apart.

## Limitations, said plainly

- **Stock is not flow.** The UN series measures how many Egyptian-born people live in each country at a point in time. It nets out deaths, returns and reclassification, and each round revises earlier years. It is the best comparable series that exists, and it is not a departure count.
- **Seven periods is not a dataset for regression.** The correlations are descriptive. With n = 7, a regression would be decoration.
- **2020 is contaminated.** The pandemic and Saudi labour-market nationalisation both hit the 2015-2020 period, and this data cannot separate them from the currency effect.
- **No public series of Egyptian work permits by destination exists.** The Brent proxy is a proxy; it stands in for Gulf hiring, not for a count of Egyptians hired.
- **Jordan.** The third-largest destination in the UN data, and the fastest-growing since 2010, is partly a measurement artefact of Jordanian population registers. The dashboard says so where it plots it.
