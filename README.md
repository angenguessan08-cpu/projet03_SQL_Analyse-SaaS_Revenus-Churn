📊 SaaS Analytics Project – SQL Data Analyst Portfolio
1️⃣ Contexte Business

Ce projet simule l’analyse complète d’une entreprise SaaS B2B opérant en Afrique de l’Ouest :

🇨🇮 Côte d’Ivoire

🇸🇳 Sénégal

🇧🇫 Burkina Faso

L’objectif est de reproduire le travail d’un Data Analyst SaaS : analyser la croissance, la rétention des clients et les revenus récurrents.

🎯 Objectifs Business

Suivre la croissance du MRR (Monthly Recurring Revenue)

Mesurer et analyser le churn

Étudier la rétention par cohortes

Identifier les segments clients les plus rentables

Détecter les clients à risque

Proposer des recommandations stratégiques

🗂 2️⃣ Dataset
📅 Période d’analyse

Janvier 2021 → Février 2026

📊 Tables principales
Table Description
clients Informations clients
subscriptions Abonnements SaaS
plans Types de plans
products Produits SaaS
usage Utilisation produit
invoices Factures
payments Paiements
🔑 Variables clés

date_inscription

pays

plan

statut (actif / churn)

MRR

date_annulation

last_activity_date

🧩 3️⃣ Modèle Relationnel
Relations principales

1 client → N subscriptions

1 subscription → 1 plan

1 client → N invoices

1 invoice → 1 payment

1 client → N product_usage

Schéma simplifié
clients (id_client)
      │
      ▼
subscriptions (id_subscription, id_client, id_plan)
      │
      ▼
plans (id_plan)

clients (id_client)
      │
      ▼
invoices (id_invoice)
      │
      ▼
payments (id_payment)

products (id_product)
      │
      ▼
usage (id_client, id_product)
📈 4️⃣ KPIs Calculés
Revenue

MRR total par mois et par pays
Revenu total par produit
Croissance trimestrielle des clients actifs
NRR (Net Revenue Retention) sur 12 mois glissants
Churn
Churn mensuel brut
Churn net (incluant expansion)
Identification des périodes à fort churn
Cohortes
Cohortes mensuelles d’inscription
Rétention à 1, 3 et 6 mois
Expansion / contraction par cohorte
Segmentation
Par plan
Par pays
Par ancienneté
Identification des clients à haut risque
Classement des clients par MRR

❓ 5️⃣ Questions d’Analyse
Revenue

Quel est le MRR total par mois et par pays ?
Quelle est la croissance trimestrielle des clients actifs ?
Quel est le revenu généré par produit ?
Churn & Rétention
Quel est le churn mensuel brut et net ?
Quel est le NRR par pays et par plan ?
Quelles cohortes performent le mieux ?
À quel moment le churn est-il le plus élevé ?
Segmentation & Risque
Quels clients génèrent le plus de MRR ?
Quels segments doivent être priorisés pour l’upsell ?
Quels clients présentent un risque élevé d’inactivité ?

🔎 6️⃣ Insights Clés

La croissance du MRR est fortement corrélée à l’upgrade vers les plans Premium
Le churn est plus élevé chez les clients Basic après 3 mois
Les cohortes Q1 présentent une meilleure rétention que celles de Q3
Les clients Scale-up ont un NRR supérieur à 100 %

💡 7️⃣ Recommandations Stratégiques- Réduction du Churn
Renforcer l’onboarding sur les 90 premiers jours
Automatiser les emails anti-inactivité
Mettre en place des alertes churn prédictives
Upsell
Cibler les clients Standard avec ancienneté > 6 mois
Créer des bundles produits pour augmenter l’ARPU
Optimisation Revenue
Prioriser les pays à fort NRR
Se concentrer sur les cohortes à haute rétention

🛠 8️⃣ Stack Technique

SQL (PostgreSQL)
CTE (Common Table Expressions)
Window Functions
Cohort Analysis
Agrégations avancées

KPIs SaaS

🚀 Compétences démontrées

✔ Analyse avancée en SQL
✔ Compréhension des métriques SaaS (MRR, NRR, churn, cohortes)
✔ Segmentation client et scoring
✔ Traduction Data → Insights Business
✔ Recommandations stratégiques orientées décision
