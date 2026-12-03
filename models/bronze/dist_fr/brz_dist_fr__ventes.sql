-- Squelette (TDD) : remplacé par le modèle dans le commit feat suivant.
with final as (
    select
        date_vente,
        code_produit,
        libelle,
        quantite,
        prix_unitaire,
        montant_ht,
        client,
        null::varchar as file_name,
        null::varchar as distributor_id,
        null::varchar as file_month,
        null::varchar as file_version,
        file_row_number,
        file_last_modified,
        loaded_at
    from {{ ref('brz_dist_fr__ventes_stage') }}
    where false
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
