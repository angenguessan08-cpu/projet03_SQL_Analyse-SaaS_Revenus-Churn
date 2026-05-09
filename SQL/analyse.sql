SELECT *FROM clients
SELECT *FROM abonnements
SELECT *FROM produits
SELECT *FROM transactions

--QUESTIONS BUSINESS STRATÉGIQUES
-- Combien de clients actifs avons-nous ?
SELECT COUNT(*) 
FROM v_clients_actifs;

-- Quel est le revenu total généré depuis 2021 ?
SELECT SUM(montant) AS revenu_total
FROM transactions;

--Quel est le MRR moyen mensuel ?
SELECT ROUND(AVG(revenu_mensuel),2)
FROM v_mrr_mensuel;

-- Quel pays génère le plus de revenus ?
SELECT pays, SUM(revenu) AS revenu_total
FROM v_mrr_pays
GROUP BY pays
ORDER BY revenu_total DESC;


--Qui sont nos Top 5 clients ?
SELECT *
FROM v_top_clients
WHERE rang <= 5;

Qui sont les clients à risque ?

SELECT 
    c.id_client,
    c.nom,
    MAX(t.date) AS derniere_transaction
FROM clients c
LEFT JOIN transactions t ON c.id_client = t.id_client
GROUP BY c.id_client, c.nom
HAVING MAX(t.date) < CURRENT_DATE - INTERVAL '6 months';

--combien de churn par mois ?
SELECT *
FROM v_churn_mensuel;

--Taux de churn global
SELECT 
    COUNT(*) FILTER (WHERE statut = 'Churn') * 100.0 
    / ROUND(COUNT(*),2) AS taux_churn
FROM clients;

--Quel plan est le plus rentable par plan
SELECT c.plan,
       SUM(t.montant) AS revenu_total
FROM transactions t
JOIN clients c 
    ON t.id_client = c.id_client
GROUP BY c.plan
ORDER BY revenu_total DESC;

-- Cohorte : combien de clients par mois d’inscription ?
SELECT cohorte,
       COUNT(*) AS nb_clients
FROM v_cohorte_inscription
GROUP BY cohorte
ORDER BY cohorte;

--CA cumulé dans le temps
SELECT 
    DATE_TRUNC('month', date) AS mois,
    SUM(montant) AS revenu_mensuel,
    SUM(SUM(montant)) OVER (ORDER BY DATE_TRUNC('month', date)) AS revenu_cumule
FROM transactions
GROUP BY DATE_TRUNC('month', date)
ORDER BY mois;

--Croissance mensuelle %
WITH revenu_mensuel AS (
    SELECT 
        DATE_TRUNC('month', date) AS mois,
        SUM(montant) AS revenu
    FROM transactions
    GROUP BY DATE_TRUNC('month', date)
)
SELECT 
    mois,
    revenu,
    LAG(revenu) OVER (ORDER BY mois) AS revenu_precedent,
    ROUND(
        (revenu - LAG(revenu) OVER (ORDER BY mois)) 
        * 100.0 
        / LAG(revenu) OVER (ORDER BY mois),
    2) AS croissance_pct
FROM revenu_mensuel;

--ARPU (Average Revenue Per User)
SELECT 
    SUM(montant) / COUNT(DISTINCT id_client) AS ARPU
FROM transactions;

--Quel moyen de paiement est le plus utilisé ?

SELECT type_paiement,
       COUNT(*) AS nb_transactions
FROM transactions
GROUP BY type_paiement
ORDER BY nb_transactions DESC;

--Quelle cohorte performe le mieux ?
WITH cohorte_revenu AS (
    SELECT 
        DATE_TRUNC('month', c.date_inscription) AS cohorte,
        SUM(t.montant) AS revenu_total
    FROM clients c
    JOIN transactions t ON c.id_client = t.id_client
    GROUP BY DATE_TRUNC('month', c.date_inscription)
)
SELECT *
FROM cohorte_revenu
ORDER BY revenu_total DESC;

-- Extraction & KPIs
--Quel est le revenue mensuel reccurents total par mois et par pays depuis janvier 2021 ?

SELECT
    DATE_TRUNC('month', t.date) AS mois,
    c.pays,
    SUM(t.montant) AS mrr_total
