-- EDA

-- Games dataset
-- What are the top-rated games by user reviews?
select*from games;
select "Title","Rating","Number of reviews_new"
from games
where "Rating"> 4.5
order by 3 desc;
-- 25 games have rating >4.5 with positive user reviews

--top rated games
select "Title" as games,"Rating"
from games
order by 2 desc
limit 10;
--top 10 games with high rating

-- top games by user reviews
select "Title" as games, "Number of reviews_new"
from games
order by 2 desc
limit 10;
-- top 10 games with highest reviews

--2. Which developers (Teams) have the highest average ratings?
select "Team",round(avg("Rating"),2) as average_rating
from games
group by 1
order by 2 desc
limit 1;
-- the team Konami digital entertainment got the highest average rating of 4.6

--3. What are the most common genres in the dataset?
SELECT
    unnested_genre,COUNT (unnested_genre)  
FROM
    games,
    UNNEST(STRING_TO_ARRAY(TRIM(REPLACE(REPLACE("Genres", '[', ''), ']', '')), ', ')) AS unnested_genre
-- as genre column is in string format with collection of genre, initially splitted it into seperate rows and then counted
GROUP BY 1
ORDER BY 2 DESC;
-- there are 23 genre in dataset, most common genre is "adventure" and least common genre is "Pinball"

--4. Which games have the highest backlog compared to wishlist?
select distinct "Title" as games, "Backlogs_new","Wishlist_new"
from games
where "Backlogs_new">"Wishlist_new"
order by "Backlogs_new" desc;
-- 933 games have highest backlog compared to wishlist, the game "hollow knight" has the highest backlog

--7. What are the top 10 most wishlisted games?
select distinct "Title" as games,"Wishlist_new"
from games
order by "Wishlist_new" desc
limit 10;
-- the game" the legend of zelda: tears of the kingdom" has the highly wishlisted

--8.What’s the average number of plays per genre?
select unnested_genre, round(avg("Plays_new"),2) as average_number_of_plays
from games,
     unnest(string_to_array(trim(replace(replace("Genres",'[',''),']','')),', ')) as unnested_genre
group by 1
order by 2 desc;
-- the genre MOBA got highest plays and least plays by genre pinball

--9.Which developer studios are the most productive and impactful?
select unnested_team,count(unnested_team) as productve
from games,
     unnest(string_to_array(trim(replace(replace("Team",'[',''),']','')),', ')) as unnested_team
group by 1
order by 2 desc;
-- developer 'Nintedo' is most productive


--Sales dataset
--10.Which region generates the most game sales?
select sum("NA_Sales") as north_americian_sales, sum("EU_Sales") as European_sales,
       sum("JP_Sales") as japan_sales from sales;
-- North America got the highest sales and japan got the least sales

--11.What are the best-selling platforms?
select "Platform", sum("Global_Sales") as selling 
from sales
group by 1
order by 2 desc;
-- the platform PS2 is the best selling, there are 31 platforms, least selling is PCFX

--13.Who are the top publishers by sales?
select "Publisher", sum("Global_Sales") as sales
from sales
group by 1
order by 2 desc;
--the publisher Nintedo is the top publisher, there are 578 publishers, least published by takuyo

--14.Which games are the top 10 best-sellers globally?
select "Name" as games, sum("Global_Sales") as global_sales
from sales
group by 1
order by 2 desc
limit 10;
-- wii sports is the best selling game

-- 17.What are the regional genre preferences?
select "Genre",sum("NA_Sales") as america,sum("EU_Sales") as europe,sum("JP_Sales") as japan
from sales
group by 1;
--america
select "Genre",sum("NA_Sales") as america from sales
group by 1
order by 2 desc;
--america prefer action
--europe
select "Genre",sum("EU_Sales") as europe from sales
group by 1
order by 2 desc;
--europe also prefer action
-- japan
select "Genre",sum("JP_Sales") as japan
from sales
group by 1
order by 2 desc;
--japan prefer role playing

--19.What is the average sales per publisher?
select "Publisher", round(avg("Global_Sales"),2) as average_sales
from sales
group by 1
order by 2 desc;

--20. What are the top 5 best-selling games per platform?
select "Platform",games from
(select "Platform","Name" as games,"Global_Sales",
       dense_rank() over(partition by "Platform" order by "Global_Sales" desc) as rn
from sales
group by 1,2,3)
where rn<6;

--merged
--21.Which game genres generate the most global sales?
select "Genre",sum("Global_Sales") as global_sales
from sales
group by 1
order by 2 desc;
-- action genre generate most global sales

--23. Which platforms have the most games with high ratings (e.g., above 4)?
select platform,count(platform) as number_games from
(select s."Platform" as platform,s."Name" as games,g."Rating" as rating
from sales as s
full join games as g
on s."Name"=g."Title"
where g."Rating">4)
group by 1
order by 2 desc;
-- platform PS3 got most highest rating games, SAT got least

--25. Do highly wishlisted games lead to more sales?
select games,wishlist,sales from
(select distinct g."Title" as games,g."Wishlist_new" as wishlist,s."Global_Sales" as sales
from games as g
full join sales as s
on g."Title"=s."Name"
order by 2 desc)
where games is not null and sales is not null;
-- sales does not depend on wishlist

--26. Which genres have the highest engagement but lowest sales?
with engagement as 
(select unnested_genre as genre,sum("Plays_new") as plays,sum("Backlogs_new") as backlog,
       sum("Wishlist_new") as wishlist
from games,
     unnest(string_to_array(trim(replace(replace("Genres",'[',''),']','')),', ')) as unnested_genre
group by 1
order by 2 desc),
sales as 
(select "Genre" as genre,sum("Global_Sales") as sales
from sales
group by 1
order by 2 desc)
select replace(e.genre,'''',''),e.plays,e.backlog,e.wishlist,s.sales,s.genre
from engagement as e
full join sales as s
on replace(e.genre,'''','')=s.genre;
-- strategy, adventure, puzzle all these genres comes under this category.

--29. What are the top-performing combinations of Genre + Platform?
select "Platform","Genre" from
(select "Platform","Genre",dense_rank() over (partition by "Platform" order by sales) as rn from
(select "Platform","Genre",sum("Global_Sales") as sales from sales
group by 1,2))
where rn=1;
-- 32 such combinations
