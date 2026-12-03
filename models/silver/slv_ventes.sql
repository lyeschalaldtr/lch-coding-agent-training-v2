-- Ventes FR, US et MX consolidées : une ligne par ligne de vente, avec le SKU Maison Aurore valide à la date de vente.
-- Mêmes colonnes que slv_ventes_fr, slv_ventes_us et slv_ventes_mx, plus sku (#10, #23).
with ventes_fr as (
    select
        distributor_id,
        sales_month,
        file_name,
        file_version,
        file_row_number,
        sale_date,
        distributor_product_code,
        bottles,
        net_amount_local,
        currency
    from {{ ref('slv_ventes_fr') }}
),

ventes_us as (
    select
        distributor_id,
        sales_month,
        file_name,
        file_version,
        file_row_number,
        sale_date,
        distributor_product_code,
        bottles,
        net_amount_local,
        currency
    from {{ ref('slv_ventes_us') }}
),

ventes_mx as (
    select
        distributor_id,
        sales_month,
        file_name,
        file_version,
        file_row_number,
        sale_date,
        distributor_product_code,
        bottles,
        net_amount_local,
        currency
    from {{ ref('slv_ventes_mx') }}
),

correspondance as (
    select
        distributor_id,
        distributor_product_code,
        sku,
        valid_from,
        valid_to
    from {{ ref('brz_reference__distributor_sku_mapping') }}
),

ventes as (
    select
        distributor_id,
        sales_month,
        file_name,
        file_version,
        file_row_number,
        sale_date,
        distributor_product_code,
        bottles,
        net_amount_local,
        currency
    from ventes_fr
    union all
    select
        distributor_id,
        sales_month,
        file_name,
        file_version,
        file_row_number,
        sale_date,
        distributor_product_code,
        bottles,
        net_amount_local,
        currency
    from ventes_us
    union all
    select
        distributor_id,
        sales_month,
        file_name,
        file_version,
        file_row_number,
        sale_date,
        distributor_product_code,
        bottles,
        net_amount_local,
        currency
    from ventes_mx
),

correspondance_typee as (
    select
        distributor_id,
        distributor_product_code,
        sku,
        to_date(valid_from, 'YYYY-MM-DD') as valid_from,
        -- valid_to vide = toujours valide
        to_date(nullif(valid_to, ''), 'YYYY-MM-DD') as valid_to
    from correspondance
),

-- règle : correspondance datée, une vente prend le SKU valide à sa date de vente (bornes incluses)
-- règle : codes inconnus, une vente sans SKU valide à sa date est gardée avec sku = '-1'
ventes_avec_sku as (
    select
        ventes.distributor_id,
        ventes.sales_month,
        ventes.file_name,
        ventes.file_version,
        ventes.file_row_number,
        ventes.sale_date,
        ventes.distributor_product_code,
        ventes.bottles,
        ventes.net_amount_local,
        ventes.currency,
        coalesce(correspondance_typee.sku, '-1') as sku
    from ventes
    left join correspondance_typee
        on
            ventes.distributor_id = correspondance_typee.distributor_id
            and ventes.distributor_product_code = correspondance_typee.distributor_product_code
            and ventes.sale_date >= correspondance_typee.valid_from
            and (correspondance_typee.valid_to is null or ventes.sale_date <= correspondance_typee.valid_to)
),

final as (
    select
        distributor_id,
        sales_month,
        file_name,
        file_version,
        file_row_number,
        sale_date,
        distributor_product_code,
        sku,
        bottles,
        net_amount_local,
        currency
    from ventes_avec_sku
)

select
    distributor_id,
    sales_month,
    file_name,
    file_version,
    file_row_number,
    sale_date,
    distributor_product_code,
    sku,
    bottles,
    net_amount_local,
    currency
from final
