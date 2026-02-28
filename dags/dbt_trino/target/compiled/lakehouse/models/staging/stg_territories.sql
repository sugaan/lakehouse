SELECT
    CAST(territory_id AS INTEGER) AS territory_id,
    territory_name,
    country_code,
    region
FROM "iceberg"."landing"."territories"