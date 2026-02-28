
  
    

    create table "iceberg"."curated"."dim_product"
      
      
    as (
      SELECT
    p.product_id,
    p.product_name,
    p.list_price,
    sub.subcategory_name,
    cat.category_name
FROM "iceberg"."staging"."stg_product" p
LEFT JOIN "iceberg"."staging"."stg_product_subcategory" sub
    ON p.subcategory_id = sub.subcategory_id
LEFT JOIN "iceberg"."staging"."stg_product_category" cat
    ON sub.category_id = cat.category_id
    );

  