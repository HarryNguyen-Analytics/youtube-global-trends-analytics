/*
============================================================
Project: YouTube Global Trends Analytics
File: 03_category_analysis.sql
Purpose:
Analyse category performance, contribution, yearly ranking,
engagement and top performing videos.

SQL dialect: GoogleSQL
Platform: Google BigQuery

The dataset is synthetic. Result notes in Analyses 1 and 2
are based on previously reported CSV aggregates and remain
subject to revalidation. These queries have not been executed
in BigQuery.
============================================================
*/


-- =========================================================
-- 03. CATEGORY ANALYSIS
-- =========================================================

-- =========================================================
-- Category Analysis 1
-- Which content categories generate the highest
-- recorded views and average video performance?
-- =========================================================

select category,
  count(distinct video_id) as total_videos,
  count(distinct channel_name) as total_channels,
  sum(views) as total_views,
  round(avg(views),2) as avg_views,
  round(avg(days_to_trend),2) as avg_days_to_trend
from `youtube_trending.raw_trending_videos`
group by category
order by total_views desc;

/*
Result:
Entertainment generated the highest total recorded views
at approximately 4.60B across 1,218 videos.

Music recorded the highest video volume with 1,413 videos,
but ranked fourth in total views.

Sports recorded the highest average views per video
at approximately 4.65M, followed by Shows at 4.63M
and Gaming at 4.28M.
*/


-- =========================================================
-- Category Analysis 2
-- How much does each category contribute to overall
-- video volume and recorded views?
-- =========================================================

with category_summary as (
select
  category,
  count(distinct video_id) as total_videos,
  sum(views) as total_views
from `youtube_trending.raw_trending_videos`
group by category),

grand_total_summary as (
select cs.category, cs.total_videos, cs.total_views,
  sum(cs.total_videos) over () as grand_total_videos,
  sum(cs.total_views) over () as grand_total_views
from category_summary cs)

select gs.category, gs.total_videos, gs.total_views,
  gs.grand_total_videos, gs.grand_total_views,
  round(safe_divide(gs.total_videos,gs.grand_total_videos)*100,2) as video_contribution_pct,
  round(safe_divide(gs.total_views,gs.grand_total_views)*100,2) as view_contribution_pct
from grand_total_summary gs
order by view_contribution_pct desc;

/*
Result:
Entertainment contributed approximately 14.76%
of total recorded views, followed by Gaming at 13.72%
and Sports at 11.90%.

Music accounted for 14.13% of total video volume
but contributed only approximately 11.46% of total views.

The top four categories collectively contributed
approximately 51.85% of total recorded views.

Note:
The video contribution denominator assumes each unique
video belongs to a single category, consistent with the
previously reviewed dataset grain.
*/


-- =========================================================
-- Category Analysis 3
-- Which content categories generated the highest
-- recorded views in each year?
-- =========================================================

with yearly_category_summary as (
select
  extract(year from trending_date) as trending_year,
  category,
  count(distinct video_id) as total_videos,
  sum(views) as total_views,
  round(avg(views),2) as avg_views
from `youtube_trending.raw_trending_videos`
group by trending_year, category)

select ys.trending_year, ys.category, ys.total_videos,
  ys.total_views, ys.avg_views,
  rank() over (partition by ys.trending_year order by ys.total_views desc) as category_rank
from yearly_category_summary ys
order by ys.trending_year, category_rank, ys.category asc;

/*
Result:
Pending query execution and result validation.

Note:
2026 contains data up to 9 April only.
Category rankings for 2026 represent partial-year performance.
*/


-- =========================================================
-- Category Analysis 4
-- Which content categories generate the highest
-- audience engagement relative to their recorded views?
-- =========================================================

with category_summary as (
select
  category,
  count(distinct video_id) as total_videos,
  sum(views) as total_views,
  sum(likes) as total_likes,
  sum(comments) as total_comments
from `youtube_trending.raw_trending_videos`
group by category)

select cs.category, cs.total_videos, cs.total_views,
  cs.total_likes, cs.total_comments,
  round(safe_divide(cs.total_likes,cs.total_views)*100,2) as like_rate_pct,
  round(safe_divide(cs.total_comments,cs.total_views)*100,2) as comment_rate_pct,
  round(safe_divide(cs.total_likes + cs.total_comments,cs.total_views)*100,2) as engagement_rate_pct
from category_summary cs
order by engagement_rate_pct desc;

/*
Result:
Pending query execution and result validation.

Note:
Engagement rate is calculated as total likes and
comments divided by total recorded views.

This represents a weighted engagement rate
rather than an average of individual video
engagement rates.
*/


-- =========================================================
-- Category Analysis 5
-- Which are the top 5 performing videos by recorded
-- views within each content category?
-- =========================================================

select category, video_id, title, channel_name,
  trending_country, trending_date,
  views, likes, comments,
  dense_rank() over (partition by category order by views desc) as video_rank
from `youtube_trending.raw_trending_videos`
qualify video_rank <= 5
order by category, video_rank, video_id asc;

/*
Result:
Pending query execution and result validation.

Note:
Videos are ranked independently within each category
based on recorded views.

Dense rank allows videos with identical view counts
to share the same ranking. Therefore, more than five
videos may be returned for a category.
*/
