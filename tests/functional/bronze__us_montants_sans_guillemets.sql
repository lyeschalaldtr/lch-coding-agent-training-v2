-- #7 : un montant US "$1,234.56" est chargé '$1,234.56' : guillemets CSV retirés, rien d'autre.
-- Échec : un guillemet subsiste, ou aucun montant à séparateur de milliers n'a été chargé intact.
with anomalies as (
    select
        file_name,
        file_row_number,
        ext_price_usd
    from {{ ref('brz_dist_us__ventes') }}
    where contains(ext_price_usd, '"')
),

milliers as (
    select count(*) as nb
    from {{ ref('brz_dist_us__ventes') }}
    where regexp_like(ext_price_usd, '^-?[$][0-9]{1,3}(,[0-9]{3})+[.][0-9]{2}$')
),

final as (
    select
        file_name,
        file_row_number,
        ext_price_usd
    from anomalies
    union all
    select
        'aucun montant >= 1 000 intact' as file_name,
        null as file_row_number,
        null as ext_price_usd
    from milliers
    where nb = 0
)

select
    file_name,
    file_row_number,
    ext_price_usd
from final
