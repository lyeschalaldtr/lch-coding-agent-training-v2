{#-
    Règle « rapprochement » (README, #13, ADR 0010) : l'écart entre `calcule` et `declare`, rapporté au
    total déclaré, ne dépasse pas tolerance_rapprochement_pct %. Exactement le seuil reste dans la tolérance.
    Écrit sans division : |calculé - déclaré| * 100 <= seuil * |déclaré|. Conséquences : un déclaré nul
    n'est dans la tolérance qu'avec un calculé nul ; un déclaré absent (NULL) donne NULL.
    Utilisée par file_reconciliation et par le test fonctionnel gold__rapprochement_fichier_modifie.
-#}
{% macro dans_la_tolerance(calcule, declare) -%}
    (abs(({{ calcule }}) - ({{ declare }})) * 100 <= {{ var('tolerance_rapprochement_pct') }} * abs({{ declare }}))
{%- endmacro %}
