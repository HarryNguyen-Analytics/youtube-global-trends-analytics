-- YouTube Global Trends Analytics | Day 1
-- GoogleSQL. Run after loading the original CSV using data/schema.json.

-- 1. Dataset overview and grain
select
    count(*) as total_rows,
    count(distinct video_id) as unique_videos,
    count(*) - count(distinct video_id) as duplicate_or_missing_video_ids,
    count(distinct trending_country) as total_countries,
    count(distinct category) as total_categories,
    min(publish_date) as first_publish_date,
    max(publish_date) as last_publish_date,
    min(trending_date) as first_trending_date,
    max(trending_date) as last_trending_date
from `my-sql-learning-421510.youtube_trending.raw_trending_videos`;

-- 2. Missing and blank values across every field
select
    countif(video_id is null
        or title is null
        or title_length is null
        or has_caps_title is null
        or has_emoji_title is null
        or has_question_title is null
        or channel_name is null
        or subscriber_count is null
        or channel_verified is null
        or category is null
        or publish_date is null
        or trending_date is null
        or days_to_trend is null
        or year is null
        or month is null
        or day_of_week is null
        or trending_country is null
        or language is null
        or duration_seconds is null
        or views is null
        or likes is null
        or dislikes is null
        or comments is null
        or like_view_ratio_pct is null
        or comment_view_ratio_pct is null
        or engagement_score is null
        or tags is null
        or tag_count is null
        or description_length is null
        or has_links_description is null
        or clickbait_score is null
        or comments_enabled is null
        or caption_available is null
        or made_for_kids is null) as rows_with_nulls,
    countif(trim(video_id) = ''
        or trim(title) = ''
        or trim(channel_name) = ''
        or trim(category) = ''
        or trim(day_of_week) = ''
        or trim(trending_country) = ''
        or trim(language) = ''
        or trim(tags) = '') as rows_with_blank_text
from `my-sql-learning-421510.youtube_trending.raw_trending_videos`;

-- 3. Duplicate video IDs; expected: no rows
select
    video_id,
    count(*) as total_rows
from `my-sql-learning-421510.youtube_trending.raw_trending_videos`
group by video_id
having count(*) > 1
order by total_rows desc;

-- 4. Metric and date integrity
select
    countif(views < 0 or likes < 0 or comments < 0 or dislikes < 0
        or subscriber_count < 0 or duration_seconds < 0) as negative_metric_rows,
    countif(views = 0) as zero_view_rows,
    countif(likes > views or comments > views) as engagement_exceeds_views_rows,
    countif(trending_date < publish_date) as invalid_date_order_rows,
    countif(date_diff(trending_date, publish_date, day) != days_to_trend) as invalid_days_to_trend_rows,
    countif(year != extract(year from publish_date)) as publish_year_mismatch_rows,
    countif(month != extract(month from publish_date)) as publish_month_mismatch_rows,
    countif(year != extract(year from trending_date)) as trending_year_mismatch_rows,
    countif(month != extract(month from trending_date)) as trending_month_mismatch_rows,
    countif(abs(safe_divide(likes, views) * 100 - like_view_ratio_pct) > 0.001) as like_ratio_mismatch_rows,
    countif(abs(safe_divide(comments, views) * 100 - comment_view_ratio_pct) > 0.001) as comment_ratio_mismatch_rows
from `my-sql-learning-421510.youtube_trending.raw_trending_videos`;

-- 5. Yearly coverage; use trending_date, not the source year field
select
    extract(year from trending_date) as trending_year,
    count(distinct video_id) as total_videos,
    count(distinct date_trunc(trending_date, month)) as covered_months,
    count(distinct trending_country) as total_countries,
    count(distinct category) as total_categories,
    min(trending_date) as first_trending_date,
    max(trending_date) as last_trending_date
from `my-sql-learning-421510.youtube_trending.raw_trending_videos`
group by trending_year
order by trending_year;

-- 6. Regional coverage
select
    trending_country,
    count(distinct video_id) as total_videos
from `my-sql-learning-421510.youtube_trending.raw_trending_videos`
group by trending_country
order by total_videos desc, trending_country;

-- Result: compare BigQuery output with results/day1_validation.md.
-- Source year/month refer to publication, not trending.
-- The 2026 period ends on 2026-04-09; compare like-for-like YTD periods only.
