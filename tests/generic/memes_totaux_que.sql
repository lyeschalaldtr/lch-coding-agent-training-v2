{#-
    Aucune ligne perdue ni ajoutée (item #10) : par groupe `group_by`, le nombre de lignes et la
    somme de `column_name` du modèle sont égaux à ceux de l'union des modèles amont `modeles`.
    Échec : un groupe dont le compte ou le total diffère, ou présent d'un seul côté.
-#}
{% test memes_totaux_que(model, column_name, group_by, modeles) %}

with amont as (
    {% for modele in modeles %}
        select
            {{ group_by | join(', ') }},
            {{ column_name }} as valeur
        from {{ ref(modele) }}
        {% if not loop.last %}union all{% endif %}
    {% endfor %}
),

totaux_amont as (
    select
        {{ group_by | join(', ') }},
        count(*) as lignes,
        sum(valeur) as total
    from amont
    group by {{ group_by | join(', ') }}
),

totaux_modele as (
    select
        {{ group_by | join(', ') }},
        count(*) as lignes,
        sum({{ column_name }}) as total
    from {{ model }}
    group by {{ group_by | join(', ') }}
),

final as (
    select
        {% for colonne in group_by %}
            coalesce(totaux_amont.{{ colonne }}, totaux_modele.{{ colonne }}) as {{ colonne }},
        {% endfor %}
        totaux_amont.lignes as lignes_amont,
        totaux_modele.lignes as lignes_modele,
        totaux_amont.total as total_amont,
        totaux_modele.total as total_modele
    from totaux_amont
    full outer join totaux_modele
        on
        {% for colonne in group_by %}
            totaux_amont.{{ colonne }} = totaux_modele.{{ colonne }}
            {% if not loop.last %}and{% endif %}
        {% endfor %}
    where
        totaux_amont.lignes is distinct from totaux_modele.lignes
        or totaux_amont.total is distinct from totaux_modele.total
)

select
    {{ group_by | join(', ') }},
    lignes_amont,
    lignes_modele,
    total_amont,
    total_modele
from final

{% endtest %}
