-- #9, #21 : par mois, somme des bouteilles US = total déclaré dans le .ctl (doublons exacts gardés,
-- ADR 0006), et les 18 mois de 2025-01 à 2026-06 présents des deux côtés.
-- Seul écart connu, recompté sur le CSV brut : SELLOUT_09_2025.ctl déclare 2 321 bouteilles, les lignes du
-- fichier en somment 2 253 (retours en négatif). Cet écart est dans les données ; il relève du rapprochement
-- avec tolérance (G2, #13), qui marque le mois non fiable. Le test exige cet écart exact, et aucun autre.
-- Les montants ne sont pas comparés ici : le .ctl de 2025-05 déclare 115 610,63 USD quand les lignes
-- du fichier somment 115 034,01 (recompté sur le CSV brut) ; même raison.
-- Échec : un mois en écart de bouteilles autre que l'écart connu, l'écart connu absent ou différent,
-- un mois présent d'un seul côté, ou un nombre de mois différent de 18.
with calcule as (
    select
        sales_month,
        sum(bottles) as computed_bottles
    from {{ ref('slv_ventes_us') }}
    group by sales_month
),

totaux_declares as (
    select
        sales_month,
        declared_bottles
    from {{ ref('slv_totaux_declares_us') }}
),

ecarts as (
    select
        totaux_declares.declared_bottles,
        calcule.computed_bottles,
        coalesce(calcule.sales_month, totaux_declares.sales_month) as sales_month
    from calcule
    full outer join totaux_declares
        on calcule.sales_month = totaux_declares.sales_month
    where calcule.computed_bottles is distinct from totaux_declares.declared_bottles
),

-- écart connu des données brutes (SELLOUT_09_2025)
ecarts_connus as (
    select
        '2025-09-01'::date as sales_month,
        2321 as declared_bottles,
        2253 as computed_bottles
),

ecarts_inattendus as (
    select
        ecarts.declared_bottles,
        ecarts.computed_bottles,
        coalesce(ecarts.sales_month, ecarts_connus.sales_month) as sales_month
    from ecarts
    full outer join ecarts_connus
        on
            ecarts.sales_month = ecarts_connus.sales_month
            and ecarts.declared_bottles = ecarts_connus.declared_bottles
            and ecarts.computed_bottles = ecarts_connus.computed_bottles
    where ecarts.sales_month is null or ecarts_connus.sales_month is null
),

nb_mois as (
    select count(*) as nb
    from totaux_declares
),

final as (
    select
        sales_month,
        declared_bottles,
        computed_bottles
    from ecarts_inattendus
    union all
    select
        null as sales_month,
        null as declared_bottles,
        nb as computed_bottles
    from nb_mois
    where nb != 18
)

select
    sales_month,
    declared_bottles,
    computed_bottles
from final
