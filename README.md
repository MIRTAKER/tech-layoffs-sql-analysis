# Tech Layoffs: Data Cleaning & Exploratory Analysis (2020–2023)

An end-to-end data analysis project exploring tech industry layoffs from 2020 to 2023 — from raw, messy CSV data to a cleaned dataset and a set of visual insights.

*Built while following a guided SQL data cleaning tutorial, then extended with original EDA questions, a data-integrity debugging fix, and a current-context analysis connecting the findings to 2025–2026 layoff trends.*

#Project Overview

This project uses a public dataset of ~2,360 tech company layoff events to answer:
- Which industries were hit hardest?
- Did raising significant funding protect companies from shutting down?
- How did the pace of layoffs change over the three-year period?

**Tech stack:** MySQL (data cleaning, window functions, CTEs) → Tableau (visualization)

#Part 1: Data Cleaning

Raw data was loaded into MySQL and cleaned using SQL — no manual spreadsheet edits. Key steps:

- **Deduplication** using `ROW_NUMBER()` window functions partitioned across all relevant columns
- **Standardized text fields** — trimmed whitespace from company names, collapsed inconsistent industry labels (e.g. multiple "Crypto" variants into one), cleaned trailing punctuation from country names
- **Converted dates** from text to a proper `DATE` type using `STR_TO_DATE`
- **Handled missing data** — converted blank strings to real `NULL`s, then backfilled missing `industry` values using a self-join against other rows for the same company where available

**A real debugging story worth mentioning:** the initial CSV import silently dropped ~75% of the dataset (564 rows instead of ~2,360) due to a non-ASCII character (an accented city name) that MySQL Workbench's import wizard couldn't parse, causing it to fail silently rather than error out. Traced this down using command-line row counts, encoding checks (`file`, `grep`), and fixed it by converting the file with `iconv` before re-importing. This is a good example of validating a dataset's completeness rather than trusting an import at face value.

Full SQL script: [`Data cleaning layoff byvraj.sql`](./Data%20cleaning%20layoff%20byvraj.sql)

#Part 2: Exploratory Data Analysis

Using `GROUP BY` aggregations, CTEs, and window functions (`DENSE_RANK`, rolling `SUM() OVER`) to explore:
- Total layoffs by industry, country, company stage, and time period
- Companies that laid off 100% of staff, ranked by funding raised
- Top companies by layoffs per year
- Month-over-month rolling total of layoffs

Full SQL script: [`eda_byvraj.sql`](./eda_byvraj.sql)

#Key Findings

**1. Retail was hit hardest**
Retail led all industries with ~28K reported layoffs, followed by Consumer (~18K) and Food (~13K).

**2. Funding didn't guarantee survival**
Several companies raised significant capital and still shut down entirely (100% of staff laid off):
- Britishvolt — $2.4B raised
- BlockFi — $2B raised
- Deliveroo Australia — $1.7B raised

**3. Layoffs accelerated sharply in late 2022 / early 2023**
The cumulative layoff total stayed relatively flat through 2021, then climbed sharply starting around November 2022 — the final few months of the dataset account for a disproportionate share of total layoffs.

![Cumulative Tech Layoffs, 2020-2023](./Cumulative%20tech%20layoffs%202020%20-%202023.png)
![Which Industries Were Hit Hardest, 2020-2023](./Which%20industries%20were%20hit%20hardest%202020%20-%202023.png)
![Millions Raised, Still Shut Down](./Millions%20raised%20still%20shut%20down.png)

#Why This Still Matters

This dataset captures the first major wave of tech layoffs — driven largely by pandemic-era overhiring correcting itself. A second wave is underway in 2025–2026, this time increasingly attributed to AI-driven restructuring rather than pandemic correction. The boom-then-correction pattern visible in this data may be repeating, with a different underlying cause.

#Files in This Repo

| File | Description |
|---|---|
| `Data_cleaning_layoff_byvraj.sql` | Full data cleaning script |
| `eda_byvraj.sql` | Exploratory data analysis queries |
| `layoffs_cleaned.csv` | Final cleaned dataset |
| Tableau workbook / images | Visualizations |

---

*Based on a public tech layoffs dataset. Built as a portfolio project to demonstrate SQL data cleaning, window functions, and data visualization skills.*
