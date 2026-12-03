-- Totaux déclarés MX : le fichier control_AAAA-MM.json de chaque mois, typé, pour la version retenue du mois.
-- Base du rapprochement (#13, #23). Mêmes colonnes que slv_totaux_declares_fr et slv_totaux_declares_us.
with controles as (
    select
        botellas,
        importe_mxn,
        distributor_id,
        file_name,
        file_month,
        file_version
    from {{ ref('brz_dist_mx__controles') }}
),

-- règle : fichiers correctifs, seule la dernière version du mois est retenue (ADR 0005)
-- (les fichiers MX n'ont pas de suffixe de version : toujours 1, la règle reste appliquée)
derniere_version as (
    select
        botellas,
        importe_mxn,
        distributor_id,
        file_name,
        file_month,
        file_version
    from controles
    qualify to_number(file_version) = max(to_number(file_version)) over (partition by distributor_id, file_month)
),

-- règle : le fichier control porte les totaux déclarés du mois (bouteilles nettes, montant en MXN)
totaux_types as (
    select
        distributor_id,
        file_name,
        to_date(file_month || '-01', 'YYYY-MM-DD') as sales_month,
        to_number(file_version) as file_version,
        try_to_number(botellas, 18, 0) as declared_bottles,
        -- format JSON : point décimal, sans séparateur de milliers
        try_to_number(importe_mxn, 18, 2) as declared_amount_local
    from derniere_version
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
