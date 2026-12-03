{#-
    Une seule valeur distincte de `column_name` par groupe `group_by` (item #8).
    Sert par exemple à vérifier qu'un seul fichier (une seule version) est retenu
    par distributeur et par mois (ADR 0005). Échec : un groupe qui a plusieurs valeurs.
-#}
{% test une_valeur_par_groupe(model, column_name, group_by) %}

with groupes as (
    select
        {{ group_by | join(', ') }},
        count(distinct {{ column_name }}) as nb_valeurs
    from {{ model }}
    group by {{ group_by | join(', ') }}
),

final as (
    select
        {{ group_by | join(', ') }},
        nb_valeurs
    from groupes
    where nb_valeurs > 1
)

select
    {{ group_by | join(', ') }},
    nb_valeurs
from final

{% endtest %}
