01_create_tables.sql
--------------------

create or replace table yelp_reviews (veview_text variant);
create or replace table yelp_businesses (business_text variant);


02_create_sentiment_udf.sql
---------------------------

CREATE OR REPLACE FUNCTION analyze_sentiment(text STRING)
RETURNS STRING
LANGUAGE PYTHON
RUNTIME_VERSION = '3.9'
PACKAGES = ('textblob') 
HANDLER = 'sentiment_analyzer'
AS $$
from textblob import TextBlob
def sentiment_analyzer(text):
    analysis = TextBlob(text)
    if analysis.sentiment.polarity > 0:
        return 'Positive'
    elif analysis.sentiment.polarity == 0:
        return 'Neutral'
    else:
        return 'Negative'
$$;


03_copy_s3_data.sql
-------------------

-- Reviews
copy into yelp_reviews
from 's3://yelpsentimentanalysis/yelp/'
credentials = (
    AWS_KEY_ID = '***'
    AWS_SECRET_KEY = '***'
)
file_format = (type = JSON);

-- Businesses
copy into yelp_businesses
from 's3://yelpsentimentanalysis/yelp/yelp_academic_dataset_business.json'
credentials = (
    AWS_KEY_ID = '***'
    AWS_SECRET_KEY = '***'
)
file_format = (type = JSON);


04_transform_reviews.sql
------------------------

create or replace table tbl_yelp_reviews as
select veview_text:business_id::string as business_id,
       veview_text:date::date as review_date,
       veview_text:user_id::string as user_id,
       veview_text:stars::number as review_stars,
       veview_text:text::string as review_text,
       analyze_sentiment(review_text) as sentiments
from yelp_reviews;


05_transform_businesses.sql
---------------------------

create or replace table tbl_yelp_businesses as
select business_text:business_id::string as business_id,
       business_text:name::string as name,
       business_text:city::string as city,
       business_text:state::string as state,
       business_text:review_count::string as review_count,
       business_text:stars::number as stars,
       business_text:categories::string as categories
from yelp_businesses;













































