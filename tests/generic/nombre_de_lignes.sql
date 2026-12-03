{#-
    Le modèle a exactement `attendu` lignes (item #13 : 36 lignes dans file_reconciliation,
    18 mois × 2 distributeurs). Échec : une ligne avec le nombre réel, s'il diffère.
-#}
{% test nombre_de_lignes(model, attendu) %}

with comptage as (
    select count(*) as nb_lignes
    from {{ model }}
),

final as (
    select nb_lignes
    from comptage
    where nb_lignes != {{ attendu }}
)

select nb_lignes
from final

{% endtest %}
