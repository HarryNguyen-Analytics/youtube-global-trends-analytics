# Data acquisition and BigQuery setup

Source: [Pranjali Paikekar — YouTube Trending Dashboard](https://github.com/PranjaliPaikekar/YouTube_Trending_Dashboard).
Download `trending_videos.csv` from the source repository and store it locally in `data/raw/`. The dataset appears synthetic; its API provenance and redistribution rights have not been established. The original CSV is not redistributed here.

The three source summaries are reference checks only: `yearly_trends.csv`, `category_summary.csv`, and `country_summary.csv`. They are not fact tables and must not be appended to the source.

## BigQuery
1. In project `my-sql-learning-421510`, create dataset `youtube_trending` (US location if creating from scratch; use the existing location if already created).
2. Create a native table from a local upload of `trending_videos.csv`.
3. Destination: `youtube_trending.raw_trending_videos`.
4. Format CSV, header rows to skip = 1, allow quoted newlines = on, encoding UTF-8, bad records allowed = 0. Turn auto-detect off and use [schema.json](schema.json) in Edit as text.
5. Run [01_data_validation.sql](../sql/01_data_validation.sql) and compare against [local validation results](../results/day1_validation.md).

No cleaning or date filtering is applied to the raw table. Keep all 23 countries; filters in later analyses can select individual countries. The fact grain in this sample is one row per synthetic video ID.

BigQuery import and execution have not been performed from this session.
