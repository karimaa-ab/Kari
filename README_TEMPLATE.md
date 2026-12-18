# Kraya — Base de données de location de voitures

> Brief 12 · Sprint 4 · *karima abouhafsse* · 17/12/2026

## 1. Présentation

Kraya est une agence de location de voitures qui souhaite organiser et gérer ses données de manière structurée.  Cette base de données permet de gérer les clients, les véhicules, les réservations, les paiements et les entretiens.  Ce dépôt contient le schéma SQL, les données de test et les requêtes métier permettant d'exploiter ces informations.

## 2. Installation

**SGBD choisi :** MySQL*

La base de données utilisée est `kari`.

Pour installer le projet, exécuter les scripts dans l'ordre suivant :

```bash
mysql -u root -p < schema.sql
mysql -u root -p kari < seed.sql
mysql -u root -p kari < queries.sql
```

## 3. Modélisation

### Entités et attributs

| Entité | Attributs principaux | Clé primaire |
|---|---|---|
| client | ref_carnet, nom, prenom, telephone, email, ville, date_permis, source, remarque | ref_carnet |
| vehicule | immatriculation, marque, modele, annee, carburant, couleur, prix_jour_centimes, kilometrage | immatriculation |
| reservation | ref, telephone_client, immatriculation, date_debut, date_fin, prix_jour_centimes, caution_centimes, statut, date_creation, note | ref |
| paiement | ref, ref_reservation, date_paiement, montant_centimes, mode | ref |
| entretien | ref, immatriculation, type, date_prevue, date_realisee, cout_centimes, detail | ref |

### Relations et cardinalités

| Relation | Cardinalité | Clé étrangère |
|---|---|---|
| client → réservation | 1:N | reservation.telephone_client |
| véhicule → réservation | 1:N | reservation.immatriculation |
| réservation → paiement | 1:N | paiement.ref_reservation |
| véhicule → entretien | 1:N | entretien.immatriculation |

### ERD

![ERD](erd-screenshot/erd.png)

La table `reservation` joue le rôle d'entité associative entre `client` et `vehicule`. Elle permet de représenter les locations effectuées par les clients et de conserver les informations propres à chaque réservation.

## 4. Choix de modélisation

1. **Choix :** Utilisation du numéro de téléphone comme clé étrangère dans la table `reservation`.  
   **Pourquoi :** Cela permet de relier chaque réservation au client correspondant grâce à son numéro de téléphone, qui est unique dans la table `client`.

2. **Choix :** Stockage des montants en centimes avec le type `INT`.  
   **Pourquoi :** Cela évite les problèmes de précision liés aux nombres décimaux lors des calculs financiers.

3. **Choix :** Séparation des paiements dans une table indépendante `paiement`.  
   **Pourquoi :** Une réservation peut être réglée en plusieurs paiements. Cette structure permet donc de conserver chaque transaction séparément.

4. **Choix :** Séparation des entretiens dans une table indépendante `entretien`.  
   **Pourquoi :** Un véhicule peut avoir plusieurs entretiens. Cette table permet de suivre les entretiens prévus et réalisés.

## 5. Contraintes d'intégrité

| Table | Contrainte | Type | Règle de gestion |
|---|---|---|---|
| client | ref_carnet | PK | Chaque client possède un identifiant unique. |
| client | telephone | UNIQUE, NOT NULL | Le numéro de téléphone doit être unique et renseigné. |
| vehicule | immatriculation | PK | Chaque véhicule possède une immatriculation unique. |
| vehicule | prix_jour_centimes | CHECK | Le prix journalier doit être compris entre 20 000 et 80 000 centimes. |
| reservation | ref | PK | Chaque réservation possède une référence unique. |
| reservation | telephone_client | FK | Chaque réservation doit être liée à un client existant. |
| reservation | immatriculation | FK | Chaque réservation doit être liée à un véhicule existant. |
| reservation | date_fin | CHECK | La date de fin doit être supérieure à la date de début. |
| reservation | statut | CHECK | Le statut doit appartenir aux valeurs autorisées. |
| reservation | telephone_client, date_debut | UNIQUE | Un client ne peut pas avoir deux réservations avec la même date de début. |
| paiement | ref_reservation | FK | Chaque paiement doit être lié à une réservation existante. |
| paiement | montant_centimes | CHECK | Le montant du paiement doit être positif. |
| entretien | immatriculation | FK | Chaque entretien doit être lié à un véhicule existant. |
| entretien | cout_centimes | CHECK | Le coût de l'entretien doit être positif ou égal à zéro. |

