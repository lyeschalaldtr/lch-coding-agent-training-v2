-- #7, #21, ADR 0005 : toutes les versions sont gardées en bronze.
-- ventes_2025-11_v1.csv et _v2.csv, ventes_2026-03_v1.csv et _v2.csv sont tous présents, avec leur version.
with versions as (
    select
        file_month,
        listagg(distinct file_version, ',') within group (order by file_version) as versions
    from {{ ref('brz_dist_fr__ventes') }}
    where file_month in ('2025-11', '2026-03')
    group by file_month
),

attendu as (
    select column1::varchar as file_month
    from values ('2025-11'), ('2026-03')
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
