SELECT
    p.product_id,
    p.product_name,
    p.list_price,
    sub.subcategory_name,
    cat.category_name
FROM {{ ref('stg_product') }} p
LEFT JOIN {{ ref('stg_product_subcategory') }} sub
    ON p.subcategory_id = sub.subcategory_id
LEFT JOIN {{ ref('stg_product_category') }} cat
    ON sub.category_id = cat.category_id
