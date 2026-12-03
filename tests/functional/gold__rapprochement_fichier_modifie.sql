-- #13, ADR 0010 : un fichier modifié d'une bouteille de plus sur 100 devient non fiable.
-- Les fichiers de landing/ ne se modifient pas : pour chaque mois réel, on ajoute aux bouteilles calculées
-- une bouteille par tranche de 100 bouteilles déclarées (arrondi au-dessus), puis on applique la règle de
-- tolérance de file_reconciliation (macro dans_la_tolerance) sur les vrais totaux.
-- Échec : un mois réel qui resterait dans la tolérance avec ces bouteilles en plus.
with rapprochement as (
    select
        distributor_id,
        sales_month,
        declared_bottles,
        computed_bottles
    from {{ ref('file_reconciliation') }}
),

fichiers_modifies as (
    select
        distributor_id,
        sales_month,
        declared_bottles,
        computed_bottles + ceil(declared_bottles / 100) as computed_bottles_modifie
    from rapprochement
),

final as (
    select
        distributor_id,
        sales_month,
        declared_bottles,
        computed_bottles_modifie
    from fichiers_modifies
    where coalesce({{ dans_la_tolerance('computed_bottles_modifie', 'declared_bottles') }}, true)
)

select
    distributor_id,
    sales_month,
    declared_bottles,
    computed_bottles_modifie
from final
