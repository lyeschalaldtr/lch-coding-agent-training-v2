-- Part des bouteilles sans SKU (sku = '-1') par distributeur et par mois, et dépassement du seuil (#10).
-- Le test de données sur message (yml) fait échouer le build dès qu'un mois dépasse le seuil.
with ventes as (
    select
        distributor_id,
        sales_month,
        sku,
        bottles
    from {{ ref('slv_ventes') }}
),

-- règle : la part se calcule sur les bouteilles nettes des retours du mois du fichier
totaux_mois as (
    select
        distributor_id,
        sales_month,
        sum(bottles) as bottles,
        sum(iff(sku = '-1', bottles, 0)) as bottles_sku_inconnu
    from ventes
    group by distributor_id, sales_month
),

parts as (
    select
        distributor_id,
        sales_month,
        bottles,
        bottles_sku_inconnu,
        100 * bottles_sku_inconnu / nullif(bottles, 0) as part_exacte_pct
    from totaux_mois
),

-- règle : codes inconnus, au-delà du seuil (strictement supérieur) le pipeline échoue
controle as (
    select
        distributor_id,
        sales_month,
        bottles,
        bottles_sku_inconnu,
        part_exacte_pct,
        coalesce(part_exacte_pct > {{ var('seuil_sku_inconnu_pct') }}, false) as depasse_seuil
    from parts
),

final as (
    select
        distributor_id,
        sales_month,
        bottles,
        bottles_sku_inconnu,
        round(part_exacte_pct, 2)::number(9, 2) as part_sku_inconnu_pct,
        depasse_seuil,
        case
            when depasse_seuil
                then
                    distributor_id || ' ' || to_char(sales_month, 'YYYY-MM') || ' : '
                    || to_varchar(round(part_exacte_pct, 2), 'FM990.00')
                    || ' % des bouteilles en sku -1, au-delà du seuil de {{ var("seuil_sku_inconnu_pct") }} %'
        end as message
    from controle
)

select
    distributor_id,
    sales_month,
    bottles,
    bottles_sku_inconnu,
    part_sku_inconnu_pct,
    depasse_seuil,
    message
from final
