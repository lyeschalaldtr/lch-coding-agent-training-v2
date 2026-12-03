-- #21, ADR 0005 : pour chaque mois FR, slv_ventes_fr ne garde que la version la plus haute reçue en bronze,
-- et un seul fichier. Vaut pour tout futur correctif (2025-11 et 2026-03 aujourd'hui).
-- Échec : un mois dont la version retenue n'est pas la plus haute du bronze, ou qui mêle plusieurs fichiers.
with versions_bronze as (
    select
        file_month,
        max(to_number(file_version)) as version_max
    from {{ ref('brz_dist_fr__ventes') }}
    group by file_month
),

versions_silver as (
    select
        to_char(sales_month, 'YYYY-MM') as file_month,
        min(file_version) as version_min,
        max(file_version) as version_max,
        count(distinct file_name) as fichiers
    from {{ ref('slv_ventes_fr') }}
    group by sales_month
),

final as (
    select
        versions_bronze.version_max as version_max_bronze,
        versions_silver.version_min,
        versions_silver.version_max,
        versions_silver.fichiers,
        coalesce(versions_bronze.file_month, versions_silver.file_month) as file_month
    from versions_bronze
    full outer join versions_silver
        on versions_bronze.file_month = versions_silver.file_month
    where
        versions_silver.version_min is distinct from versions_bronze.version_max
        or versions_silver.version_max is distinct from versions_bronze.version_max
        or versions_silver.fichiers != 1
)

select
    file_month,
    version_max_bronze,
    version_min,
    version_max,
    fichiers
from final