FROM transactions t
JOIN clients c 
    ON t.id_client = c.id_client
WHERE t.date >= '2021-01-01'
GROUP BY DATE_TRUNC('month', t.date), c.pays
ORDER BY mois, c.pays;

--Quelle est la croissance du nombre de clients actifs par trimestre ?

WITH base AS (
    SELECT
        DATE_TRUNC('quarter', a.date_debut) AS trimestre,
        COUNT(DISTINCT a.id_client) AS clients_actifs
    FROM abonnements a
    GROUP BY 1
)
SELECT
    trimestre,
    clients_actifs,
    LAG(clients_actifs) OVER (ORDER BY trimestre) AS trimestre_precedent,
    ROUND(
        (clients_actifs - LAG(clients_actifs) OVER (ORDER BY trimestre))::numeric
        / LAG(clients_actifs) OVER (ORDER BY trimestre) * 100,
        2
    ) AS croissance_pct
FROM base
ORDER BY trimestre;

--Quel est le churn mensuel brut et net ?

WITH mrr_mensuel AS (
    SELECT
        DATE_TRUNC('month', date_debut) AS mois,
        SUM(mrr) AS mrr_total
    FROM abonnements
    GROUP BY 1
),
mrr_perdu AS (
    SELECT
        DATE_TRUNC('month', date_fin) AS mois,
        SUM(mrr) AS mrr_churn
    FROM abonnements
    GROUP BY 1
)
SELECT
    m.mois,
    m.mrr_total,
    COALESCE(p.mrr_churn,0) AS mrr_perdu,
    ROUND(
        COALESCE(p.mrr_churn,0)::numeric / m.mrr_total * 100,
        2
    ) AS churn_net_pct
FROM mrr_mensuel m
LEFT JOIN mrr_perdu p ON m.mois = p.mois
ORDER BY m.mois;


--Quel est le NRR par pays et plan sur 12 mois glissants ?
WITH base AS (
    SELECT
        DATE_TRUNC('month', a.date_debut) AS mois,
        c.pays,
        a.plan,
        SUM(a.mrr) AS mrr_total
    FROM abonnements a
    JOIN clients c ON a.id_client = c.id_client
    GROUP BY 1,2,3
)
SELECT
    mois,
    pays,
    plan,
    SUM(mrr_total) OVER (
        PARTITION BY pays, plan
        ORDER BY mois
        ROWS BETWEEN 11 PRECEDING AND CURRENT ROW
    ) AS mrr_12_mois
FROM base
ORDER BY pays, plan, mois;

--Quel est le revenu total généré par produit sur la période complète ?

SELECT
    nom,
    categorie,
    prix,
    RANK() OVER (ORDER BY prix DESC) AS rang_prix
FROM produits
ORDER BY prix DESC;

-- Segmentation & Ranking
-- Classement des clients par MRR décroissant.
SELECT
    c.id_client,
    c.nom,
    c.pays,
    SUM(a.mrr) AS total_mrr,
    RANK() OVER (ORDER BY SUM(a.mrr) DESC) AS rang
FROM abonnements a
JOIN clients c ON a.id_client = c.id_client
GROUP BY c.id_client, c.nom, c.pays
ORDER BY total_mrr DESC;

--Segmentation des clients par plan et pays.
SELECT
    pays,
    plan,
    COUNT(*) AS nombre_clients
FROM clients
GROUP BY pays, plan
ORDER BY pays, plan;

--Top 10 des produits les plus utilisés.

SELECT
    nom,
    categorie,
    prix
FROM produits
ORDER BY prix DESC
LIMIT 10;

--Top 5 des clients à haut risque de churn (basé sur inactivity).
SELECT
    c.id_client,
    c.nom,
    c.plan,
    MAX(t.date) AS derniere_transaction,
    CURRENT_DATE - MAX(t.date) AS jours_inactifs
FROM clients c
JOIN transactions t 
    ON c.id_client = t.id_client
GROUP BY c.id_client, c.nom, c.plan
HAVING CURRENT_DATE - MAX(t.date) > 90
ORDER BY jours_inactifs DESC
LIMIT 5;

