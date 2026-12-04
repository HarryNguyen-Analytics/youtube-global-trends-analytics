# Day 1 — Data validation

Method: local CSV profiling of all four supplied files; BigQuery SQL results have not yet been executed.

| Check | Observed result |
|---|---:|
| Source rows | 10,000 |
| Columns | 34 |
| Unique video IDs | 10,000 |
| Countries | 23 |
| Categories | 17 |
| Missing cells / blank cells | 0 / 0 |
| Exact duplicate rows / duplicate video IDs | 0 / 0 |
| Negative metric rows / zero-view rows | 0 / 0 |
| Likes or comments greater than views | 0 |
| Trending before publication / incorrect days to trend | 0 / 0 |
| Publication year or month field mismatches | 0 / 0 |
| Trending year / month-number mismatches against source year / month | 79 / 946 |
| Like / comment ratio mismatches (tolerance 0.001 percentage points) | 0 / 0 |

Publication date range: 2020-01-01 to 2026-03-30. Trending date range: 2020-01-02 to 2026-04-09. All 76 calendar months in the trending range contain records.

## Yearly coverage

| Trending year | Videos |
|---|---:|
| 2020 | 1,593 |
| 2021 | 1,586 |
| 2022 | 1,557 |
| 2023 | 1,695 |
| 2024 | 1,548 |
| 2025 | 1,591 |
| 2026 (partial) | 430 |

Selected markets: US 2,584; IN 1,478; GB 701; AU 197. All 23 countries are retained.

## Source summary reconciliation

All three reference summaries total 10,000 videos. Counts match the raw CSV for every category (17), country (23) and **publication year** (7). The supplied yearly summary is not a trending-year summary. Recompute future metrics from the raw fact table.

## Decisions

- Use trending_date for the trending time series; retain publish_date for time-to-trend analysis.
- Do not compare partial 2026 to full 2025; use matching YTD dates or exclude partial years from annual growth.
- Recalculate engagement measures from base counts, with explicit metric definitions. Do not treat the source engagement score as a standard YouTube KPI.
- Treat all findings as simulated-data analytical practice, not evidence of real YouTube behaviour.
- Keep one fact table; no need to import summary CSVs.
