-- Squelette : le modèle est écrit après les tests unitaires (#11).
select
    cast(null as varchar) as sku,
    cast(null as varchar) as brand,
    cast(null as varchar) as category,
    cast(null as number(18, 0)) as bottle_ml,
    cast(null as number(5, 2)) as abv,
    cast(null as date) as launch_date,
    cast(null as date) as valid_from,
    cast(null as date) as valid_to,
    cast(null as boolean) as is_current
where false
