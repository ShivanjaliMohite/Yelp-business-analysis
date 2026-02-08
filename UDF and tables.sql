--- create raw review table  
create or replace table yelp_reviews(review_text variant)

-- copy data into review table from s3 bucket
copy into  yelp_reviews
from 's3://awsprojectbucket26/yelp/'
credentials=(
   aws_key_id='********'
   aws_secret_key='******'
)
file_format=(type=JSON);

-- create raw business table  
create or replace table yelp_business(business_text variant)

-- copy data into business table from s3 bucket
copy into  yelp_business
from 's3://awsprojectbucket26/yelp/yelp_academic_dataset_business.json'
credentials=(
   aws_key_id='******'
   aws_secret_key='*****'
)
file_format=(type=JSON);

-- analyze sentiment user defined function 
create or replace function analyze_sentiment(text string)
returns string 
language python
runtime_version='3.9'
packages=('textblob')
handler='sentiment_analyzer'
as $$
from textblob import TextBlob
def sentiment_analyzer(text):
     analysis=TextBlob(text)
     if analysis.sentiment.polarity >0:
        return 'Positive'
     elif analysis.sentiment.polarity ==0:
        return 'Neutral'
     else:
        return 'Negative'
$$;

-- create clean review table with selected columns and appropriate data types and also perform sentiment analysis on the review text using the analyze_sentiment function  
create or replace table tbl_yelp_reviews as
select review_text:business_id::string as business_id,
review_text:date::date as review_date,
review_text:user_id::string as user_id,
review_text:stars::number as review_stars,
review_text:text::string as review_text,
analyze_sentiment(review_text) as sentiments
from yelp_reviews;


-- create clean business table with selected columns and appropriate data types
create or replace table tbl_yelp_businesses as
select 
business_text:business_id::string as business_id,
business_text:city::string as city,
business_text:state::string as state,
business_text:review_count::number as review_count,
business_text:stars::number as stars,
business_text:categories::string as categories
from yelp_business ;

