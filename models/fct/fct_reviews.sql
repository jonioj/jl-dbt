{{
    config(
        materialized='incremental',
        unique_key='review_key',
        on_schema_change='fail'
    )
}}

with src_reviews as(
    select * from {{ ref('src_reviews') }}
)

select
    concat(listing_id, '|', review_date, '|', reviewer_name) as review_key,
    listing_id,
    review_date,
    review_text,
    review_sentiment,
    reviewer_name
from src_reviews
where review_text is not null
{% if is_incremental() %}
    and review_date > (select max(review_date) from {{ this }})
{% endif %}