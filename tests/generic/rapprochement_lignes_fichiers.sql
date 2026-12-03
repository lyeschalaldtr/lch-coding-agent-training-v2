{#-
    Rapprochement par fichier (ADR 0004, item #7) : nombre de lignes du modèle
    = nombre de lignes physiques du fichier sur le stage, moins l'en-tête.
    Les fichiers sont relus ligne à ligne (format `lignes`), indépendamment du format
    utilisé par le modèle. Échec : un fichier dont les comptes diffèrent, ou présent d'un
    seul côté (fichier ignoré par le modèle, ou ligne sans fichier).
-#}
{% test rapprochement_lignes_fichiers(model, folder, pattern, header_lines=1) %}

with fichiers as (
    select
        metadata$filename as file_path,
        count(*) - {{ header_lines }} as lignes_attendues
    from @{{ landing_stage() }}/{{ folder }}/ (
        file_format => '{{ landing_file_format("lignes") }}',
        pattern => '{{ pattern }}'
    )
    group by metadata$filename
),

modele as (
    select
        file_path,
        count(*) as lignes_chargees
    from {{ model }}
    group by file_path
),

final as (
    select
        coalesce(fichiers.file_path, modele.file_path) as file_path,
        fichiers.lignes_attendues,
        modele.lignes_chargees
    from fichiers
    full outer join modele
        on fichiers.file_path = modele.file_path
    where fichiers.lignes_attendues is distinct from modele.lignes_chargees
)

select
    file_path,
    lignes_attendues,
    lignes_chargees
from final

{% endtest %}
