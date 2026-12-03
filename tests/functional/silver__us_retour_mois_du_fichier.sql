-- #9, #21 : US 2025-03 contient le retour (RET, 6 bouteilles) daté du 28/02/2025, rangé en
-- sales_month = 2025-03-01 (mois du fichier SELLOUT_03_2025.csv), en négatif. Ligne lue dans le CSV brut :
-- 02/28/2025,720112,AURORE RESERVE 12YR WHISKY 750ML,RET,6,"$197.52".
-- Échec : aucun retour du 28/02/2025 en 2025-03, ou un tel retour avec des bouteilles positives.
with retours as (
    select
        count(*) as nb,
        count_if(bottles >= 0) as nb_positifs,
        max(file_name) as fichier
    from {{ ref('slv_ventes_us') }}
    where
        sales_month = '2025-03-01'
        and sale_date = '2025-02-28'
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
        or fichier is distinct from 'SELLOUT_03_2025.csv'
)

select
    nb,
    nb_positifs,
    fichier
from final
