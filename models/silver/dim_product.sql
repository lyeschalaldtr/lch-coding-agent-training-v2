-- Dimension produit historisée (SCD de type 2), recalculée à partir de tous les instantanés mensuels (ADR 0009).
-- Une version = une suite d'instantanés consécutifs aux attributs identiques ; une vente prend la version
-- valide à sa date de vente (ADR 0008).
with instantanes as (
    select
        sku,
        brand,
        category,
        bottle_ml,
        abv,
        launch_date,
        snapshot_month
    from {{ ref('brz_reference__sku_master') }}
),

-- règle : un instantané rechargé ne crée pas de version (une ligne par SKU et par mois)
instantanes_types as (
    select distinct
        sku,
        brand,
        category,
        to_number(bottle_ml) as bottle_ml,
        to_number(abv, 5, 2) as abv,
        to_date(launch_date, 'YYYY-MM-DD') as launch_date,
        to_date(snapshot_month || '-01', 'YYYY-MM-DD') as snapshot_date
    from instantanes
),

instantanes_precedents as (
    select
        sku,
        brand,
        category,
        bottle_ml,
        abv,
        launch_date,
        snapshot_date,
        lag(snapshot_date) over (partition by sku order by snapshot_date) as snapshot_date_prec,
        lag(brand) over (partition by sku order by snapshot_date) as brand_prec,
        lag(category) over (partition by sku order by snapshot_date) as category_prec,
        lag(bottle_ml) over (partition by sku order by snapshot_date) as bottle_ml_prec,
        lag(abv) over (partition by sku order by snapshot_date) as abv_prec,
        lag(launch_date) over (partition by sku order by snapshot_date) as launch_date_prec
    from instantanes_types
),

-- règle : une nouvelle version commence quand un attribut change par rapport à l'instantané précédent du SKU
changements as (
    select
        sku,
        brand,
        category,
        bottle_ml,
        abv,
        launch_date,
        snapshot_date,
        case
            when snapshot_date_prec is null then 1
            when not equal_null(brand, brand_prec) then 1
            when not equal_null(category, category_prec) then 1
            when not equal_null(bottle_ml, bottle_ml_prec) then 1
            when not equal_null(abv, abv_prec) then 1
            when not equal_null(launch_date, launch_date_prec) then 1
            else 0
        end as debut_version
    from instantanes_precedents
),

numeros_versions as (
    select
        sku,
        brand,
        category,
        bottle_ml,
        abv,
        launch_date,
        snapshot_date,
        sum(debut_version) over (
            partition by sku order by snapshot_date rows between unbounded preceding and current row
        ) as numero_version
    from changements
),

versions as (
    select
        sku,
        numero_version,
        any_value(brand) as brand,
        any_value(category) as category,
        any_value(bottle_ml) as bottle_ml,
        any_value(abv) as abv,
        any_value(launch_date) as launch_date,
        min(snapshot_date) as valid_from
    from numeros_versions
    group by sku, numero_version
),

-- règle : une version court jusqu'à la veille de la suivante ; la dernière reste ouverte (valid_to vide)
periodes as (
    select
        sku,
        brand,
        category,
        bottle_ml,
        abv,
        launch_date,
        valid_from,
        dateadd(day, -1, lead(valid_from) over (partition by sku order by valid_from)) as valid_to
    from versions
),

final as (
    select
        sku,
        brand,
        category,
        bottle_ml,
        abv,
        launch_date,
        valid_from,
        valid_to,
        valid_to is null as is_current
    from periodes
)

select
    sku,
    brand,
    category,
    bottle_ml,
    abv,
    launch_date,
    valid_from,
    valid_to,
    is_current
from final
