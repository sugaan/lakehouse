
  
    

    create table "iceberg"."staging"."stg_product_category"
      
      
    as (
      SELECT
    CAST(category_id AS INTEGER) AS category_id,
    category_name
FROM "iceberg"."landing"."product_category"
    );

  