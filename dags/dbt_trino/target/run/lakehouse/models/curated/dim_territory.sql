
  
    

    create table "iceberg"."curated"."dim_territory"
      
      
    as (
      SELECT
    territory_id,
    territory_name,
    country_code,
    region
FROM "iceberg"."staging"."stg_territories"
    );

  