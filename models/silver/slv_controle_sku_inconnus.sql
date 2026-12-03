-- Squelette (#10) : part des bouteilles sans SKU par distributeur et par mois. Modèle écrit au commit suivant.
select
    cast(null as varchar) as distributor_id,
    cast(null as date) as sales_month,
    cast(null as number(18, 0)) as bottles,
    cast(null as number(18, 0)) as bottles_sku_inconnu,
    cast(null as number(9, 2)) as part_sku_inconnu_pct,
    cast(null as boolean) as depasse_seuil,
    cast(null as varchar) as message
from {{ ref('slv_ventes') }}
where false