**Suppression d'un véhicule référencé :**

La suppression est refusée (`ON DELETE RESTRICT`) lorsqu'un véhicule est référencé dans une réservation. Cela permet de préserver l'historique des réservations et d'éviter la perte de données liées à ce véhicule.

## 6. Nettoyage des données brutes

| Fichier | Anomalie repérée | Décision | Justification |
|---|---|---|---|
| clients | Doublon C03b | Écartée | Éviter la duplication d'un client. |
| clients | Client C10 sans réservation | Conservée | Un client peut exister sans avoir encore effectué de réservation. |
| vehicules | Aucune anomalie bloquante | Conservées | Les 6 véhicules ont été retenus. |
| reservations | Doublon R023 | Écartée | Éviter une réservation dupliquée. |
| reservations | Chevauchement R024 | Écartée / à vérifier | Le chevauchement nécessite une vérification avant validation. |
| reservations | Dates incohérentes R025 | Écartée | La date de fin est antérieure à la date de début. |
| paiements | Montant incorrect P018 | Corrigée | Conversion de 400 DH en 40 000 centimes. |
| paiements | Paiement anticipé P017 | Conservée | Un paiement peut être effectué avant le début de la location. |
| paiements | Plusieurs paiements pour R012 | Conservés | Une réservation peut être réglée en plusieurs paiements. |
| entretiens | E06 à E09 sans date de réalisation | Conservés | La date de réalisation est enregistrée avec `NULL`. |
| entretiens | Ligne E10 concernant une assurance | Écartée | Cette ligne ne correspond pas à un entretien du véhicule. |

## 7. Jeu d'essai

| Table | Nombre de lignes |
|---|---:|
| client | 10 |
| vehicule | 6 |
| reservation | 22 |
| paiement | 18 |
| entretien | 9 |
| **Total** | **65** |

**Tests d'erreur provoqués :**

- Insertion d'une immatriculation en double → erreur MySQL `1062 Duplicate entry`, confirmant le fonctionnement de la clé primaire.
- Suppression d'un véhicule référencé → *résultat et capture à ajouter après le test.*

## 8. Requêtes métier

| N° | Question métier | Notions SQL utilisées |
|---|---|---|
| 1 | Véhicules disponibles aujourd'hui | LEFT JOIN, WHERE, CURDATE(), BETWEEN |
| 2 | Réservations d'un client (modèle, immatriculation) | JOIN, WHERE |
| 3 | Chiffre d'affaires par mois | SUM(), MONTH(), GROUP BY |
| 4 | Clients sans réservation | LEFT JOIN, IS NULL |
| 5 | Véhicules au-dessus du prix moyen | AVG(), sous-requête |
| 6 | Réservations par statut | COUNT(), GROUP BY |
| 7 | Clients avec plus de 2 réservations | JOIN, GROUP BY, HAVING |
| 8 | Total encaissé par véhicule | JOIN, SUM(), GROUP BY |
| 9 | Entretiens prévus dans 30 jours | CURDATE(), DATE_ADD(), WHERE |
| 10 | Top 3 des véhicules les plus loués | JOIN, COUNT(), GROUP BY, ORDER BY, LIMIT |

## 9. Difficultés rencontrées

*Problème : Le temps limité ne m'a pas permis d'approfondir suffisamment la compréhension de chaque requête SQL et du rôle de toutes les notions utilisées.

Recherche effectuée : Consultation de la documentation MySQL et recherche d'explications sur les différentes clauses SQL, notamment JOIN, GROUP BY, HAVING, les fonctions d'agrégation et les sous-requêtes.

Solution : Réalisation et exécution progressive des requêtes sur la base de données, avec analyse des résultats obtenus afin de mieux comprendre le fonctionnement de chaque instruction..*

## 10. Captures

Les captures d'écran suivantes seront ajoutées :

- Diagramme ERD.
- Résultats des requêtes métier.
- Message d'erreur lors de l'insertion d'une immatriculation en double.
- Résultat du test de suppression d'un véhicule référencé.
- Création des cinq tables : client, vehicule, 