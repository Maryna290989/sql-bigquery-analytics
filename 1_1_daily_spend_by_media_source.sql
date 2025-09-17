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
)

select ad_date,
	   ad_source,
	   round (avg (spend), 2) as avg_spend,
	   round (max (spend), 2) as max_spend,
	   round (min (spend), 2) as min_spend
from union_data
group by ad_date, ad_source
order by ad_date, ad_source;