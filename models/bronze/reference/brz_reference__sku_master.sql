-- Instantanés mensuels du référentiel produits, en texte, avec le mois de l'instantané tiré du nom de fichier.
-- Toutes les versions d'un produit restent ici : l'historisation (SCD2) se fait en silver.
with lignes as (
    select
        sku,
        brand,
        category,
        bottle_ml,
        abv,
        launch_date,
        file_path,
        file_row_number,
        file_last_modified,
        loaded_at
    from {{ ref('brz_reference__sku_master_stage') }}
),

noms_fichiers as (
    select
        sku,
        brand,
        category,
        bottle_ml,
        abv,
        launch_date,
        file_path,
        file_row_number,
        file_last_modified,
        loaded_at,
        split_part(file_path, '/', -1) as file_name
    from lignes
),

metadonnees as (
    select
        sku,
        brand,
        category,
        bottle_ml,
        abv,
        launch_date,
        file_name,
        file_row_number,
        file_last_modified,
        loaded_at,
        -- sku_master_AAAA-MM.csv : mois de l'instantané
        regexp_substr(file_name, 'sku_master_([0-9]{4}-[0-9]{2})[.]csv$', 1, 1, 'e', 1) as snapshot_month
    from noms_fichiers
),

final as (
    select
        sku,
        brand,
        category,
        bottle_ml,
        abv,
        launch_date,
        file_name,
        snapshot_month,
        file_row_number,
        file_last_modified,
        loaded_at
    from metadonnees
)

select
    sku,
    brand,
    category,
    bottle_ml,
    abv,
    launch_date,
    file_name,
    snapshot_month,
    file_row_number,
    file_last_modified,
    loaded_at
from final
