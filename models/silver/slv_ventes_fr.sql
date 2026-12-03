-- Squelette (#8) : colonnes du modèle, aucune ligne. Le modèle est écrit après les tests unitaires.
select
    cast(null as varchar) as distributor_id,
    cast(null as date) as sales_month,
    cast(null as varchar) as file_name,
    cast(null as number(18, 0)) as file_version,
    cast(null as number(18, 0)) as file_row_number,
    cast(null as date) as sale_date,
    cast(null as varchar) as distributor_product_code,
    cast(null as number(18, 0)) as bottles,
    cast(null as number(18, 2)) as net_amount_local,
    cast(null as varchar) as currency
from {{ ref('brz_dist_fr__ventes') }}
cross join {{ ref('brz_reference__distributors') }}
where false
