-- Squelette (#13) : colonnes et types du contrat, aucune ligne. Le modèle vient au commit suivant.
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

final as (
    select
        ventes.distributor_id::varchar as distributor_id,
        ventes.sales_month::date as sales_month,
        ventes.file_version::integer as file_version,
        totaux_declares_fr.declared_bottles::integer as declared_bottles,
        ventes.bottles::integer as computed_bottles,
        totaux_declares_us.declared_amount_local::number(18, 2) as declared_amount_local,
        ventes.net_amount_local::number(18, 2) as computed_amount_local,
        false as is_reliable
    from ventes
    cross join totaux_declares_fr
    cross join totaux_declares_us
    where false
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
