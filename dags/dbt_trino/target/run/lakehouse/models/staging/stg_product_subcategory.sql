
  
    

    create table "iceberg"."staging"."stg_product_subcategory"
      
      
    as (
      SELECT
    CAST(subcategory_id AS INTEGER) AS subcategory_id,
    subcategory_name,
    CAST(category_id AS INTEGER)    AS category_id
FROM "iceberg"."landing"."product_subcategory"
    );

  