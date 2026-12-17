-- Requête 1 : Véhicules disponibles aujourd'hui

SELECT v.immatriculation, v.marque,v.modele FROM vehicule v
LEFT JOIN reservation r
    ON v.immatriculation = r.immatriculation
    AND CURDATE() BETWEEN r.date_debut AND r.date_fin
    AND r.statut <> 'annulee'
WHERE r.ref IS NULL;

