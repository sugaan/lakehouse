
  
    

    create table "iceberg"."staging"."stg_product"
      
      
    as (
      SELECT
    CAST(product_id AS INTEGER)     AS product_id,
    product_name,
    CAST(subcategory_id AS INTEGER) AS subcategory_id,
    CAST(list_price AS DOUBLE)      AS list_price
FROM "iceberg"."landing"."product"
    );

  