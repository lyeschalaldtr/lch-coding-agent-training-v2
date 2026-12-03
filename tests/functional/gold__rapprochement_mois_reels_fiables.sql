-- #13, #21, #23 : sur les fichiers réels, les 42 mois (18 × FR, US, plus 6 × MX) ont un total déclaré,
-- et seuls les mois connus pour être hors tolérance sont non fiables. Valeurs recalculées sur les fichiers bruts :
-- - US 2025-09 : SELLOUT_09_2025.ctl déclare 2 321 bouteilles, les lignes du CSV en somment 2 253
--   (écart 2,93 %) : non fiable, toujours chargé ;
-- - US 2025-05 : montant déclaré 115 610,63, calculé 115 034,01 (écart 0,4988 %) : fiable, cas limite ;
-- - FR 2025-11 : version 2, 2 898 bouteilles des deux côtés ;
-- - FR 2026-03 : version 2, 3 892 bouteilles des deux côtés ;
-- - MX 2026-01 : version 1, 3 460 bouteilles des deux côtés (control_2026-01.json), fiable.
-- Échec : un mois sans total déclaré, une fiabilité différente de l'attendu, un nombre de mois différent de 42,
-- ou un mois de référence avec d'autres valeurs.
with rapprochement as (
    select
        distributor_id,
        sales_month,
        file_version,
        declared_bottles,
        computed_bottles,
        is_reliable
    from {{ ref('file_reconciliation') }}
),

-- mois de référence : valeurs lues dans les fichiers bruts (#21, #23)
references_brutes as (
    select
        column1::varchar as distributor_id,
        column2::date as sales_month,
        column3::number as file_version,
        column4::number as declared_bottles,
        column5::number as computed_bottles,
        column6::boolean as is_reliable
    from
        values
        ('US', '2025-09-01', 1, 2321, 2253, false),
        ('US', '2025-05-01', 1, 3912, 3912, true),
        ('FR', '2025-11-01', 2, 2898, 2898, true),
        ('FR', '2026-03-01', 2, 3892, 3892, true),
        ('MX', '2026-01-01', 1, 3460, 3460, true)
),

attendu as (
    select
        rapprochement.distributor_id,
        rapprochement.sales_month,
        rapprochement.file_version,
        rapprochement.declared_bottles,
        rapprochement.computed_bottles,
        rapprochement.is_reliable,
        references_brutes.file_version as file_version_attendue,
        references_brutes.declared_bottles as declared_bottles_attendu,
        references_brutes.computed_bottles as computed_bottles_attendu,
        references_brutes.distributor_id is not null as est_reference,
        coalesce(references_brutes.is_reliable, true) as is_reliable_attendu
    from rapprochement
    left join references_brutes
        on
            rapprochement.distributor_id = references_brutes.distributor_id
            and rapprochement.sales_month = references_brutes.sales_month
),

nb_mois as (
    select count(*) as nb
    from rapprochement
),

final as (
    select
        distributor_id,
        sales_month,
        file_version,
        declared_bottles,
        computed_bottles,
        is_reliable
    from attendu
    where
        declared_bottles is null
        or is_reliable is distinct from is_reliable_attendu
        or (
            est_reference
            and (
                file_version is distinct from file_version_attendue
                or declared_bottles is distinct from declared_bottles_attendu
                or computed_bottles is distinct from computed_bottles_attendu
            )
        )
    union all
    select
        'nombre de mois' as distributor_id,
        null as sales_month,
        null as file_version,
        null as declared_bottles,
        nb as computed_bottles,
        null as is_reliable
    from nb_mois
    where nb != 42
)

select
    distributor_id,
    sales_month,
    file_version,
    declared_bottles,
    computed_bottles,
    is_reliable
from final
