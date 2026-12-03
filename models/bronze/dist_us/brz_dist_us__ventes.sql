-- Ventes US en bronze : colonnes brutes en texte, plus les métadonnées tirées du nom de fichier.
-- Aucune ligne filtrée ni dédoublonnée : les doublons exacts restent ici, le silver en décide (ADR 0002).
with lignes as (
    select
        txn_date,
        item_number,
        item_description,
        txn_type,
        qty,
        ext_price_usd,
        file_path,
        file_row_number,
        file_last_modified,
        loaded_at
    from {{ ref('brz_dist_us__ventes_stage') }}
),

noms_fichiers as (
    select
        txn_date,
        item_number,
        item_description,
        txn_type,
        qty,
        ext_price_usd,
        file_path,
        file_row_number,
        file_last_modified,
        loaded_at,
        split_part(file_path, '/', -1) as file_name
    from lignes
),

metadonnees as (
    select
        txn_date,
        item_number,
        item_description,
        txn_type,
        qty,
        ext_price_usd,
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
        txn_date,
        item_number,
        item_description,
        txn_type,
        qty,
        ext_price_usd,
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
    txn_date,
    item_number,
    item_description,
    txn_type,
    qty,
    ext_price_usd,
    file_name,
    distributor_id,
    file_month,
    file_version,
    file_row_number,
    file_last_modified,
    loaded_at
from final
