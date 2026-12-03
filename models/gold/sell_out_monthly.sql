-- sell_out_monthly (contrat, README) : une ligne par distributeur, SKU et mois du fichier qui déclare la vente (#12).
with ventes as (
    select
        distributor_id,
        sales_month,
        sale_date,
        sku,
        bottles,
        net_amount_local,
        currency
    from {{ ref('slv_ventes') }}
),

produits as (
    select
        sku,
        bottle_ml,
        valid_from,
        valid_to
    from {{ ref('dim_product') }}
),

taux as (
    select
        rate_month,
        currency,
        rate_per_eur
    from {{ ref('slv_taux_change') }}
),

rapprochement as (
    select
        distributor_id,
        sales_month,
        is_reliable
    from {{ ref('file_reconciliation') }}
),

-- règle : contenance de la version du produit valide à la date de vente (ADR 0008) ;
-- sku = '-1' ne trouve aucun produit, ses litres restent vides
ventes_litres as (
    select
        ventes.distributor_id,
        ventes.sales_month,
        ventes.sku,
        ventes.bottles,
        ventes.net_amount_local,
        ventes.currency,
        ventes.bottles * produits.bottle_ml / 1000 as liters
    from ventes
    left join produits
        on
            ventes.sku = produits.sku
            and ventes.sale_date >= produits.valid_from
            and (produits.valid_to is null or ventes.sale_date <= produits.valid_to)
),

-- règle : grain distributeur, SKU, mois du fichier ; les retours (bouteilles et montants négatifs) s'y soustraient
ventes_mensuelles as (
    select
        distributor_id,
        sku,
        sales_month,
        currency,
        sum(bottles) as bottles,
        sum(liters) as liters,
        sum(net_amount_local) as net_amount_local
    from ventes_litres
    group by distributor_id, sku, sales_month, currency
),

-- règle : conversion en euros au taux du mois du fichier qui déclare la vente, taux « 1 EUR = x devise »
ventes_euros as (
    select
        ventes_mensuelles.distributor_id,
        ventes_mensuelles.sku,
        ventes_mensuelles.sales_month,
        ventes_mensuelles.currency,
        ventes_mensuelles.bottles,
        ventes_mensuelles.liters,
        ventes_mensuelles.net_amount_local,
        ventes_mensuelles.net_amount_local / taux.rate_per_eur as net_amount_eur
    from ventes_mensuelles
    left join taux
        on
            ventes_mensuelles.sales_month = taux.rate_month
            and ventes_mensuelles.currency = taux.currency
),

-- règle : exercice fiscal du 1er juillet au 30 juin, nommé par l'année où il se termine
-- règle : caisses de 9 litres, litres / 9 quelle que soit la contenance
-- règle : fiabilité reprise de file_reconciliation ; un mois sans rapprochement n'est pas fiable
calculs as (
    select
        ventes_euros.distributor_id,
        ventes_euros.sku,
        ventes_euros.sales_month,
        ventes_euros.bottles,
        ventes_euros.liters,
        ventes_euros.net_amount_local,
        ventes_euros.currency,
        ventes_euros.net_amount_eur,
        year(ventes_euros.sales_month) + iff(month(ventes_euros.sales_month) >= 7, 1, 0) as fiscal_year,
        mod(month(ventes_euros.sales_month) + 5, 12) + 1 as fiscal_month,
        ventes_euros.liters / 9 as cases_9l,
        coalesce(rapprochement.is_reliable, false) as is_reliable
    from ventes_euros
    left join rapprochement
        on
            ventes_euros.distributor_id = rapprochement.distributor_id
            and ventes_euros.sales_month = rapprochement.sales_month
),

-- types et arrondis du contrat : volumes à 3 décimales, montants à 2
final as (
    select
        distributor_id::varchar as distributor_id,
        sku::varchar as sku,
        sales_month::date as sales_month,
        fiscal_year::integer as fiscal_year,
        fiscal_month::integer as fiscal_month,
        bottles::integer as bottles,
        round(liters, 3)::number(18, 3) as liters,
        round(cases_9l, 3)::number(18, 3) as cases_9l,
        round(net_amount_local, 2)::number(18, 2) as net_amount_local,
        currency::varchar as currency,
        round(net_amount_eur, 2)::number(18, 2) as net_amount_eur,
        is_reliable::boolean as is_reliable
    from calculs
)

select
    distributor_id,
    sku,
    sales_month,
    fiscal_year,
    fiscal_month,
    bottles,
    liters,
    cases_9l,
    net_amount_local,
    currency,
    net_amount_eur,
    is_reliable
from final
