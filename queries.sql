-- Contenu :
-- 1) Requêtes simples
-- 2) JOIN
-- 3) Agrégations
-- 4) Sous-requêtes
-- 5) Vue
-- 6) Fonction
-- 7) Triggers
-- ============================================================


-- 1) REQUÊTES SIMPLES
-- Q1 : Lister tous les véhicules
SELECT id_vehicule, immatriculation, marque, modele, statut
FROM vehicule
ORDER BY id_vehicule;

-- Q2 : Lister les véhicules disponibles
SELECT id_vehicule, immatriculation, marque, modele, statut
FROM vehicule
WHERE LOWER(statut) LIKE 'dispon%'
ORDER BY marque, modele;


-- 2) AGRÉGATIONS
-- Q3 : Nombre de véhicules par statut
SELECT statut, COUNT(*) AS nombre_vehicules
FROM vehicule
GROUP BY statut
ORDER BY nombre_vehicules DESC;

-- Q4 : Autonomie moyenne par marque
SELECT marque,
       ROUND(AVG(autonomie_km)::numeric, 1) AS autonomie_moyenne_km
FROM vehicule
WHERE autonomie_km IS NOT NULL
GROUP BY marque
ORDER BY autonomie_moyenne_km DESC;


-- 3) JOIN ENTRE TABLES
-- Q5 : Réservations avec informations utilisateur et véhicule
SELECT
  r.id_reservation,
  r.date_debut,
  r.date_fin_prevu,
  u.nom,
  u.prenom,
  u.email,
  v.immatriculation,
  v.marque,
  v.modele
FROM reservation r
JOIN utilisateurs u ON u.id_utilisateurs = r.id_utilisateurs
JOIN vehicule v ON v.id_vehicule = r.id_vehicule
ORDER BY r.date_debut DESC;

-- Q6 : Nombre de réservations par utilisateur
SELECT
  u.id_utilisateurs,
  u.nom,
  u.prenom,
  COUNT(r.id_reservation) AS nombre_reservations
FROM utilisateurs u
LEFT JOIN reservation r ON r.id_utilisateurs = u.id_utilisateurs
GROUP BY u.id_utilisateurs, u.nom, u.prenom
ORDER BY nombre_reservations DESC;


-- 4) SOUS-REQUÊTES
-- Q7 : Véhicules n’ayant jamais été réservés
SELECT id_vehicule, immatriculation, marque, modele
FROM vehicule
WHERE id_vehicule NOT IN (
  SELECT DISTINCT id_vehicule
  FROM reservation
)
ORDER BY id_vehicule;

-- Q8 : Réservations sans paiement
SELECT
  r.id_reservation,
  r.date_debut,
  u.email,
  v.immatriculation
FROM reservation r
JOIN utilisateurs u ON u.id_utilisateurs = r.id_utilisateurs
JOIN vehicule v ON v.id_vehicule = r.id_vehicule
LEFT JOIN paiement p ON p.id_reservation = r.id_reservation
WHERE p.id_paiement IS NULL;


-- 5) ANALYSE DES PAIEMENTS
-- Q9 : Chiffre d’affaires par méthode de paiement
SELECT
  methode_de_paiement,
  SUM(montant) AS chiffre_affaires,
  COUNT(*) AS nombre_paiements
FROM paiement
GROUP BY methode_de_paiement
ORDER BY chiffre_affaires DESC;


-- 6) VUE
-- V1 : Vue récapitulative des réservations
CREATE OR REPLACE VIEW v_reservation_details AS
SELECT
  r.id_reservation,
  r.date_debut,
  r.date_fin_prevu,
  u.nom,
  u.prenom,
  u.email,
  v.immatriculation,
  v.marque,
  v.modele,
  p.montant,
  p.methode_de_paiement,
  p.date_paiement
FROM reservation r
JOIN utilisateurs u ON u.id_utilisateurs = r.id_utilisateurs
JOIN vehicule v ON v.id_vehicule = r.id_vehicule
LEFT JOIN paiement p ON p.id_reservation = r.id_reservation;

-- Test de la vue
SELECT * FROM v_reservation_details
ORDER BY id_reservation DESC
LIMIT 10;


-- 7) FONCTION
-- F1 : Calculer le coût d’une location selon la durée et le type de véhicule
CREATE OR REPLACE FUNCTION fn_cout_location(
  p_date_debut TIMESTAMP,
  p_date_fin TIMESTAMP,
  p_type TEXT
)
RETURNS NUMERIC
LANGUAGE plpgsql
AS $$
DECLARE
  duree_minutes NUMERIC;
  prix_par_minute NUMERIC;
BEGIN
  IF p_date_fin <= p_date_debut THEN
    RETURN 0;
  END IF;

  duree_minutes := EXTRACT(EPOCH FROM (p_date_fin - p_date_debut)) / 60;

  prix_par_minute := CASE
    WHEN p_type ILIKE '%voiture%' THEN 0.35
    WHEN p_type ILIKE '%scoot%' THEN 0.25
    WHEN p_type ILIKE '%velo%' THEN 0.15
    WHEN p_type ILIKE '%trot%' THEN 0.20
    ELSE 0.30
  END;

  RETURN ROUND(duree_minutes * prix_par_minute, 2);
END;
$$;

-- Test de la fonction
SELECT fn_cout_location(
  (NOW() - INTERVAL '60 minutes')::timestamp,
  NOW()::timestamp,
  'voiture'
) AS cout_test;



-- 8) TRIGGERS
-- Trigger INSERT : véhicule → Réservé
CREATE OR REPLACE FUNCTION trg_vehicule_reserve()
RETURNS TRIGGER
LANGUAGE plpgsql
AS $$
BEGIN
  UPDATE vehicule
  SET statut = 'Réservé'
  WHERE id_vehicule = NEW.id_vehicule;
  RETURN NEW;
END;
$$;

DROP TRIGGER IF EXISTS set_vehicule_reserve ON reservation;

CREATE TRIGGER set_vehicule_reserve
AFTER INSERT ON reservation
FOR EACH ROW
EXECUTE FUNCTION trg_vehicule_reserve();


-- Trigger DELETE : véhicule → Disponible
CREATE OR REPLACE FUNCTION trg_vehicule_disponible()
RETURNS TRIGGER
LANGUAGE plpgsql
AS $$
BEGIN
  UPDATE vehicule
  SET statut = 'Disponible'
  WHERE id_vehicule = OLD.id_vehicule;
  RETURN OLD;
END;
$$;

DROP TRIGGER IF EXISTS set_vehicule_disponible ON reservation;

CREATE TRIGGER set_vehicule_disponible
AFTER DELETE ON reservation
FOR EACH ROW
EXECUTE FUNCTION trg_vehicule_disponible();
