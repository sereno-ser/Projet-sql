DROP TABLE IF EXISTS intervention CASCADE;
DROP TABLE IF EXISTS paiement CASCADE;
DROP TABLE IF EXISTS reservation CASCADE;
DROP TABLE IF EXISTS vehicule CASCADE;
DROP TABLE IF EXISTS borne CASCADE;
DROP TABLE IF EXISTS station CASCADE;
DROP TABLE IF EXISTS utilisateurs CASCADE;
DROP TABLE IF EXISTS technicien CASCADE;

-- 1) STATION
CREATE TABLE station (
  id_station        BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  adresse_geographique TEXT NOT NULL,
  nom_station       TEXT NOT NULL
);

-- 2) BORNE
CREATE TABLE borne (
  id_borne          BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  id_station        BIGINT NOT NULL REFERENCES station(id_station) ON DELETE CASCADE,
  puissance_kw      NUMERIC(6,2) NOT NULL CHECK (puissance_kw > 0),
  etat_de_la_borne  TEXT NOT NULL
);

-- 3) VEHICULE
CREATE TABLE vehicule (
  id_vehicule       BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  id_borne          BIGINT NULL REFERENCES borne(id_borne) ON DELETE SET NULL,

  immatriculation   TEXT NOT NULL UNIQUE,
  modele            TEXT NOT NULL,
  type              TEXT NULL, 
  niveau_batterie   INTEGER NULL CHECK (niveau_batterie BETWEEN 0 AND 100),
  statut            TEXT NOT NULL,

  -- Champs du CSV (facultatifs mais utiles)
  marque            TEXT NULL,
  annee             INTEGER NULL CHECK (annee BETWEEN 2000 AND 2100),
  autonomie_km      INTEGER NULL CHECK (autonomie_km >= 0),
  localisation      TEXT NULL
);

-- 4) UTILISATEURS
CREATE TABLE utilisateurs (
  id_utilisateurs   BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  nom               TEXT NOT NULL,
  prenom            TEXT NOT NULL,
  email             TEXT NOT NULL UNIQUE,
  numero_de_permis  TEXT NOT NULL UNIQUE,
  telephone         TEXT NULL
);

-- 5) RESERVATION
CREATE TABLE reservation (
  id_reservation    BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  id_utilisateurs   BIGINT NOT NULL REFERENCES utilisateurs(id_utilisateurs) ON DELETE CASCADE,
  id_vehicule       BIGINT NOT NULL REFERENCES vehicule(id_vehicule) ON DELETE RESTRICT,

  date_debut        TIMESTAMP NOT NULL,
  date_fin_prevu    TIMESTAMP NOT NULL,

  CHECK (date_fin_prevu > date_debut)
);


-- 6) PAIEMENT
CREATE TABLE paiement (
  id_paiement       BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  id_reservation    BIGINT NOT NULL UNIQUE REFERENCES reservation(id_reservation) ON DELETE CASCADE,

  montant           NUMERIC(10,2) NOT NULL CHECK (montant >= 0),
  date_paiement     TIMESTAMP NOT NULL DEFAULT NOW(),
  methode_de_paiement TEXT NOT NULL
);


-- 7) TECHNICIEN
CREATE TABLE technicien (
  id_technicien     BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  nom_du_technicien TEXT NOT NULL,
  specialite_du_technicien TEXT NOT NULL
);

-- 8) INTERVENTION
CREATE TABLE intervention (
  id_intervention   BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  id_technicien     BIGINT NOT NULL REFERENCES technicien(id_technicien) ON DELETE RESTRICT,
  id_vehicule       BIGINT NOT NULL REFERENCES vehicule(id_vehicule) ON DELETE CASCADE,

  date_d_intervention TIMESTAMP NOT NULL DEFAULT NOW(),
  description_de_la_panne TEXT NOT NULL
);

CREATE INDEX IF NOT EXISTS idx_reservation_user ON reservation(id_utilisateurs);
CREATE INDEX IF NOT EXISTS idx_reservation_vehicule ON reservation(id_vehicule);
CREATE INDEX IF NOT EXISTS idx_intervention_vehicule ON intervention(id_vehicule);