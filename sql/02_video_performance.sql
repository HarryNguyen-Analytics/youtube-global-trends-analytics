/*
============================================================
Project: YouTube Global Trends Analytics
File: 02_video_performance.sql
Purpose:
Analyse overall video performance, yearly and monthly trends,
period-over-period growth and cumulative performance.

SQL dialect: GoogleSQL
Platform: Google BigQuery

Result notes are based on previously reviewed CSV aggregates.
Queries have not been executed in BigQuery.
The dataset appears synthetic.
============================================================
*/


-- =========================================================
-- 02. VIDEO PERFORMANCE ANALYSIS
-- =========================================================

-- =========================================================
-- Video Analysis 1
-- What is the overall video performance across the dataset?
-- =========================================================

select
  count(distinct video_id) as total_videos,
  count(distinct channel_name) as total_channels,
  count(distinct category) as total_categories,
  count(distinct trending_country) as total_countries,
  sum(views) as total_views,
  sum(likes) as total_likes,
  sum(comments) as total_comments,
  round(avg(views),2) as avg_views,
  round(avg(days_to_trend),2) as avg_days_to_trend,
  round((sum(likes) + sum(comments))/sum(views)*100,2) as engagement_rate_pct
from `youtube_trending.raw_trending_videos`;

/*
Result:
The dataset contains 10,000 unique videos across 895 channels,
17 categories and 23 countries.

Total recorded views reached approximately 31.17B,
with 1.64B likes and 195.72M comments.

Videos recorded an average of 3.12M views and took
approximately 2.97 days to trend.

The overall weighted engagement rate was 5.90%.
*/


-- =========================================================
-- Video Analysis 2
-- How has video performance changed over time?
-- =========================================================

select
  extract(year from trending_date) as trending_year,
  count(distinct video_id) as total_videos,
  count(distinct channel_name) as total_channels,
  sum(views) as total_views,
  sum(likes) as total_likes,
  sum(comments) as total_comments,
  round(avg(views),2) as avg_views,
  round((sum(likes) + sum(comments))/sum(views)*100,2) as engagement_rate_pct
from `youtube_trending.raw_trending_videos`
group by trending_year
order by trending_year asc;

/*
Result:
2024 recorded the highest total views at approximately 7.83B,
despite having the lowest video count among full calendar years.

Average views per video reached approximately 5.06M in 2024,
compared with 2.21M in 2023.

Engagement rates remained relatively stable across the dataset,
ranging from 5.67% to 6.07%.

Note:
2026 contains data up to 9 April only.
Direct full-year comparisons would be misleading.
*/


-- =========================================================
-- Video Analysis 3
-- What is the monthly video performance across the analysis period?
-- =========================================================

select
  extract(year from trending_date) as trending_year,
  extract(month from trending_date) as trending_month,
  count(distinct video_id) as total_videos,
  sum(views) as total_views,
  sum(likes) as total_likes,
  sum(comments) as total_comments,
  round(avg(views),2) as avg_views,
  round((sum(likes) + sum(comments))/sum(views)*100,2) as engagement_rate_pct
from `youtube_trending.raw_trending_videos`
group by trending_year, trending_month
order by trending_year, trending_month asc;

/*
Result:
The dataset covers 76 consecutive calendar months
from January 2020 to April 2026.

November 2024 recorded the highest monthly views
at approximately 2.40B from 118 videos, with an average
of 20.32M views per video.

October and November 2024 together contributed
49.36% of total recorded views in 2024.

April 2023 recorded the highest monthly video volume
with 159 videos.

Note:
April 2026 contains data up to 9 April only.
*/


-- =========================================================
-- Video Analysis 4
-- How has yearly video performance changed compared
-- with the previous year?
-- =========================================================

with yearly_summary as (
select
  extract(year from trending_date) as trending_year,
  count(distinct video_id) as total_videos,
  sum(views) as total_views
from `youtube_trending.raw_trending_videos`
where trending_date < '2026-01-01'
group by trending_year),

