-- #7 : la ligne TOTAL;;;2701;;72 452,30; de ventes_2025-01_v1.csv est chargée telle quelle, en texte,
-- et chaque fichier FR garde exactement une ligne TOTAL, en dernière position.
with totaux as (
    select
        file_name,
        count_if(date_vente = 'TOTAL') as nb_total,
        max(iff(date_vente = 'TOTAL', file_row_number, null)) as rang_total,
        max(file_row_number) as rang_max,
        max(iff(date_vente = 'TOTAL', quantite || ';' || montant_ht, null)) as valeurs_total
    from {{ ref('brz_dist_fr__ventes') }}
    group by file_name
),

final as (
    select
        file_name,
        nb_total,
        rang_total,
        rang_max,
        valeurs_total
    from totaux
    where
        nb_total != 1
        or rang_total != rang_max
        or (file_name = 'ventes_2025-01_v1.csv' and valeurs_total != '2701;72 452,30')
)

select
    file_name,
    nb_total,
    rang_total,
    rang_max,
    valeurs_total
from final
