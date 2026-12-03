-- Taux de change mensuels typés (1 EUR = x devise), une ligne par mois et par devise (#12).
-- Squelette : le modèle est écrit après ses tests unitaires.
select
    null::date as rate_month,
    null::varchar as currency,
    null::number(18, 6) as rate_per_eur
where false