prev_year_summary as (
select ys.trending_year, ys.total_videos, ys.total_views,
  lag(ys.total_videos) over (order by ys.trending_year) as prev_year_videos,
  lag(ys.total_views) over (order by ys.trending_year) as prev_year_views
from yearly_summary ys)

select pv.trending_year, pv.total_videos, pv.prev_year_videos,
  pv.total_views, pv.prev_year_views,
  round(safe_divide(pv.total_videos - pv.prev_year_videos,pv.prev_year_videos)*100,2) as yoy_video_growth_pct,
  round(safe_divide(pv.total_views - pv.prev_year_views,pv.prev_year_views)*100,2) as yoy_view_growth_pct
from prev_year_summary pv
order by pv.trending_year asc;

/*
Result:
Video volume remained relatively stable between 2020 and 2025,
while recorded views fluctuated considerably.

In 2024, total recorded views increased by approximately 109%,
despite an 8.67% decline in video volume compared with 2023.

In 2025, video volume recovered by 2.78%, while total recorded
views decreased by approximately 44%.

Note:
2026 is excluded from annual YoY comparison because
the dataset only contains records up to 9 April 2026.
The earliest observed trending date is 2 January 2020.

For a comparable 2025-2026 YoY analysis, replace the where clause
in yearly_summary with:
where extract(year from trending_date) in (2025, 2026)
  and extract(month from trending_date) <= 3
*/


-- =========================================================
-- Video Analysis 5
-- How has monthly video performance changed compared
-- with the previous month?
-- =========================================================

with monthly_summary as (
select
  extract(year from trending_date) as trending_year,
  extract(month from trending_date) as trending_month,
  count(distinct video_id) as total_videos,
  sum(views) as total_views
from `youtube_trending.raw_trending_videos`
where trending_date < '2026-04-01'
group by trending_year, trending_month),

prev_month_summary as (
select ms.trending_year, ms.trending_month, ms.total_videos, ms.total_views,
  lag(ms.total_videos) over (order by ms.trending_year, ms.trending_month) as prev_month_videos,
  lag(ms.total_views) over (order by ms.trending_year, ms.trending_month) as prev_month_views
from monthly_summary ms)

select pv.trending_year, pv.trending_month, pv.total_videos, pv.prev_month_videos,
  pv.total_views, pv.prev_month_views,
  round(safe_divide(pv.total_videos - pv.prev_month_videos,pv.prev_month_videos)*100,2) as mom_video_growth_pct,
  round(safe_divide(pv.total_views - pv.prev_month_views,pv.prev_month_views)*100,2) as mom_view_growth_pct
from prev_month_summary pv
order by pv.trending_year, pv.trending_month asc;

/*
Result:
Monthly recorded views fluctuated considerably
throughout the analysis period.

Recorded views increased by approximately 63%
in November 2024 before declining by 87% in December.

In February 2026, recorded views increased by approximately
7%, followed by a decline of approximately 46% in March.

Note:
April 2026 is excluded because the month is incomplete.
The dataset starts on 2 January 2020.
*/


-- =========================================================
-- Video Analysis 6
-- How has cumulative video performance developed over time?
-- =========================================================

with monthly_summary as (
select
  extract(year from trending_date) as trending_year,
  extract(month from trending_date) as trending_month,
  count(distinct video_id) as total_videos,
  sum(views) as total_views
from `youtube_trending.raw_trending_videos`
group by trending_year, trending_month)

select ms.trending_year, ms.trending_month, ms.total_videos, ms.total_views,
  sum(ms.total_videos) over (order by ms.trending_year, ms.trending_month) as running_total_videos,
  sum(ms.total_views) over (order by ms.trending_year, ms.trending_month) as running_total_views
from monthly_summary ms
order by ms.trending_year, ms.trending_month asc;

/*
Result:
Cumulative video volume reached 10,000 records
by April 2026.

Cumulative recorded views reached approximately 31.17B,
with a substantial increase during 2024.

Note:
April 2026 is included in cumulative analysis because
the calculation represents all available records.
Cumulative recorded views describe video-level values grouped
by trending date, not actual historical platform view growth.
*/
