-- Squelette (#8) : colonnes du modèle, aucune ligne. Le modèle est écrit après les tests unitaires.
select
    cast(null as varchar) as distributor_id,
    cast(null as date) as sales_month,
    cast(null as varchar) as file_name,
    cast(null as number(18, 0)) as file_version,
    cast(null as number(18, 0)) as declared_bottles,
    cast(null as number(18, 2)) as declared_amount_local
from {{ ref('brz_dist_fr__ventes') }}
where false
