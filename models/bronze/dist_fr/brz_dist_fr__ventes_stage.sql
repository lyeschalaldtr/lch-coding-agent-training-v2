-- Lecture brute des ventes FR sur le stage : colonnes par position, tout en texte, BOM retiré.
-- Le pre_hook envoie les fichiers de data/landing/dist_fr/ sur le stage avant la lecture (ADR 0004).
{{ config(pre_hook = put_landing_files('dist_fr', 'ventes_*.csv')) }}

with fichiers as (
    select
        $1::varchar as date_vente,
        $2::varchar as code_produit,
        $3::varchar as libelle,
        $4::varchar as quantite,
        $5::varchar as prix_unitaire,
        $6::varchar as montant_ht,
        $7::varchar as client,
        metadata$filename as file_path,
        metadata$file_row_number as file_row_number,
        metadata$file_last_modified as file_last_modified
    from @{{ source('dist_fr', 'landing') }}/dist_fr/ (
        file_format => '{{ landing_file_format("csv_point_virgule") }}',
        pattern => '.*ventes_[0-9]{4}-[0-9]{2}_v[0-9]+[.]csv'
    )
),

final as (
    select
        date_vente,
        code_produit,
        libelle,
        quantite,
        prix_unitaire,
        montant_ht,
        client,
        file_path,
        file_row_number,
        file_last_modified,
        current_timestamp() as loaded_at
    from fichiers
)

select
    date_vente,
    code_produit,
    libelle,
    quantite,
    prix_unitaire,
    montant_ht,
    client,
    file_path,
    file_row_number,
    file_last_modified,
    loaded_at
from final
