-- Totaux déclarés FR : la ligne TOTAL de chaque fichier, typée, pour la version retenue du mois.
-- Base du rapprochement (#13).
with ventes as (
    select
        date_vente,
        quantite,
        montant_ht,
        distributor_id,
        file_name,
        file_month,
        file_version
    from {{ ref('brz_dist_fr__ventes') }}
),

-- règle : fichiers correctifs, seule la dernière version du mois est retenue (ADR 0005)
-- (version calculée sur toutes les lignes du fichier, comme dans slv_ventes_fr)
derniere_version as (
    select
        date_vente,
        quantite,
        montant_ht,
        distributor_id,
        file_name,
        file_month,
        file_version
    from ventes
    qualify to_number(file_version) = max(to_number(file_version)) over (partition by distributor_id, file_month)
),

-- règle : la ligne TOTAL porte les totaux déclarés du fichier
lignes_total as (
    select
        quantite,
        montant_ht,
        distributor_id,
        file_name,
        file_month,
        file_version
    from derniere_version
    where date_vente = 'TOTAL'
),

totaux_types as (
    select
        distributor_id,
        file_name,
        to_date(file_month || '-01', 'YYYY-MM-DD') as sales_month,
        to_number(file_version) as file_version,
        try_to_number(quantite, 18, 0) as declared_bottles,
        -- format FR : espace des milliers, virgule décimale
        try_to_number(replace(replace(montant_ht, ' ', ''), ',', '.'), 18, 2) as declared_amount_local
    from lignes_total
),

final as (
    select
        distributor_id,
        sales_month,
        file_name,
        file_version,
        declared_bottles,
        declared_amount_local
    from totaux_types
)

select
    distributor_id,
    sales_month,
    file_name,
    file_version,
    declared_bottles,
    declared_amount_local
from final
