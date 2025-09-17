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

monthly_reach as (
select campaign_name,
	   date_trunc ('month', ad_date)::date as ad_month,
	   sum (reach) as total_monthly_reach
from union_data
group by campaign_name, ad_month
),

monthly_growth as (
select campaign_name,
	   ad_month,
	   total_monthly_reach,
	   total_monthly_reach - lag (total_monthly_reach) over (partition by campaign_name order by ad_month) as reach_growth
from monthly_reach
)

select campaign_name,
	   to_char (ad_month, 'YYYY-MM') as month,
	   reach_growth
from monthly_growth
where reach_growth is not null
order by reach_growth desc
limit 1;
