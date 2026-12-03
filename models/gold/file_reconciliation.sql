-- file_reconciliation (contrat, README) : une ligne par distributeur et par mois, pour la version retenue
-- du fichier. Rapproche les totaux déclarés des totaux calculés sur les ventes (#13, ADR 0010).
with ventes as (
    select
        distributor_id,
        sales_month,
        file_version,
        bottles,
        net_amount_local
    from {{ ref('slv_ventes') }}
),

totaux_declares_fr as (
    select
        distributor_id,
        sales_month,
        file_version,
        declared_bottles,
        declared_amount_local
    from {{ ref('slv_totaux_declares_fr') }}
),

totaux_declares_us as (
    select
        distributor_id,
        sales_month,
        file_version,
        declared_bottles,
        declared_amount_local
    from {{ ref('slv_totaux_declares_us') }}
),

totaux_declares_mx as (
    select
        distributor_id,
        sales_month,
        file_version,
        declared_bottles,
        declared_amount_local
    from {{ ref('slv_totaux_declares_mx') }}
),

-- règle : fichiers correctifs, le silver ne transmet que la dernière version du mois (ADR 0005)
totaux_calcules as (
    select
        distributor_id,
        sales_month,
        file_version,
        sum(bottles) as computed_bottles,
        sum(net_amount_local) as computed_amount_local
    from ventes
    group by distributor_id, sales_month, file_version
),

totaux_declares as (
    select
        distributor_id,
        sales_month,
        file_version,
        declared_bottles,
        declared_amount_local
    from totaux_declares_fr
    union all
    select
        distributor_id,
        sales_month,
        file_version,
        declared_bottles,
        declared_amount_local
    from totaux_declares_us
    union all
    select
        distributor_id,
        sales_month,
        file_version,
        declared_bottles,
        declared_amount_local
    from totaux_declares_mx
),

-- un mois présent d'un seul côté reste une ligne : sans total déclaré, ou sans vente (calculé à 0)
-- jointure sans file_version : ventes et totaux retiennent la même version en silver (ADR 0005)
rapprochement as (
    select
        totaux_declares.declared_bottles,
        totaux_declares.declared_amount_local,
        coalesce(totaux_declares.distributor_id, totaux_calcules.distributor_id) as distributor_id,
        coalesce(totaux_declares.sales_month, totaux_calcules.sales_month) as sales_month,
        coalesce(totaux_declares.file_version, totaux_calcules.file_version) as file_version,
        coalesce(totaux_calcules.computed_bottles, 0) as computed_bottles,
        coalesce(totaux_calcules.computed_amount_local, 0) as computed_amount_local
    from totaux_calcules
    full outer join totaux_declares
        on
            totaux_calcules.distributor_id = totaux_declares.distributor_id
            and totaux_calcules.sales_month = totaux_declares.sales_month
),

-- règle : rapprochement, non fiable au-delà de tolerance_rapprochement_pct % d'écart rapporté au total
-- déclaré, sur les bouteilles OU sur le montant ; exactement le seuil reste fiable (ADR 0010).
-- Déclaré nul : fiable seulement avec un calculé nul (macro dans_la_tolerance). Total déclaré absent : non fiable.
fiabilite as (
    select
        distributor_id,
        sales_month,
        file_version,
        declared_bottles,
        computed_bottles,
        declared_amount_local,
        computed_amount_local,
        coalesce(
            {{ dans_la_tolerance('computed_bottles', 'declared_bottles') }}
            and {{ dans_la_tolerance('computed_amount_local', 'declared_amount_local') }},
            false
        ) as is_reliable
    from rapprochement
),

final as (
    select
        distributor_id::varchar as distributor_id,
        sales_month::date as sales_month,
        file_version::integer as file_version,
        declared_bottles::integer as declared_bottles,
        computed_bottles::integer as computed_bottles,
        round(declared_amount_local, 2)::number(18, 2) as declared_amount_local,
        round(computed_amount_local, 2)::number(18, 2) as computed_amount_local,
        is_reliable::boolean as is_reliable
    from fiabilite
)

select
    distributor_id,
    sales_month,
    file_version,
    declared_bottles,
    computed_bottles,
    declared_amount_local,
    computed_amount_local,
    is_reliable
from final