--Segmenter les clients par ancienneté et plan.
SELECT
    c.id_client,
    c.nom,
    c.plan,
    c.pays,
    EXTRACT(YEAR FROM AGE(CURRENT_DATE, c.date_inscription)) AS anciennete_annees,
    CASE
        WHEN AGE(CURRENT_DATE, c.date_inscription) < INTERVAL '1 year'
            THEN 'Nouveau'
        WHEN AGE(CURRENT_DATE, c.date_inscription) < INTERVAL '2 years'
            THEN 'En croissance'
        ELSE 'Fidèle'
    END AS segment_anciennete
FROM clients c
ORDER BY anciennete_annees DESC;

-- Cohortes & Rétention 
-- Créer les cohortes d’inscription mensuelles et calculer le taux de rétention à 1, 3, 6 mois.

WITH retention AS (
    SELECT
        c.cohorte,
        a.mois_activite,
        COUNT(DISTINCT a.id_client) AS clients_actifs
    FROM v_cohortes c
    JOIN v_activite_mensuelle a 
        ON c.id_client = a.id_client
    GROUP BY 1,2
),
taille_cohorte AS (
    SELECT
        cohorte,
        COUNT(*) AS nb_clients
    FROM v_cohortes
    GROUP BY 1
)
SELECT
    r.cohorte,
    r.mois_activite,
    r.clients_actifs,
    t.nb_clients,
    ROUND(r.clients_actifs::numeric / t.nb_clients * 100,2) AS taux_retention_pct
FROM retention r
JOIN taille_cohorte t 
    ON r.cohorte = t.cohorte
ORDER BY r.cohorte, r.mois_activite;

 --Taux d’expansion / contraction par cohorte. 
WITH mrr_client AS (
    SELECT
        id_client,
        DATE_TRUNC('month', date_debut) AS mois,
        mrr,
        LAG(mrr) OVER (
            PARTITION BY id_client 
            ORDER BY DATE_TRUNC('month', date_debut)
        ) AS mrr_precedent
    FROM abonnements
)
SELECT
    DATE_TRUNC('month', c.date_inscription) AS cohorte,
    SUM(
        CASE 
            WHEN mrr > mrr_precedent THEN mrr - mrr_precedent
            ELSE 0
        END
    ) AS expansion,
    SUM(
        CASE 
            WHEN mrr < mrr_precedent THEN mrr_precedent - mrr
            ELSE 0
        END
    ) AS contraction
FROM mrr_client m
JOIN clients c ON m.id_client = c.id_client
GROUP BY 1
ORDER BY 1;

--Comparaison de rétention startup vs scale-up par trimestre.
 WITH segmentation AS (
    SELECT
        c.id_client,
        DATE_TRUNC('quarter', c.date_inscription) AS trimestre,
        CASE 
            WHEN SUM(a.mrr) < 1000000 THEN 'Startup'
            ELSE 'Scale-up'
        END AS segment
    FROM clients c
    JOIN abonnements a ON c.id_client = a.id_client
    GROUP BY c.id_client, trimestre
),
retention AS (
    SELECT
        segment,
        trimestre,
        COUNT(*) AS nb_clients
    FROM segmentation
    GROUP BY 1,2
)
SELECT *
FROM retention
ORDER BY trimestre, segment;

--Revenu par pays
SELECT
    c.pays,
    SUM(a.mrr) AS revenu_total
FROM abonnements a
JOIN clients c ON a.id_client = c.id_client
GROUP BY 1
ORDER BY revenu_total DESC;

--Revenu par plan
SELECT
    plan,
    SUM(mrr) AS revenu_total
FROM abonnements
GROUP BY 1
ORDER BY revenu_total DESC;

--Revenu par ancienneté
SELECT
    CASE
        WHEN AGE(CURRENT_DATE, date_inscription) < INTERVAL '1 year'
            THEN 'Nouveau'
        WHEN AGE(CURRENT_DATE, date_inscription) < INTERVAL '2 years'
            THEN 'Croissance'
        ELSE 'Fidèle'
    END AS segment,
    SUM(a.mrr) AS revenu_total
FROM clients c
JOIN abonnements a ON c.id_client = a.id_client
GROUP BY 1
ORDER BY revenu_total DESC;