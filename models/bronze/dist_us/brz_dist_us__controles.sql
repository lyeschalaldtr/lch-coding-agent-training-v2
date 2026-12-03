-- Totaux déclarés par les fichiers .ctl US, en texte, avec les métadonnées tirées du nom de fichier.
-- Une ligne par fichier .ctl : le rapprochement avec les ventes se fait en silver/gold.
with lignes as (
    select
        bottles,
        amount,
        file_path,
        file_row_number,
        file_last_modified,
        loaded_at
    from {{ ref('brz_dist_us__controles_stage') }}
),

noms_fichiers as (
    select
        bottles,
        amount,
        file_path,
        file_row_number,
        file_last_modified,
        loaded_at,
        split_part(file_path, '/', -1) as file_name
    from lignes
),

metadonnees as (
    select
        bottles,
        amount,
        file_name,
        file_row_number,
        file_last_modified,
        loaded_at,
        -- distributeur : dossier de landing dist_<code>
        upper(replace(split_part(file_path, '/', 1), 'dist_', '')) as distributor_id,
        -- SELLOUT_MM_AAAA : mois du fichier au format AAAA-MM
        regexp_substr(file_name, '^SELLOUT_[0-9]{2}_([0-9]{4})', 1, 1, 'e', 1)
        || '-' || regexp_substr(file_name, '^SELLOUT_([0-9]{2})_', 1, 1, 'e', 1) as file_month,
        -- pas de suffixe _vN : version 1 (ADR 0005)
        coalesce(regexp_substr(file_name, '_v([0-9]+)[.][a-z]+$', 1, 1, 'e', 1), '1') as file_version
    from noms_fichiers
),

final as (
    select
        bottles,
        amount,
        file_name,
        distributor_id,
        file_month,
        file_version,
        file_row_number,
        file_last_modified,
        loaded_at
    from metadonnees
)

select
    bottles,
    amount,
    file_name,
    distributor_id,
    file_month,
    file_version,
    file_row_number,
    file_last_modified,
    loaded_at
from final
