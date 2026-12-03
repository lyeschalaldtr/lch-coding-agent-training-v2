-- #23 : dans sell_out_monthly, MX 2026-01, valeurs recalculées sur ventas_2026-01.jsonl
-- et le taux MXN du mois (19,7757) :
-- - AUR-WHISKY12-75 (WHI-12-750) : 865 bouteilles nettes, 648,750 l, 72,083 caisses, 528 507,00 MXN, 26 725,07 EUR,
--   exercice 2026 mois 7, fiable ;
-- - sku -1 (ESTUCHE-REG, coffret) : 4 bouteilles, litres vides, 1 192,00 MXN, 60,28 EUR.
-- Échec : une ligne de référence absente ou avec d'autres valeurs.
with attendu as (
    select
        column1::varchar as sku,
        column2::number as bottles,
        column3::number(18, 3) as liters,
        column4::number(18, 3) as cases_9l,
        column5::number(18, 2) as net_amount_local,
        column6::number(18, 2) as net_amount_eur
    from
        values
        ('AUR-WHISKY12-75', 865, 648.750, 72.083, 528507.00, 26725.07),
        ('-1', 4, null, null, 1192.00, 60.28)
),

mois as (
    select
        sku,
        fiscal_year,
        fiscal_month,
        bottles,
        liters,
        cases_9l,
        net_amount_local,
        currency,
        net_amount_eur,
        is_reliable
    from {{ ref('sell_out_monthly') }}
    where
        distributor_id = 'MX'
        and sales_month = '2026-01-01'
),

final as (
    select
        attendu.sku,
        mois.bottles,
        mois.net_amount_local,
        mois.net_amount_eur
    from attendu
    left join mois
        on attendu.sku = mois.sku
    where
        mois.sku is null
        or mois.bottles is distinct from attendu.bottles
        or mois.liters is distinct from attendu.liters
        or mois.cases_9l is distinct from attendu.cases_9l
        or mois.net_amount_local is distinct from attendu.net_amount_local
        or mois.net_amount_eur is distinct from attendu.net_amount_eur
        or mois.currency is distinct from 'MXN'
        or mois.fiscal_year is distinct from 2026
        or mois.fiscal_month is distinct from 7
        or mois.is_reliable is distinct from true
)

select
    sku,
    bottles,
    net_amount_local,
    net_amount_eur
from final
