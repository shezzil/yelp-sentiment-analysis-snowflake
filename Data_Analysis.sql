-- Find the number of business in each category

with cte as(
        select business_id, trim(A.value) as category
        from tbl_yelp_businesses
        , lateral split_to_table(categories, ',') A
        )
select category, count(1) as total_business
from cte
group by category
order by total_business desc

-- Find the top 10 users who have reviewed the most business in the "Restaurants" category.

select r.user_id, count(distinct r.business_id) no_of_business
from tbl_yelp_businesses b
inner join tbl_yelp_reviews r on b.business_id = r.BUSINESS_ID
where b.categories ilike '%restaurant%'
group by user_id
order by 2 desc
limit 10

-- Find the most popular categories of businesses (based on the number of reviews)
with cte as(
        select business_id, trim(A.value) as category
        from tbl_yelp_businesses
        , lateral split_to_table(categories, ',') A
        )
select category, count(1) as total_no_of_reviews
from cte 
inner join tbl_yelp_reviews r on cte.business_id = r.business_id
group by category
order by 2 desc
limit 10

-- Find the top 3 most recent reviews for each business

with cte as
        (select r.*, b.name
        , row_number() over(partition by r.business_id order by review_date desc) as rn
        from tbl_yelp_businesses b
        inner join tbl_yelp_reviews r on b.business_id = r.BUSINESS_ID
        )
select * from cte
where rn <=3

-- Find the month with highest number of reviews

select to_char(review_date,'MMMM') as review_month, count(*) as no_of_reviews 
from tbl_yelp_reviews
group by 1
order by 2 desc

-- Find the percentage of 5-star review for each business

select b.business_id, b.name, count(*) as total_review
, count(case when r.review_stars = 5 then 1 else null end) as five_star_review
, (five_star_review/total_review) * 100 as five_star_review_percentage
from tbl_yelp_businesses b
inner join tbl_yelp_reviews r on b.business_id = r.BUSINESS_ID
group by  1, 2
order by total_review desc


-- Find the top most reviewed business in each city 

with cte as(
    select b.city, b.business_id, b.name, count(*) as total_review
    from tbl_yelp_businesses b
    inner join tbl_yelp_reviews r on b.business_id = r.BUSINESS_ID
    group by  1, 2, 3
    )
select *
from cte
qualify row_number() over(partition by city order by total_review desc) <=5

-- Find the average rating of business that have atleast 100 reviews

select b.business_id, b.name, count(*) as total_review
, avg(review_stars) as  avg_rating
from tbl_yelp_businesses b
inner join tbl_yelp_reviews r on b.business_id = r.BUSINESS_ID
group by 1, 2
having count(*) >=100

-- List the top 10 users who have written the most reviews, along with the business they reviwed

with cte as( 
        select r.user_id, count(*) as total_review
        from tbl_yelp_businesses b
        inner join tbl_yelp_reviews r on b.business_id = r.BUSINESS_ID
        group by 1
        order by 2 desc
        limit 10
        )
select user_id, business_id 
from tbl_yelp_reviews where user_id in (select user_id from cte)
group by 1, 2
order by user_id

-- Find top 10 businesses with highest positive sedntiment reviews

select r.business_id, b.name, count(*) as total_reviews
from tbl_yelp_businesses b
inner join tbl_yelp_reviews r on b.business_id = r.BUSINESS_ID
where sentiments = 'Positive'
group by 1, 2
order by 3 desc
limit 10


select * from tbl_yelp_reviews limit 10

select * from tbl_yelp_businesses limit 10












