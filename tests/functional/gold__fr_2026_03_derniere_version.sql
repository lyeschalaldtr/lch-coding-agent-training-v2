-- #21, ADR 0005 : en gold, FR 2026-03 ne compte que ventes_2026-03_v2.csv.
-- sell_out_monthly : 3 892 bouteilles et 110 355,26 € au total (jamais 3 853 / 109 439,44 de v1, ni la somme).
-- file_reconciliation : une ligne, file_version = 2, déclaré = calculé = 3 892 / 110 355,26, fiable.
-- Valeurs recalculées sur le fichier brut v2. Échec : une ligne qui décrit l'écart.
with ventes as (
    select
        sum(bottles) as bottles,
        sum(net_amount_local) as net_amount_local
    from {{ ref('sell_out_monthly') }}
    where
        distributor_id = 'FR'
        and sales_month = '2026-03-01'
),

rapprochement as (
    select
        count(*) as lignes,
        max(file_version) as file_version,
        max(declared_bottles) as declared_bottles,
        max(computed_bottles) as computed_bottles,
        max(declared_amount_local) as declared_amount_local,
        max(computed_amount_local) as computed_amount_local,
        min(is_reliable) as is_reliable
    from {{ ref('file_reconciliation') }}
    where
        distributor_id = 'FR'
        and sales_month = '2026-03-01'
),

final as (
    select
        'sell_out_monthly' as modele,
        'bouteilles ' || coalesce(to_varchar(bottles), 'null')
        || ', montant ' || coalesce(to_varchar(net_amount_local), 'null') as constat
    from ventes
    where
        bottles is distinct from 3892
        or net_amount_local is distinct from 110355.26
    union all
    select
        'file_reconciliation' as modele,
        'lignes ' || lignes || ', version ' || coalesce(to_varchar(file_version), 'null')
        || ', déclaré ' || coalesce(to_varchar(declared_bottles), 'null')
        || ' / ' || coalesce(to_varchar(declared_amount_local), 'null')
        || ', calculé ' || coalesce(to_varchar(computed_bottles), 'null')
        || ' / ' || coalesce(to_varchar(computed_amount_local), 'null')
        || ', fiable ' || coalesce(to_varchar(is_reliable), 'null') as constat
    from rapprochement
    where
        lignes != 1
        or file_version is distinct from 2
        or declared_bottles is distinct from 3892
        or computed_bottles is distinct from 3892
        or declared_amount_local is distinct from 110355.26
        or computed_amount_local is distinct from 110355.26
        or is_reliable is distinct from true
)

select
    modele,
    constat
from final
