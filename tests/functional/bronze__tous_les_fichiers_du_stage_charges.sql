-- #7 : chaque fichier envoyé sur le stage est lu par un modèle bronze.
-- Un motif de lecture qui ne correspond à aucun fichier donne une table vide sans erreur :
-- ce test le détecte (fichier présent sur le stage, absent du bronze).
with fichiers_stage as (
    select distinct metadata$filename as file_path
    from @{{ landing_stage() }} (file_format => '{{ landing_file_format("lignes") }}')
),

fichiers_bronze as (
    select file_path from {{ ref('brz_dist_fr__ventes_stage') }}
    union distinct
    select file_path from {{ ref('brz_dist_us__ventes_stage') }}
    union distinct
    select file_path from {{ ref('brz_dist_us__controles_stage') }}
    union distinct
    select file_path from {{ ref('brz_dist_mx__ventes_stage') }}
    union distinct
    select file_path from {{ ref('brz_dist_mx__controles_stage') }}
    union distinct
    select file_path from {{ ref('brz_reference__sku_master_stage') }}
    union distinct
    select file_path from {{ ref('brz_reference__distributors') }}
    union distinct
    select file_path from {{ ref('brz_reference__distributor_sku_mapping') }}
    union distinct
    select file_path from {{ ref('brz_reference__fx_monthly_rates') }}
),

final as (
    select fichiers_stage.file_path
    from fichiers_stage
    left join fichiers_bronze
        on fichiers_stage.file_path = fichiers_bronze.file_path
    where fichiers_bronze.file_path is null
)

select file_path from final
