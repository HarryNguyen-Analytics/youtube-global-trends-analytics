# Data dictionary

One row represents one synthetic video record, identified by video_id. Date fields use ISO calendar dates. Flags are integer 0/1.

| Field | BigQuery type | Description |
|---|---|---|
| video_id | STRING | Synthetic unique video identifier |
| title | STRING | Video title |
| title_length | INTEGER | Source title length |
| has_caps_title | INTEGER | Capitalisation flag |
| has_emoji_title | INTEGER | Emoji flag |
| has_question_title | INTEGER | Question-title flag |
| channel_name | STRING | Channel name |
| subscriber_count | INTEGER | Subscriber count in source |
| channel_verified | INTEGER | Verification flag |
| category | STRING | Content category |
| publish_date | DATE | Video publication date |
| trending_date | DATE | Recorded trending date; main analysis date |
| days_to_trend | INTEGER | Days between publication and trending |
| year | INTEGER | Publication year |
| month | INTEGER | Publication month number |
| day_of_week | STRING | Source weekday label |
| trending_country | STRING | Two-letter trending market code, not viewer location |
| language | STRING | Source language code |
| duration_seconds | INTEGER | Video duration in seconds |
| views | INTEGER | Recorded video view count |
| likes | INTEGER | Recorded like count |
| dislikes | INTEGER | Simulated dislike count; excluded from core KPIs |
| comments | INTEGER | Recorded comment count |
| like_view_ratio_pct | FLOAT | Likes divided by views times 100 |
| comment_view_ratio_pct | FLOAT | Comments divided by views times 100 |
| engagement_score | FLOAT | Source-specific score; not a standard YouTube metric |
| tags | STRING | Pipe-delimited tags |
| tag_count | INTEGER | Source tag count |
| description_length | INTEGER | Source description length |
| has_links_description | INTEGER | Description link flag |
| clickbait_score | FLOAT | Source-specific clickbait score |
| comments_enabled | INTEGER | Comment-enabled flag |
| caption_available | INTEGER | Caption availability flag |
| made_for_kids | INTEGER | Made-for-kids flag |

Source labels and simulated metrics are not independently verified YouTube API observations. Views are video-level metrics, not country-specific audience counts. Date-based analyses describe records grouped by trending date rather than historical increments in view counts.
