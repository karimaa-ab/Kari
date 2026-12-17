-- Requête 1 : Véhicules disponibles aujourd'hui

SELECT v.immatriculation, v.marque,v.modele FROM vehicule v
LEFT JOIN reservation r
    ON v.immatriculation = r.immatriculation
    AND CURDATE() BETWEEN r.date_debut AND r.date_fin
    AND r.statut <> 'annulee'
WHERE r.ref IS NULL;

-- Requête 2 : réservations d'un client avec modèle et immatriculation

SELECT r.date_debut , r.date_fin , r.immatriculation , r.telephone_client, r.ref, v.modele FROM reservation r
JOIN vehicule v
    ON r.immatriculation = v.immatriculation
JOIN client c
    ON c.telephone = r.telephone_client  WHERE c.telephone = '0678901207';

-- Requête 3 : chiffre d'affaires par mois
SELECT MONTH(date_paiement), SUM(montant_centimes) FROM paiement 
GROUP BY MONTH(date_paiement);

-- Requête 4 :clients sans réservation avec LEFT JOIN
SELECT * FROM client c
LEFT JOIN reservation r
    ON c.telephone = r.telephone_client
WHERE r.telephone_client IS NULL;  

-- Requête 5 : véhicules dont le prix_jour dépasse la moyenne

SELECT * FROM vehicule
WHERE prix_jour_centimes > ( SELECT AVG(prix_jour_centimes) FROM vehicule );

-- Requête 6 :réservations par statut avec GROUP BY

SELECT statut ,COUNT(*) FROM reservation GROUP BY statut ;

-- Requête 7 : Clients ayant plus de 2 réservations avec HAVING
SELECT r.telephone_client, COUNT(*) AS nombre_reservations FROM reservation r
JOIN client c
    ON c.telephone = r.telephone_client  
GROUP BY r.telephone_client 
HAVING COUNT(*) > 2;        

-- Requête 8 : total encaissé par véhicule

SELECT v.immatriculation, v.modele, SUM(p.montant_centimes) FROM paiement p
JOIN reservation r 
    ON p.ref_reservation = r.ref
JOIN vehicule v
    ON r.immatriculation = v.immatriculation 
GROUP BY v.immatriculation, v.modele;

-- Requête 9 : entretiens prévus dans 30 jours 

SELECT * FROM entretien
WHERE date_prevue >= CURDATE() 
AND date_prevue <= DATE_ADD(CURDATE(), INTERVAL 30 DAY);

-- Requête 10 : top 3 des véhicules les plus loués avec LIMIT

SELECT v.immatriculation, v.modele, COUNT(r.ref) AS nombre_reservations FROM vehicule v
JOIN reservation r
    ON v.immatriculation = r.immatriculation
GROUP BY v.immatriculation, v.modele
ORDER BY nombre_reservations DESC
LIMIT 3;
