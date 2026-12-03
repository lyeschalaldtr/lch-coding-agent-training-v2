-- #8, ADR 0005 : FR 2025-11 = 1 572 bouteilles (v2), jamais 1 595 (v1) ni 3 167 (v1 + v2).
-- À lancer après deux exécutions successives du pipeline : le résultat ne doit pas changer.
-- Échec : un autre total, une autre version que 2, ou un autre fichier que ventes_2025-11_v2.csv.
with mois as (
    select
        sum(bottles) as bottles,
        listagg(distinct file_version, ',') as versions,
        listagg(distinct file_name, ',') as fichiers
    from {{ ref('slv_ventes_fr') }}
    where sales_month = '2025-11-01'
),

final as (
    select
        bottles,
        versions,
        fichiers
    from mois
    where
        bottles is distinct from 1572
        or versions is distinct from '2'
        or fichiers is distinct from 'ventes_2025-11_v2.csv'
)

select
    bottles,
    versions,
    fichiers
from final
