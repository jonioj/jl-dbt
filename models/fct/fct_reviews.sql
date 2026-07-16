{{
    config(
        materialized='incremental',
        incremental_strategy='merge',
        unique_key='review_key',
        on_schema_change='fail'
    )
}}

with src_reviews as(
    select
        listing_id,
        date as review_date,
        comments as review_text,
        sentiment as review_sentiment,
        reviewer_name
    from {{source('airbnb', 'reviews') }}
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