--Q1. find number of businesses in each category.
with cte_business_category as (
select business_id, trim(value) as category
from tbl_yelp_businesses
cross apply string_split(categories, ', ')
)
select category, count(distinct business_id) as business_cnt
from cte_business_category
group by category
order by business_cnt desc;

--Q2. find the top 10 users who have reviewed the most businesses in the 'Restaurants' category.

select r.user_id, count(distinct b.business_id) as review_cnt
from tbl_yelp_reviews as r
inner join tbl_yelp_businesses as b on r.business_id = b.business_id
where lower(b.categories) like '%restaurant%'
group by r.user_id
order by review_cnt desc;

--Q3. find the most popular categories of businesses (based on the number of reviews).
with cte_business_category as (
select business_id, trim(value) as category
from tbl_yelp_businesses
cross apply string_split(categories, ', ')
), cte_category_rank as (
select c.category, rank() over(order by count(*) desc) as review_cnt_rnk
from cte_business_category as c
inner join tbl_yelp_reviews as r on c.business_id = r.business_id
group by c.category
)
select category
from cte_category_rank
where review_cnt_rnk = 1

--Q4. find the top 3 most recent reviews for each business.
with cte_review_date as (
select r.*, b.name as business_name, row_number() over(partition by r.business_id order by review_date desc) as review_num
from tbl_yelp_reviews as r
inner join tbl_yelp_businesses as b on r.business_id = b.business_id
)
select *
from cte_review_date
where review_num <= 3

--Q5. find the month with the highest number of reviews
with cte_review_cnt as (
select month(review_date) as review_month, rank() over(order by count(*) desc) as review_cnt_rnk
from tbl_yelp_reviews
group by month(review_date)
)
select review_month
from cte_review_cnt
where review_cnt_rnk = 1;

--Q6. find the percentage of 5 star reviews for each business
select b.business_id, b.name as business_name, count(*) as total_reviews, 
sum(case when r.review_stars = 5 then 1 else 0 end) as five_star_reviews_cnt,
round(sum(case when r.review_stars = 5 then 1 else 0 end) * 100.0/count(*), 2) as five_star_reviews_percentage
from tbl_yelp_reviews as r
inner join tbl_yelp_businesses as b on r.business_id = b.business_id
group by b.business_id, b.name

--Q7. find the top 5 most reviewed businesses in each city
with cte_city_business_reviews as (
select b.city, b.business_id, b.name as business_name, count(*) as total_reviews
from tbl_yelp_reviews as r
inner join tbl_yelp_businesses as b on r.business_id = b.business_id
group by b.city, b.business_id, b.name
), cte_review_rank as (
select city, business_id, business_name, total_reviews, dense_rank() over(partition by city order by total_reviews desc) as reviews_rnk
from cte_business_reviews
)
select city, business_id, business_name, total_reviews
from cte_review_rank
where reviews_rnk <= 5

--Q8. find the average rating of businesses that have atleast 100 reviews
select b.business_id, b.name as business_name, avg(rating_stars) as avg_rating
from tbl_yelp_reviews as r
inner join tbl_yelp_businesses as b on r.business_id = b.business_id
group by b.business_id, b.name
having count(*) >= 100

--Q9. list the top 10 users who have written the most reviews, along with the businesses they reviewed 
with cte_user_review_rank as (
select r.user_id, count(*) as total_reviews, dense_rank() over(order by count(*) desc) as user_review_rnk
from tbl_yelp_reviews as r
inner join tbl_yelp_businesses as b on r.business_id = b.business_id
group by b.user_id
)
select distinct user_id, business_id
from tbl_yelp_reviews
where user_id in (
select user_id
from cte_user_review_rank
where user_review_rnk <= 10
)

--Q10. find top 10 businesses with highest positive sentiment reviews
select top 10 b.business_id, b.name as business_name, count(*) as total_reviews
from tbl_yelp_reviews as r
inner join tbl_yelp_businesses as b on r.business_id = b.business_id
where sentiments = 'Positive'
group by b.business_id, b.name
order by total_reviews desc