-- Ventes US typées et normalisées : une ligne par ligne de vente du fichier retenu.
-- Mêmes colonnes que slv_ventes_fr (#8). Codes produits non résolus ici (S3).
with ventes as (
    select
        txn_date,
        item_number,
        txn_type,
        qty,
        ext_price_usd,
        distributor_id,
        file_name,
        file_month,
        file_version,
        file_row_number
    from {{ ref('brz_dist_us__ventes') }}
),

distributeurs as (
    select
        distributor_id,
        currency
    from {{ ref('brz_reference__distributors') }}
),

-- règle : fichiers correctifs, seule la dernière version du mois est retenue (ADR 0005)
-- (les fichiers US n'ont pas de suffixe de version : toujours 1, la règle reste appliquée)
-- règle : doublons exacts gardés, aucun dédoublonnage (ADR 0006)
derniere_version as (
    select
        txn_date,
        item_number,
        txn_type,
        qty,
        ext_price_usd,
        distributor_id,
        file_name,
        file_month,
        file_version,
        file_row_number
    from ventes
    qualify to_number(file_version) = max(to_number(file_version)) over (partition by distributor_id, file_month)
),

ventes_typees as (
    select
        distributor_id,
        file_name,
        file_row_number,
        item_number as distributor_product_code,
        -- règle : mois de la vente = mois du fichier qui la déclare
        to_date(file_month || '-01', 'YYYY-MM-DD') as sales_month,
        to_number(file_version) as file_version,
        -- format US : mois/jour/année
        try_to_date(txn_date, 'MM/DD/YYYY') as sale_date,
        -- règle : retour signalé par Type = RET, quantité et montant positifs dans le fichier : passés en négatif
        -- (type inconnu : signe NULL, bouteilles et montant NULL, le test not_null échoue)
        case txn_type
            when 'SALE' then 1
            when 'RET' then -1
        end as signe,
        try_to_number(qty, 18, 0) as quantite,
        -- format US : symbole dollar, virgule des milliers, point décimal
        try_to_number(replace(replace(ext_price_usd, '$', ''), ',', ''), 18, 2) as montant
    from derniere_version
),

ventes_signees as (
    select
        distributor_id,
        file_name,
        file_row_number,
        distributor_product_code,
        sales_month,
        file_version,
        sale_date,
        signe * quantite as bottles,
        signe * montant as net_amount_local
    from ventes_typees
),

final as (
    select
        ventes_signees.distributor_id,
        ventes_signees.sales_month,
        ventes_signees.file_name,
        ventes_signees.file_version,
        ventes_signees.file_row_number,
        ventes_signees.sale_date,
        ventes_signees.distributor_product_code,
        ventes_signees.bottles,
        ventes_signees.net_amount_local,
        -- devise locale lue dans le référentiel des distributeurs
        distributeurs.currency
    from ventes_signees
    left join distributeurs
        on ventes_signees.distributor_id = distributeurs.distributor_id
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
