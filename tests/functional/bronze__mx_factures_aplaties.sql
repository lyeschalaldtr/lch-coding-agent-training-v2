-- #23, ADR 0012 : les 6 fichiers ventas_2026-MM.jsonl donnent 666 factures et 1 654 lignes produit en bronze
-- (recomptés sur les fichiers bruts), et control_2026-01.json une ligne : botellas '3460', importe_mxn '1548084.4'.
-- Échec : une ligne par compte différent de l'attendu.
with ventes as (
    select
        count(distinct file_name || '#' || file_row_number) as nb_factures,
        count(*) as nb_lignes
    from {{ ref('brz_dist_mx__ventes') }}
),

controle as (
    select
        count(*) as nb,
        max(botellas) as botellas,
        max(importe_mxn) as importe_mxn
    from {{ ref('brz_dist_mx__controles') }}
    where file_name = 'control_2026-01.json'
),

final as (
    select
        'factures' as controle,
        nb_factures::varchar as trouve
    from ventes
    where nb_factures != 666
    union all
    select
        'lignes produit' as controle,
        nb_lignes::varchar as trouve
    from ventes
    where nb_lignes != 1654
    union all
    select
        'control_2026-01' as controle,
        nb || ' / ' || botellas || ' / ' || importe_mxn as trouve
    from controle
    where
        nb != 1
        or botellas is distinct from '3460'
        or importe_mxn is distinct from '1548084.4'
)

select
    controle,
    trouve
from final
