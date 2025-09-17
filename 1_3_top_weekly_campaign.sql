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

select date_trunc ('week', ad_date)::date as week_start,
	   campaign_name,
	   round (sum (value), 2) as total_weekly_value
from union_data
where campaign_name is not null
group by week_start, campaign_name
order by total_weekly_value desc
limit 1;