SELECT
    territory_id,
    territory_name,
    country_code,
    region
FROM {{ ref('stg_territories') }}
