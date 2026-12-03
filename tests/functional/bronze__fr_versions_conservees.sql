-- #7, ADR 0005 : toutes les versions sont gardées en bronze.
-- ventes_2025-11_v1.csv et ventes_2025-11_v2.csv sont tous deux présents, avec leur version.
with versions as (
    select
        file_month,
        listagg(distinct file_version, ',') within group (order by file_version) as versions
    from {{ ref('brz_dist_fr__ventes') }}
    where file_month = '2025-11'
    group by file_month
),

attendu as (
    select '2025-11' as file_month
),

final as (
    select
        attendu.file_month,
        versions.versions
    from attendu
    left join versions
        on attendu.file_month = versions.file_month
    where versions.versions is distinct from '1,2'
)

select
    file_month,
    versions
from final
