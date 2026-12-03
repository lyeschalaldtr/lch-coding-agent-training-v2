-- Ventes MX en bronze : factures aplaties, une ligne par produit facturé (ADR 0012), tout en texte,
-- plus les métadonnées tirées du nom de fichier. Aucun typage, aucun filtre (ADR 0002).
with factures as (
    select
        factura,
        fecha,
        tipo,
        cliente,
        lineas,
        file_path,
        file_row_number,
        file_last_modified,
        loaded_at
    from {{ ref('brz_dist_mx__ventes_stage') }}
),

-- une ligne par élément de lineas ; outer => true garde une facture sans lineas (colonnes produit vides)
lignes as (
    select
        factures.factura,
        factures.fecha,
        factures.tipo,
        factures.cliente,
        factures.file_path,
        factures.file_row_number,
        factures.file_last_modified,
        factures.loaded_at,
        produits.value:codigo::varchar as codigo,
        produits.value:cantidad::varchar as cantidad,
        produits.value:importe::varchar as importe,
        produits.index + 1 as line_number
    from factures,
        lateral flatten(input => parse_json(factures.lineas), outer => true) as produits
),

metadonnees as (
    select
        factura,
        fecha,
        tipo,
        cliente,
        codigo,
        cantidad,
        importe,
        file_row_number,
        line_number,
        file_last_modified,
        loaded_at,
        split_part(file_path, '/', -1) as file_name,
        -- distributeur : dossier de landing dist_<code>
        upper(replace(split_part(file_path, '/', 1), 'dist_', '')) as distributor_id,
        -- ventas_AAAA-MM.jsonl : mois du fichier
        regexp_substr(split_part(file_path, '/', -1), 'ventas_([0-9]{4}-[0-9]{2})', 1, 1, 'e', 1) as file_month,
        -- pas de suffixe _vN : version 1 (ADR 0005)
        coalesce(regexp_substr(split_part(file_path, '/', -1), '_v([0-9]+)[.][a-z]+$', 1, 1, 'e', 1), '1')
            as file_version
    from lignes
),

final as (
    select
        factura,
        fecha,
        tipo,
        cliente,
        codigo,
        cantidad,
        importe,
        file_name,
        distributor_id,
        file_month,
        file_version,
        file_row_number,
        line_number,
        file_last_modified,
        loaded_at
    from metadonnees
)

select
    factura,
    fecha,
    tipo,
    cliente,
    codigo,
    cantidad,
    importe,
    file_name,
    distributor_id,
    file_month,
    file_version,
    file_row_number,
    line_number,
    file_last_modified,
    loaded_at
from final
