-- Squelette (#10) : ventes FR + US consolidées avec leur SKU. Modèle écrit au commit suivant.
select
    cast(null as varchar) as distributor_id,
    cast(null as date) as sales_month,
    cast(null as varchar) as file_name,
    cast(null as number) as file_version,
    cast(null as number) as file_row_number,
    cast(null as date) as sale_date,
    cast(null as varchar) as distributor_product_code,
    cast(null as varchar) as sku,
    cast(null as number(18, 0)) as bottles,
    cast(null as number(18, 2)) as net_amount_local,
    cast(null as varchar) as currency
from {{ ref('slv_ventes_fr') }}
cross join {{ ref('slv_ventes_us') }}
cross join {{ ref('brz_reference__distributor_sku_mapping') }}
where false
