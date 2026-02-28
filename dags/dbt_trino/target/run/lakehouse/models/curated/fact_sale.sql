
  
    

    create table "iceberg"."curated"."fact_sale"
      
      
    as (
      SELECT
    s.sale_id,
    s.order_date,
    s.quantity,
    s.unit_price,
    ROUND(s.quantity * s.unit_price, 2) AS total_revenue,
    p.product_name,
    p.subcategory_name,
    p.category_name,
    t.territory_name,
    t.country_code,
    t.region
FROM "iceberg"."staging"."stg_sale" s
LEFT JOIN "iceberg"."curated"."dim_product" p
    ON s.product_id = p.product_id
LEFT JOIN "iceberg"."curated"."dim_territory" t
    ON s.territory_id = t.territory_id
    );

  