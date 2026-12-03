{#-
    Les périodes [valid_from, valid_to] d'une même clé ne se chevauchent pas (item #11).
    valid_to vide = période ouverte. Bornes incluses. Garantit qu'à toute date une clé a au plus
    une version valide (ADR 0008). Échec : deux versions d'une même clé valides à une même date.
-#}
{% test periodes_sans_chevauchement(model, cle, valid_from='valid_from', valid_to='valid_to') %}

with periodes as (
    select
        {{ cle }} as cle,
        {{ valid_from }} as debut,
        {{ valid_to }} as fin
    from {{ model }}
),

chevauchements as (
    select
        periode_a.cle,
        periode_a.debut as debut_a,
        periode_a.fin as fin_a,
        periode_b.debut as debut_b,
        periode_b.fin as fin_b
    from periodes as periode_a
    inner join periodes as periode_b
        on
            periode_a.cle = periode_b.cle
            and periode_a.debut < periode_b.debut
            and (periode_a.fin is null or periode_a.fin >= periode_b.debut)
),

final as (
    select
        cle,
        debut_a,
        fin_a,
        debut_b,
        fin_b
    from chevauchements
)

select
    cle,
    debut_a,
    fin_a,
    debut_b,
    fin_b
from final

{% endtest %}
