SELECT
    CAST(category_id AS INTEGER) AS category_id,
    category_name
FROM {{ ref('product_category') }}
