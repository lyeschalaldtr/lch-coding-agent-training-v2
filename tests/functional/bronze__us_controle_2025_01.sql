-- #7 : SELLOUT_01_2025.ctl = {"bottles": 3086, "amount": 92956.85} donne une ligne bronze :
-- bottles = '3086', amount = '92956.85', file_month = '2025-01'.
with controle as (
    select
        count(*) as nb,
        max(bottles) as bottles,
        max(amount) as amount,
        max(file_month) as file_month
    from {{ ref('brz_dist_us__controles') }}
    where file_name = 'SELLOUT_01_2025.ctl'
),

final as (
    select
        nb,
        bottles,
        amount,
        file_month
    from controle
    where
        nb != 1
        or bottles is distinct from '3086'
        or amount is distinct from '92956.85'
        or file_month is distinct from '2025-01'
)

select
    nb,
    bottles,
    amount,
    file_month
from final
