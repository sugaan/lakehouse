
  
    

    create table "iceberg"."staging"."stg_sale"
      
      
    as (
      SELECT
    CAST(sale_id AS INTEGER)      AS sale_id,
    CAST(order_date AS DATE)      AS order_date,
    CAST(product_id AS INTEGER)   AS product_id,
    CAST(territory_id AS INTEGER) AS territory_id,
    CAST(quantity AS INTEGER)     AS quantity,
    CAST(unit_price AS DOUBLE)    AS unit_price
FROM "iceberg"."landing"."sale"
    );

  