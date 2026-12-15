-- Création de la table client

CREATE DATABASE kari;
USE kari;

create table client (
    ref_carnet VARCHAR(10) PRIMARY KEY,
    nom VARCHAR(100) NOT NULL,
    prenom VARCHAR(100) NOT NULL, 
    telephone VARCHAR(20) NOT NULL,
    email VARCHAR(150), ville VARCHAR(100), 
    date_permis DATE,
    source VARCHAR(50),
    remarque TEXT
);
ALTER TABLE client
ADD CONSTRAINT uq_client_telephone UNIQUE (telephone);

-- creation de la table vehicule
CREATE TABLE vehicule ( 
    immatriculation VARCHAR(20) PRIMARY KEY, 
    marque VARCHAR(50) NOT NULL,
    modele VARCHAR(100) NOT NULL, 
    annee INT NOT NULL, 
    carburant VARCHAR(30) NOT NULL, 
    couleur VARCHAR(30), 
    prix_jour_centimes INT NOT NULL, 
    kilometrage INT NOT NULL,

    CONSTRAINT chk_prix_vehicule
    CHECK (prix_jour_centimes BETWEEN 20000 AND 80000)
);