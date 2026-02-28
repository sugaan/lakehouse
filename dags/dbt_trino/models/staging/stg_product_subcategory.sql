SELECT
    CAST(subcategory_id AS INTEGER) AS subcategory_id,
    subcategory_name,
    CAST(category_id AS INTEGER)    AS category_id
FROM {{ ref('product_subcategory') }}
