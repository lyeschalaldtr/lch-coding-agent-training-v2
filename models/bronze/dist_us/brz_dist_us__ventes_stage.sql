-- Lecture brute des ventes US sur le stage : colonnes par position, tout en texte, guillemets CSV retirés.
-- Le pre_hook envoie les fichiers de data/landing/dist_us/ sur le stage avant la lecture (ADR 0004).
{{ config(pre_hook = put_landing_files('dist_us', 'SELLOUT_*.csv')) }}

with fichiers as (
    select
        $1::varchar as txn_date,
        $2::varchar as item_number,
        $3::varchar as item_description,
        $4::varchar as txn_type,
        $5::varchar as qty,
        $6::varchar as ext_price_usd,
        metadata$filename as file_path,
        metadata$file_row_number as file_row_number,
        metadata$file_last_modified as file_last_modified
    from @{{ source('dist_us', 'landing') }}/dist_us/ (
        file_format => '{{ landing_file_format("csv_virgule") }}',
        pattern => '.*SELLOUT_[0-9]{2}_[0-9]{4}[.]csv'
    )
),

final as (
    select
        txn_date,
        item_number,
        item_description,
        txn_type,
        qty,
        ext_price_usd,
        file_path,
        file_row_number,
        file_last_modified,
        current_timestamp() as loaded_at
    from fichiers
)

select
    txn_date,
    item_number,
    item_description,
    txn_type,
    qty,
    ext_price_usd,
    file_path,
    file_row_number,
    file_last_modified,
    loaded_at
from final
