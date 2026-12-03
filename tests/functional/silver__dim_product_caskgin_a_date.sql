-- #11, dimension produit SCD2 : AUR-CASKGIN-70 demandé à une date donne une seule version, la bonne.
-- 2025-09-15 -> whisky ; 2025-10-01 -> gin. Échec : aucune version, plusieurs versions, ou une autre catégorie.
with dates_demandees as (
    select
        column1::date as date_demandee,
        column2::varchar as categorie_attendue
    from values ('2025-09-15', 'whisky'), ('2025-10-01', 'gin')
),

versions_a_date as (
    select
        dates_demandees.date_demandee,
        dates_demandees.categorie_attendue,
        count(dim_product.sku) as versions,
        listagg(dim_product.category, ',') as categories
    from dates_demandees
    left join {{ ref('dim_product') }} as dim_product
        on
            dim_product.sku = 'AUR-CASKGIN-70'
            and dates_demandees.date_demandee >= dim_product.valid_from
            and (dim_product.valid_to is null or dates_demandees.date_demandee <= dim_product.valid_to)
    group by dates_demandees.date_demandee, dates_demandees.categorie_attendue
),

final as (
    select
        date_demandee,
        categorie_attendue,
        versions,
        categories
    from versions_a_date
    where versions <> 1 or categories is distinct from categorie_attendue
)

select
    date_demandee,
    categorie_attendue,
    versions,
    categories
from final
