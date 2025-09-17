with union_data as (
select t1.ad_date,
	   t3.campaign_name,
	   t2.adset_name,
	   'Facebook' as ad_source,
	   t1.spend,
	   t1.impressions,
	   t1.reach,
	   t1.clicks,
	   t1.leads,
	   t1.value
from facebook_ads_basic_daily as t1
left join facebook_adset as t2
	on t1.adset_id = t2.adset_id
left join facebook_campaign as t3
	on t1.campaign_id = t3.campaign_id
	
union all

select ad_date,
	   campaign_name,
	   adset_name,
	   'Google' as ad_source,
	   spend,
	   impressions,
	   reach,
	   clicks,
	   leads,
	   value
from google_ads_basic_daily
),

active_adset_dates as (
select distinct ad_date, adset_name
from union_data
where adset_name is not null
),

numbered_dates as (
select adset_name,
	   ad_date,
	   row_number () over (partition by adset_name order by ad_date) as rn
from active_adset_dates
),

streak_groups as (
select adset_name,
	   ad_date,
	   ad_date - (rn || 'days')::interval as grp
from numbered_dates
),

adset_streaks as (
select adset_name,
	   min (ad_date) as start_date,
	   max (ad_date) as end_date,
	   count (*) as duration_days
from streak_groups
group by adset_name, grp
)

select adset_name,
	   start_date,
	   end_date,
	   duration_days
from adset_streaks
order by duration_days desc
limit 1;