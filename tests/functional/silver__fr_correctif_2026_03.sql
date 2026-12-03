-- #21, ADR 0005 : FR 2026-03 = 3 892 bouteilles et 110 355,26 € (ventes_2026-03_v2.csv), jamais 3 853 (v1)
-- ni 7 745 (v1 + v2). Valeurs recalculées sur le fichier brut v2 (ligne TOTAL;;;3892;;110 355,26;).
-- À lancer après deux exécutions successives du pipeline : le résultat ne doit pas changer.
-- Échec : un autre total, une autre version que 2, ou un autre fichier que ventes_2026-03_v2.csv.
with mois as (
    select
        count(*) as lignes,
        sum(bottles) as bottles,
        sum(net_amount_local) as net_amount_local,
        listagg(distinct file_version, ',') as versions,
        listagg(distinct file_name, ',') as fichiers
    from {{ ref('slv_ventes_fr') }}
    where sales_month = '2026-03-01'
),

final as (
    select
        lignes,
        bottles,
        net_amount_local,
        versions,
        fichiers
    from mois
    where
        lignes is distinct from 329
        or bottles is distinct from 3892
        or net_amount_local is distinct from 110355.26
        or versions is distinct from '2'
        or fichiers is distinct from 'ventes_2026-03_v2.csv'
)

select
    lignes,
    bottles,
    net_amount_local,
    versions,
    fichiers
from final
