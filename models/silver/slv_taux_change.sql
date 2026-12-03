-- Taux de change mensuels typés (1 EUR = x devise), une ligne par mois et par devise (#12).
with taux as (
    select
        month,
        currency,
        rate_per_eur
    from {{ ref('brz_reference__fx_monthly_rates') }}
),

taux_types as (
    select
        currency,
        to_date(month || '-01', 'YYYY-MM-DD') as rate_month,
        to_number(rate_per_eur, 18, 6) as rate_per_eur
    from taux
),

final as (
    select
        rate_month,
        currency,
        rate_per_eur
    from taux_types
)

select
    rate_month,
    currency,
    rate_per_eur
from final
