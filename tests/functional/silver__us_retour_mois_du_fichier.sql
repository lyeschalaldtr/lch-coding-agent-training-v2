-- #9 : US 2025-02 contient le retour (RET) daté du 29/01/2025, rangé en sales_month = 2025-02-01
-- (mois du fichier SELLOUT_02_2025.csv), en négatif.
-- Échec : aucun retour du 29/01/2025 en 2025-02, ou un tel retour avec des bouteilles positives.
with retours as (
    select
        count(*) as nb,
        count_if(bottles >= 0) as nb_positifs,
        max(file_name) as fichier
    from {{ ref('slv_ventes_us') }}
    where
        sales_month = '2025-02-01'
        and sale_date = '2025-01-29'
),

final as (
    select
        nb,
        nb_positifs,
        fichier
    from retours
    where
        nb = 0
        or nb_positifs > 0
        or fichier is distinct from 'SELLOUT_02_2025.csv'
)

select
    nb,
    nb_positifs,
    fichier
from final
