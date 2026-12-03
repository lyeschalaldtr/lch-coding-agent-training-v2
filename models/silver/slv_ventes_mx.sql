-- Ventes MX typées et normalisées : une ligne par ligne de vente (produit d'une facture) du fichier retenu.
-- Mêmes colonnes que slv_ventes_fr et slv_ventes_us (#23). Codes produits non résolus ici (slv_ventes).
with ventes as (
    select
        fecha,
        tipo,
        codigo,
        cantidad,
        importe,
        distributor_id,
        file_name,
        file_month,
        file_version,
        file_row_number,
        line_number
    from {{ ref('brz_dist_mx__ventes') }}
),

distributeurs as (
    select
        distributor_id,
        currency
    from {{ ref('brz_reference__distributors') }}
),

-- règle : fichiers correctifs, seule la dernière version du mois est retenue (ADR 0005)
-- (les fichiers MX n'ont pas de suffixe de version : toujours 1, la règle reste appliquée)
derniere_version as (
    select
        fecha,
        tipo,
        codigo,
        cantidad,
        importe,
        distributor_id,
        file_name,
        file_month,
        file_version,
        file_row_number,
        line_number
    from ventes
    qualify to_number(file_version) = max(to_number(file_version)) over (partition by distributor_id, file_month)
),

ventes_typees as (
    select
        distributor_id,
        file_name,
        codigo as distributor_product_code,
        -- rang de la ligne de vente dans le fichier, par facture puis par produit (ADR 0012)
        row_number() over (partition by file_name order by file_row_number, line_number) as file_row_number,
        -- règle : mois de la vente = mois du fichier qui la déclare
        to_date(file_month || '-01', 'YYYY-MM-DD') as sales_month,
        to_number(file_version) as file_version,
        -- format MX : date ISO année-mois-jour
        try_to_date(fecha, 'YYYY-MM-DD') as sale_date,
        -- règle : retour signalé par tipo = devolucion, quantité et montant positifs dans le fichier :
        -- passés en négatif
        -- (type inconnu : signe NULL, bouteilles et montant NULL, le test not_null échoue)
        case tipo
            when 'venta' then 1
            when 'devolucion' then -1
        end as signe,
        try_to_number(cantidad, 18, 0) as quantite,
        -- format MX : nombre JSON, point décimal, sans séparateur de milliers
        try_to_number(importe, 18, 2) as montant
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
