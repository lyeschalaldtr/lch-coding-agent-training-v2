{#-
    La colonne `column_name` doit être vide (NULL) sur toutes les lignes (item #10).
    Sert au seuil des codes inconnus : slv_controle_sku_inconnus ne remplit `message` que pour
    un mois au-delà du seuil. Échec : chaque ligne renseignée, avec son message
    (distributeur, mois, part), lisible dans la table d'échecs (store_failures).
-#}
{% test aucune_valeur(model, column_name) %}

with final as (
    select {{ column_name }} as valeur
    from {{ model }}
    where {{ column_name }} is not null
)

select valeur
from final

{% endtest %}
