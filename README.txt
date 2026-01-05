==========================={ Projet SQL B2 — cIAra Mobility }==============================

  
Système de gestion de location de véhicules électriques partagés


===================================== Contexte ===========================================


cIAra Mobility est une start-up fictive spécialisée dans la **mobilité urbaine durable**.  
Elle propose un service de **location de véhicules électriques partagés** :
- voitures
- scooters
- vélos
- trottinettes

Face à la croissance de son activité, l’entreprise souhaite centraliser la gestion de ses données :
- flotte de véhicules
- stations et bornes de recharge
- utilisateurs
- réservations
- paiements
- maintenance

Ce projet a pour objectif de concevoir, implémenter et exploiter une base de données PostgreSQL professionnelle, en appliquant les bonnes pratiques vues en formation.

===================================== Objectifs =======================================

- Concevoir un modèle de données (Merise : MCD / MLD)
- Implémenter une base relationnelle sous PostgreSQL
- Mettre en place des contraintes d’intégrité
- Importer un jeu de données réel (CSV)
- Réaliser des requêtes SQL avancées
- Créer :
  - une vue
  - une fonction
  - des triggers
- Utiliser GitHub pour le versioning
- Produire une **documentation claire et professionnelle**

=========================== Technologies utilisées ====================================

- PostgreSQL (SGBD)
- TablePlus (client SQL)
- SQL (DDL, DML, fonctions, triggers)
- Git / GitHub
- Méthodologie **Merise**

---

============================ Structure du dépôt ========================================

projet-ciara-mobility
│
├── create_tables.sql # Création des tables + contraintes
├── queries.sql # Requêtes SQL, vue, fonction, triggers
├── test_base_auto.sql # Script de test automatique (sans placeholders)
├── vehicules_cIara_2025.csv # Données véhicules fournies
├── README.md # Documentation du projet
└── MCD_MLD.pdf / .png # Schémas Merise


============== Modélisation des données =============================================

La base repose sur les entités principales suivantes :
- Véhicule
- Utilisateur
- Station**
- Borne
- Réservation
- Paiement
- Technicien
- Intervention

Les relations ont été définies selon la méthodologie **Merise**, puis traduites en schéma relationnel (MLD) avant implémentation SQL.


================= Installation et mise en place =======================================

1.  Prérequis
- PostgreSQL "installé et lancé"
- TablePlus installé
- Accès à un utilisateur PostgreSQL (ex: `postgres`)



2.  Création de la base de données
Se connecter à la base par défaut `postgres`, puis exécuter :

[sql]
CREATE DATABASE ciara_mobility;
Ensuite, se reconnecter à la base ciara_mobility.

3.  Création des tables
Dans TablePlus :

Ouvrir create_tables.sql

Exécuter l’ensemble du script

Toutes les tables apparaissent dans le schéma public.

Import des données CSV
fichier vehicules_cIara_2025.csv (200 lignes) est fourni.

------------- Étapes : ------------------

> Créer la table de staging vehicule_csv

> Importer le CSV via l’interface TablePlus (clic droit → Import)

> Copier les données vers la table vehicule

-------------- Requêtes SQL ---------------

Le fichier queries.sql contient :

Requêtes simples (SELECT, WHERE)

JOIN entre plusieurs tables

Agrégations (COUNT, AVG, SUM)

Sous-requêtes

Requêtes métier (véhicules disponibles, réservations sans paiement, etc.)

Exemples :

Liste des véhicules disponibles

Autonomie moyenne par marque

Réservations par utilisateur

Véhicules jamais réservés

----------------- Vue SQL --------------------

Une vue a été créée pour simplifier l’accès aux données complexes :

[sql]
v_reservation_details
Elle regroupe :

 - informations réservation
 - utilisateur
 - véhicule
 - paiement

----------------- Fonction PostgreSQL -----------------

Une fonction personnalisée permet de calculer automatiquement le coût d’une location :

[sql]
fn_cout_location(date_debut, date_fin, type_vehicule)
Le calcul dépend :

 - de la durée
 - du type de véhicule
 La fonction est réutilisable directement dans les requêtes SQL.

---------------- Triggers ----------------------

Deux triggers ont été implémentés :

.AFTER INSERT sur réservation
 - met automatiquement le véhicule au statut Réservé

.AFTER DELETE sur réservation
 - remet le véhicule au statut Disponible
