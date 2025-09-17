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

romi_per_day as (
select ad_date,
	   round (sum (spend), 2) as total_spend,
	   round (sum (value), 2) as total_value,
	   round (sum (value)::numeric / sum (spend), 4) as romi
from union_data
where spend > 0
group by ad_date
)

select ad_date,
	   romi
from romi_per_day
order by romi desc
limit 5;
