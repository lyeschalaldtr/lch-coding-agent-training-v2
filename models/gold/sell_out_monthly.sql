-- sell_out_monthly (contrat, README) : une ligne par distributeur, SKU et mois du fichier (#12).
-- Squelette : le modèle est écrit après ses tests unitaires.
select
    null::varchar as distributor_id,
    null::varchar as sku,
    null::date as sales_month,
    null::integer as fiscal_year,
    null::integer as fiscal_month,
    null::integer as bottles,
    null::number(18, 3) as liters,
    null::number(18, 3) as cases_9l,
    null::number(18, 2) as net_amount_local,
    null::varchar as currency,
    null::number(18, 2) as net_amount_eur,
    null::boolean as is_reliable
from {{ ref('slv_ventes') }}
cross join {{ ref('dim_product') }}
cross join {{ ref('slv_taux_change') }}
cross join {{ ref('file_reconciliation') }}
where false
