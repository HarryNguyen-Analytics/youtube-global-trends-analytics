# YouTube Global Trends Analytics

A data analytics portfolio project using Google BigQuery SQL and Microsoft Power BI to explore YouTube-style video trends from 2020 to 2026.

## Objectives
- Analyse yearly video trends and YoY changes.
- Compare video performance across countries.
- Identify top-performing content categories.
- Evaluate video engagement metrics.

## Tools
- Google BigQuery (GoogleSQL)
- Power BI (DAX, Power Query)
- Git & GitHub

## Data Source

[YouTube Trending Videos Dashboard](https://github.com/PranjaliPaikekar/YouTube_Trending_Dashboard) by Pranjali Paikekar.

The dataset appears synthetic and is used for analytical practice, not real-world market claims. Its YouTube API provenance is unverified. The raw CSV is not redistributed.

| Dataset profile | Value |
|---|---:|
| Video records | 10,000 |
| Countries | 23 |
| Categories | 17 |
| Fields | 34 |
| Trending period | 2020-01-02 to 2026-04-09 |

## Data & Methodology

The source has one record per synthetic video ID. The analysis uses trending_date rather than the supplied publication year and month. All 23 countries are retained. The partial 2026 period requires like-for-like comparisons; view counts are recorded video-level metrics, not historical audience growth or regional view counts.

- [Data acquisition and BigQuery setup](data/README.md)
- [Data dictionary](data/data_dictionary.md)
- [BigQuery schema](data/schema.json)
- [SQL data validation](sql/01_data_validation.sql)
- [Day 1 validation results](results/day1_validation.md)

## Planned Dashboard

1. **Global Overview & Yearly Trends** — video volume, country distribution, time trends and YoY comparison.
2. **Category & Engagement** — category performance, views, likes and comment rates.

## Project Status

- [x] Day 1 — Repository setup, local CSV validation and BigQuery SQL preparation.
- [ ] Day 1 — Import raw table into BigQuery and verify SQL results against local checks.
- [ ] Day 2 — Data cleaning and SQL analysis.
- [ ] Day 3 — Power BI global overview.
- [ ] Day 4 — Power BI category and engagement analysis.
- [ ] Day 5 — Dashboard validation, findings and portfolio documentation.
