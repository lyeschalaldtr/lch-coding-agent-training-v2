-- #10, correspondance datée : FR 2026-02, GIN-01 ne porte que AUR-GIN-75 (bascule au 2026-02-01).
-- Échec : aucune vente GIN-01 sur le mois, ou un autre SKU que AUR-GIN-75.
with mois as (
    select
        count(*) as lignes,
        listagg(distinct sku, ',') as skus
    from {{ ref('slv_ventes') }}
    where
        distributor_id = 'FR'
        and sales_month = '2026-02-01'
        and distributor_product_code = 'GIN-01'
),

final as (
    select
        lignes,
        skus
    from mois
    where lignes = 0 or skus is distinct from 'AUR-GIN-75'
)

select
    lignes,
    skus
from final
