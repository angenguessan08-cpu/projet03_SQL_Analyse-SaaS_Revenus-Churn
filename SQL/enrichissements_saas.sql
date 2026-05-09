--View Clients Actifs
CREATE VIEW v_clients_actifs AS
SELECT *
FROM clients
WHERE statut = 'Actif';

--View MRR Mensuel
CREATE VIEW v_mrr_mensuel AS
SELECT 
    DATE_TRUNC('month', date) AS mois,
    SUM(montant) AS revenu_mensuel
FROM transactions
GROUP BY DATE_TRUNC('month', date)
ORDER BY mois;

--View MRR par Pays
CREATE VIEW v_mrr_pays AS
SELECT 
    c.pays,
    DATE_TRUNC('month', t.date) AS mois,
    SUM(t.montant) AS revenu
FROM transactions t
JOIN clients c 
    ON t.id_client = c.id_client
GROUP BY c.pays, DATE_TRUNC('month', t.date);

--View Churn Mensuel
CREATE VIEW v_churn_mensuel AS
SELECT 
    DATE_TRUNC('month', date_fin) AS mois_churn,
    COUNT(*) AS nb_churn
FROM abonnements
WHERE date_fin < '2026-02-22'
GROUP BY DATE_TRUNC('month', date_fin)
ORDER BY mois_churn;

--View Cohorte d’Inscription
CREATE VIEW v_cohorte_inscription AS
SELECT
    id_client,
    DATE_TRUNC('month', date_inscription) AS cohorte
FROM clients;

--View Ranking Clients (Top Revenue)
CREATE VIEW v_top_clients AS
SELECT 
    c.id_client,
    c.nom,
    SUM(t.montant) AS revenu_total,
    RANK() OVER (ORDER BY SUM(t.montant) DESC) AS rang
FROM transactions t
JOIN clients c 
    ON t.id_client = c.id_client
GROUP BY c.id_client, c.nom;

-- Cohorte
CREATE OR REPLACE VIEW v_cohortes AS
SELECT
    id_client,
    DATE_TRUNC('month', date_inscription) AS cohorte
FROM clients;

--Activité mensuelle des clients
CREATE OR REPLACE VIEW v_activite_mensuelle AS
SELECT
    a.id_client,
    DATE_TRUNC('month', a.date_debut) AS mois_activite
FROM abonnements a;
