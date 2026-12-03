-- #7 : l'en-tête FR précédé d'un BOM donne la colonne date_vente, sans caractère parasite.
-- Échec : une valeur commence par le BOM (U+FEFF), ou l'en-tête a été chargé comme une ligne.
with final as (
    select
        file_name,
        file_row_number,
        date_vente
    from {{ ref('brz_dist_fr__ventes') }}
    where
        startswith(date_vente, chr(65279))
        or lower(date_vente) like '%date_vente%'
)

select
    file_name,
    file_row_number,
    date_vente
from final
