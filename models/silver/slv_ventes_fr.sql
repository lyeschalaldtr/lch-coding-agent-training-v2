-- Ventes FR typées et normalisées : une ligne par ligne de vente du fichier retenu.
-- Colonnes communes avec les ventes US (#9). Codes produits non résolus ici (S3).
with ventes as (
    select
        date_vente,
        code_produit,
        quantite,
        montant_ht,
        distributor_id,
        file_name,
        file_month,
        file_version,
        file_row_number
    from {{ ref('brz_dist_fr__ventes') }}
),

distributeurs as (
    select
        distributor_id,
        currency
    from {{ ref('brz_reference__distributors') }}
),

-- règle : fichiers correctifs, seule la dernière version du mois est retenue (ADR 0005)
-- (version calculée sur toutes les lignes du fichier, ligne TOTAL comprise)
derniere_version as (
    select
        date_vente,
        code_produit,
        quantite,
        montant_ht,
        distributor_id,
        file_name,
        file_month,
        file_version,
        file_row_number
    from ventes
    qualify to_number(file_version) = max(to_number(file_version)) over (partition by distributor_id, file_month)
),

-- règle : ligne TOTAL = totaux déclarés, pas une vente (lue par slv_totaux_declares_fr)
-- règle : doublons exacts gardés, aucun dédoublonnage (ADR 0006)
lignes_de_vente as (
    select
        date_vente,
        code_produit,
        quantite,
        montant_ht,
        distributor_id,
        file_name,
        file_month,
        file_version,
        file_row_number
    from derniere_version
    where date_vente is distinct from 'TOTAL'
),

ventes_typees as (
    select
        distributor_id,
        file_name,
        file_row_number,
        code_produit as distributor_product_code,
        -- règle : mois de la vente = mois du fichier qui la déclare
        to_date(file_month || '-01', 'YYYY-MM-DD') as sales_month,
        to_number(file_version) as file_version,
        -- format FR : jour/mois/année
        try_to_date(date_vente, 'DD/MM/YYYY') as sale_date,
        -- règle : retours déclarés en négatif dans le fichier, gardés tels quels
        try_to_number(quantite, 18, 0) as bottles,
        -- format FR : espace des milliers, virgule décimale
        try_to_number(replace(replace(montant_ht, ' ', ''), ',', '.'), 18, 2) as net_amount_local
    from lignes_de_vente
),

final as (
    select
        ventes_typees.distributor_id,
        ventes_typees.sales_month,
        ventes_typees.file_name,
        ventes_typees.file_version,
        ventes_typees.file_row_number,
        ventes_typees.sale_date,
        ventes_typees.distributor_product_code,
        ventes_typees.bottles,
        ventes_typees.net_amount_local,
        -- devise locale lue dans le référentiel des distributeurs
        distributeurs.currency
    from ventes_typees
    left join distributeurs
        on ventes_typees.distributor_id = distributeurs.distributor_id
)

select
    distributor_id,
    sales_month,
    file_name,
    file_version,
    file_row_number,
    sale_date,
    distributor_product_code,
    bottles,
    net_amount_local,
    currency
from final
