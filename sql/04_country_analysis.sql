/*
============================================================
Project: YouTube Global Trends Analytics
File: 04_country_analysis.sql
Purpose:
Analyse country performance, contribution, category ranking,
year-over-year growth and engagement.

SQL dialect: GoogleSQL
Platform: Google BigQuery

The dataset is synthetic. Recorded video-level views and
engagement are associated with trending countries, not
necessarily with audiences located in those countries.
These queries have not been executed in BigQuery.
============================================================
*/


-- =========================================================
-- 04. COUNTRY ANALYSIS
-- =========================================================

-- =========================================================
-- Country Analysis 1
-- Which countries generate the highest recorded video
-- volume, views and average video performance?
-- =========================================================

select trending_country,
  count(distinct video_id) as total_videos,
  count(distinct channel_name) as total_channels,
  count(distinct category) as total_categories,
  sum(views) as total_views,
  round(avg(views),2) as avg_views,
  round(avg(days_to_trend),2) as avg_days_to_trend
from `youtube_trending.raw_trending_videos`
group by trending_country
order by total_views desc;

/*
Result:
Pending query execution and result validation.

Note:
Recorded views represent video-level view counts
associated with each trending country.

They do not represent views generated exclusively
by audiences within that country.
*/


-- =========================================================
-- Country Analysis 2
-- How much does each trending country contribute to
-- overall video volume and recorded views?
-- =========================================================

with country_summary as (
select
  trending_country,
  count(distinct video_id) as total_videos,
  sum(views) as total_views
from `youtube_trending.raw_trending_videos`
group by trending_country),

grand_total_summary as (
select cs.trending_country, cs.total_videos, cs.total_views,
  sum(cs.total_videos) over () as grand_total_videos,
  sum(cs.total_views) over () as grand_total_views
from country_summary cs)

select gs.trending_country, gs.total_videos, gs.total_views,
  gs.grand_total_videos, gs.grand_total_views,
  round(safe_divide(gs.total_videos,gs.grand_total_videos)*100,2) as video_contribution_pct,
  round(safe_divide(gs.total_views,gs.grand_total_views)*100,2) as view_contribution_pct
from grand_total_summary gs
order by view_contribution_pct desc;

/*
Result:
Pending query execution and result validation.

Note:
Contribution is calculated based on the recorded
video volume and views associated with each
trending country.

View contribution does not represent the actual
geographic distribution of YouTube audiences.
*/


-- =========================================================
-- Country Analysis 3
-- Which are the top 5 content categories by recorded
-- views within each trending country?
-- =========================================================

with country_category_summary as (
select
  trending_country,
  category,
  count(distinct video_id) as total_videos,
  sum(views) as total_views,
  round(avg(views),2) as avg_views
from `youtube_trending.raw_trending_videos`
group by trending_country, category)

select cs.trending_country, cs.category,
  cs.total_videos, cs.total_views, cs.avg_views,
  rank() over (partition by cs.trending_country order by cs.total_views desc) as category_rank
from country_category_summary cs
qualify category_rank <= 5
order by cs.trending_country, category_rank, cs.category asc;

/*
Result:
Pending query execution and result validation.

Note:
Categories are ranked independently within each
trending country based on total recorded views.

More than five categories may be returned for a
country if multiple categories share the fifth rank.

Recorded views are associated with trending countries
and do not represent country-specific audience views.
*/


-- =========================================================
-- Country Analysis 4
-- How has video performance changed year-over-year
-- within each trending country?
-- =========================================================

with yearly_country_summary as (
select
  trending_country,
  extract(year from trending_date) as trending_year,
  count(distinct video_id) as total_videos,
  sum(views) as total_views
from `youtube_trending.raw_trending_videos`
where trending_date < '2026-01-01'
group by trending_country, trending_year),

prev_year_summary as (
select ys.trending_country, ys.trending_year,
  ys.total_videos, ys.total_views,
  lag(ys.total_videos) over (partition by ys.trending_country order by ys.trending_year) as prev_year_videos,
  lag(ys.total_views) over (partition by ys.trending_country order by ys.trending_year) as prev_year_views
from yearly_country_summary ys)

select pv.trending_country, pv.trending_year,
  pv.total_videos, pv.prev_year_videos,
  pv.total_views, pv.prev_year_views,
  round(safe_divide(pv.total_videos - pv.prev_year_videos,pv.prev_year_videos)*100,2) as yoy_video_growth_pct,
  round(safe_divide(pv.total_views - pv.prev_year_views,pv.prev_year_views)*100,2) as yoy_view_growth_pct
from prev_year_summary pv
order by pv.trending_country, pv.trending_year asc;

/*
Result:
Pending query execution and result validation.

Note:
2026 is excluded because it contains partial-year data.

Year-over-year growth is calculated independently
within each trending country.

The calculation assumes consecutive yearly records
within each country.

Recorded views are associated with trending countries
rather than country-specific audience views.
*/


-- =========================================================
-- Country Analysis 5
-- Which trending countries generate the highest
-- engagement relative to their recorded views?
-- =========================================================

with country_summary as (
select
  trending_country,
  count(distinct video_id) as total_videos,
  sum(views) as total_views,
  sum(likes) as total_likes,
  sum(comments) as total_comments
from `youtube_trending.raw_trending_videos`
group by trending_country)

select cs.trending_country, cs.total_videos, cs.total_views,
  cs.total_likes, cs.total_comments,
  round(safe_divide(cs.total_likes,cs.total_views)*100,2) as like_rate_pct,
  round(safe_divide(cs.total_comments,cs.total_views)*100,2) as comment_rate_pct,
  round(safe_divide(cs.total_likes + cs.total_comments,cs.total_views)*100,2) as engagement_rate_pct
from country_summary cs
order by engagement_rate_pct desc;

/*
Result:
Pending query execution and result validation.

Note:
Engagement rate is calculated as total likes and
comments divided by total recorded views.

This represents a weighted engagement rate rather
than an average of individual video engagement rates.

Engagement metrics are associated with videos
trending in each country, not necessarily with
audiences located within that country.
*/
