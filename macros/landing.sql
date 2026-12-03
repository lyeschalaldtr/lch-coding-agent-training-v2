{#
    Chargement des fichiers de data/landing/ (ADR 0004) : un stage interne `landing`
    dans le schéma de la cible, alimenté par PUT depuis les pre_hook des modèles bronze.
#}

{% macro landing_stage() -%}
    {{ target.database }}.{{ target.schema }}.landing
{%- endmacro %}

{% macro landing_file_format(name) -%}
    {{ target.database }}.{{ target.schema }}.ff_landing_{{ name }}
{%- endmacro %}

{#- Stage et formats de fichier, appelés par on-run-start. Le stage n'est jamais remplacé
    (il perdrait ses fichiers) ; les formats le sont, pour rester alignés sur ce code. -#}
{% macro create_landing_objects() %}
    {% if execute %}
        {% do run_query("create stage if not exists " ~ landing_stage()
            ~ " comment = 'Copie des fichiers de data/landing/ (ADR 0004)'") %}
        {#- Options communes : texte brut, aucune conversion. Le BOM est retiré, les guillemets CSV aussi. -#}
        {% set csv_options = "type = csv skip_header = 1 encoding = 'UTF8' skip_byte_order_mark = true"
            ~ " field_optionally_enclosed_by = '\"' empty_field_as_null = false null_if = ()"
            ~ " trim_space = false error_on_column_count_mismatch = true" %}
        {% do run_query("create or replace file format " ~ landing_file_format('csv_point_virgule')
            ~ " " ~ csv_options ~ " field_delimiter = ';'") %}
        {% do run_query("create or replace file format " ~ landing_file_format('csv_virgule')
            ~ " " ~ csv_options ~ " field_delimiter = ','") %}
        {% do run_query("create or replace file format " ~ landing_file_format('json')
            ~ " type = json strip_outer_array = false") %}
        {#- Une ligne physique = un enregistrement, en-tête compris : sert au rapprochement des comptes. -#}
        {% do run_query("create or replace file format " ~ landing_file_format('lignes')
            ~ " type = csv field_delimiter = none skip_header = 0 skip_blank_lines = true"
            ~ " encoding = 'UTF8' empty_field_as_null = false") %}
    {% endif %}
{% endmacro %}

{#- PUT des fichiers d'un dossier de landing vers le même dossier du stage.
    overwrite = true : recharger un fichier le remplace, sans doublon (ADR 0004). -#}
{% macro put_landing_files(folder, file_glob) -%}
    put 'file://data/landing/{{ folder }}/{{ file_glob }}' @{{ landing_stage() }}/{{ folder }}/
    overwrite = true auto_compress = false
{%- endmacro %}
