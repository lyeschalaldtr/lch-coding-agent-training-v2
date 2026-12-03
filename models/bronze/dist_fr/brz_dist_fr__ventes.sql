-- Ventes FR en bronze : colonnes brutes en texte, plus les métadonnées tirées du nom de fichier.
-- Aucune ligne filtrée : la ligne TOTAL et toutes les versions restent ici (ADR 0002, ADR 0005).
with ventes as (
    select
        date_vente,
        code_produit,
        libelle,
        quantite,
        prix_unitaire,
        montant_ht,
        client,
        file_path,
        file_row_number,
        file_last_modified,
        loaded_at
    from {{ ref('brz_dist_fr__ventes_stage') }}
),

noms_fichiers as (
    select
        date_vente,
        code_produit,
        libelle,
        quantite,
        prix_unitaire,
        montant_ht,
        client,
        file_path,
        file_row_number,
        file_last_modified,
        loaded_at,
        split_part(file_path, '/', -1) as file_name
    from ventes
),

metadonnees as (
    select
        date_vente,
        code_produit,
        libelle,
        quantite,
        prix_unitaire,
        montant_ht,
        client,
        file_name,
        file_row_number,
        file_last_modified,
        loaded_at,
        -- distributeur : dossier de landing dist_<code>
        upper(replace(split_part(file_path, '/', 1), 'dist_', '')) as distributor_id,
        -- ventes_AAAA-MM_vN.csv : mois et version du fichier
        regexp_substr(file_name, 'ventes_([0-9]{4}-[0-9]{2})_v[0-9]+[.]csv$', 1, 1, 'e', 1) as file_month,
        regexp_substr(file_name, '_v([0-9]+)[.]csv$', 1, 1, 'e', 1) as file_version
    from noms_fichiers
),

final as (
    select
        date_vente,
        code_produit,
        libelle,
        quantite,
        prix_unitaire,
        montant_ht,
        client,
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
    date_vente,
    code_produit,
    libelle,
    quantite,
    prix_unitaire,
    montant_ht,
    client,
    file_name,
    distributor_id,
    file_month,
    file_version,
    file_row_number,
    file_last_modified,
    loaded_at
from final
