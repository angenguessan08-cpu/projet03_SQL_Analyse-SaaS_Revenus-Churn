CREATE TABLE clients (
    id_client INT PRIMARY KEY,
    nom VARCHAR(255),
    email VARCHAR(255),
    date_inscription DATE,
    pays VARCHAR(50),
    plan VARCHAR(20),
    statut VARCHAR(20)
);

CREATE TABLE produits (
    id_produit INT PRIMARY KEY,
    nom VARCHAR(100),
    categorie VARCHAR(50),
    prix NUMERIC(10,2)
);

CREATE TABLE abonnements (
    id_abonnement INT PRIMARY KEY,
    id_client INT REFERENCES clients(id_client),
    date_debut DATE,
    date_fin DATE,
    plan VARCHAR(20),
    MRR NUMERIC(10,2)
);

CREATE TABLE transactions (
    id_transaction INT PRIMARY KEY,
    id_client INT REFERENCES clients(id_client),
    date DATE,
    montant NUMERIC(10, 2),
    type_paiement VARCHAR(50)
);