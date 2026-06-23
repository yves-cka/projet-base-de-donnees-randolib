# Documentation des objets base de données — RandoLib

Ce document décrit les cinq objets base de données créés pour le projet RandoLib : leur nature, leur fonctionnement, leur utilité, ainsi que les commandes permettant de les tester. La version illustrée avec captures d'écran se trouve dans [documentation_objets_bd.pdf](documentation_objets_bd.pdf).

## 1. Fonction : `calculer_age_randonneur`

**Nature** : fonction SQL déterministe.

**Fonctionnement** : calcule automatiquement l'âge d'un randonneur à partir de sa date de naissance, via `TIMESTAMPDIFF(YEAR, date_naiss, CURDATE())`.

**Utilité** : vérifier l'âge des participants lors d'une inscription, appliquer des restrictions d'âge sur certaines randonnées, générer des statistiques démographiques, filtrer les randonneurs selon un critère d'âge.

```sql
DELIMITER $$

DROP FUNCTION IF EXISTS calculer_age_randonneur$$

CREATE FUNCTION calculer_age_randonneur(date_naiss DATE)
RETURNS INT
DETERMINISTIC
BEGIN
    DECLARE age INT;
    SET age = TIMESTAMPDIFF(YEAR, date_naiss, CURDATE());
    RETURN age;
END$$

DELIMITER ;
```

**Test** :

```sql
SELECT nom, prenom, date_naissance,
       calculer_age_randonneur(date_naissance) AS age,
       niveau
FROM randonneur;

SELECT nom, prenom,
       calculer_age_randonneur(date_naissance) AS age
FROM randonneur
WHERE calculer_age_randonneur(date_naissance) > 30;
```

## 2. Trigger : `verifier_note_participation`

**Nature** : trigger `BEFORE INSERT` sur la table `participation`.

**Fonctionnement** : s'active avant chaque insertion dans `participation` et vérifie que la note est comprise entre 1 et 5 (inclus). En cas de note invalide, il lève une erreur SQL (`SIGNAL SQLSTATE '45000'`) et bloque l'insertion.

**Utilité** : garantir l'intégrité des données, assurer la cohérence du système de notation (1 à 5), éviter les erreurs de saisie, fiabiliser les statistiques calculées sur les notes.

```sql
DELIMITER $$

DROP TRIGGER IF EXISTS verifier_note_participation$$

CREATE TRIGGER verifier_note_participation
BEFORE INSERT ON participation
FOR EACH ROW
BEGIN
    IF NEW.note IS NOT NULL AND (NEW.note < 1 OR NEW.note > 5) THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'La note doit être comprise entre 1 et 5';
    END IF;
END$$

DELIMITER ;
```

**Test** :

```sql
-- Insertion valide (note = 3) : acceptée
INSERT INTO participation
    (id_randonneur, id_randonnee, date_realisation, temps_realise, commentaire, note)
VALUES
    (2, 2, '2024-10-30', '06:35:00', 'Test trigger', 3);

-- Insertion invalide (note = 10) : rejetée, erreur #1644
INSERT INTO participation
    (id_randonneur, id_randonnee, date_realisation, temps_realise, commentaire, note)
VALUES
    (2, 2, '2024-10-30', '06:35:00', 'Test trigger', 10);
```

## 3. Procédure stockée : `generer_rapport_randonnees`

**Nature** : procédure stockée avec curseur.

**Fonctionnement** : génère un rapport complet de statistiques pour toutes les randonnées de la base, en parcourant chaque randonnée via un curseur, puis en calculant pour chacune le nombre de participations, la note moyenne et le temps moyen de réalisation. Les résultats sont stockés dans une table temporaire, triés par note moyenne décroissante, affichés, puis la table temporaire est supprimée.

**Utilité** : identifier rapidement les randonnées les plus populaires et les mieux notées, comparer les temps moyens de réalisation, aider à la prise de décision sur les randonnées à promouvoir ou améliorer, générer des rapports périodiques.

```sql
DELIMITER $$

DROP PROCEDURE IF EXISTS generer_rapport_randonnees$$

CREATE PROCEDURE generer_rapport_randonnees()
BEGIN
    DECLARE done INT DEFAULT FALSE;
    DECLARE v_id_randonnee INT;
    DECLARE v_nom_randonnee VARCHAR(255);
    DECLARE v_nb_participations INT;
    DECLARE v_note_moyenne DECIMAL(3,2);
    DECLARE v_temps_moyen TIME;

    -- Curseur pour parcourir toutes les randonnées
    DECLARE cur_randonnees CURSOR FOR
        SELECT id_randonnee, nom FROM randonnee;

    DECLARE CONTINUE HANDLER FOR NOT FOUND SET done = TRUE;

    -- Table temporaire pour stocker les résultats
    DROP TEMPORARY TABLE IF EXISTS rapport_temp;
    CREATE TEMPORARY TABLE rapport_temp (
        id_randonnee INT,
        nom_randonnee VARCHAR(255),
        nb_participations INT,
        note_moyenne DECIMAL(3,2),
        temps_moyen TIME
    );

    OPEN cur_randonnees;

    read_loop: LOOP
        FETCH cur_randonnees INTO v_id_randonnee, v_nom_randonnee;
        IF done THEN
            LEAVE read_loop;
        END IF;

        -- Calcul des statistiques pour cette randonnée
        SELECT
            COUNT(*),
            IFNULL(AVG(note), 0),
            IFNULL(SEC_TO_TIME(AVG(TIME_TO_SEC(temps_realise))), '00:00:00')
        INTO v_nb_participations, v_note_moyenne, v_temps_moyen
        FROM participation
        WHERE id_randonnee = v_id_randonnee;

        -- Insertion dans la table temporaire
        INSERT INTO rapport_temp VALUES (
            v_id_randonnee,
            v_nom_randonnee,
            v_nb_participations,
            v_note_moyenne,
            v_temps_moyen
        );
    END LOOP;

    CLOSE cur_randonnees;

    -- Affichage du rapport
    SELECT * FROM rapport_temp
    ORDER BY note_moyenne DESC, nb_participations DESC;

    DROP TEMPORARY TABLE rapport_temp;
END$$

DELIMITER ;
```

**Test** :

```sql
CALL generer_rapport_randonnees();
```

Le rapport affiche, pour chaque randonnée, l'identifiant et le nom, le nombre de participations, la note moyenne et le temps moyen de réalisation, triés par note moyenne décroissante puis par nombre de participations.

## 4. Événement : `nettoyer_anciennes_participations`

**Nature** : événement planifié (scheduled event), exécution mensuelle.

**Fonctionnement** : s'exécute automatiquement tous les mois pour archiver les participations datant de plus de 5 ans : elles sont copiées (avec horodatage) dans une table d'archive `participation_archive`, puis supprimées de la table `participation`.

**Utilité** : améliorer la performance des requêtes sur la table `participation`, conserver l'historique dans la table d'archive, réduire la taille de la base active, automatiser la maintenance sans intervention manuelle, respecter une politique de rétention des données.

**Prérequis** : le planificateur d'événements MySQL doit être activé (`event_scheduler = ON`).

```sql
-- Activation du planificateur d'événements
SET GLOBAL event_scheduler = ON;

-- Création de la table d'archive
CREATE TABLE IF NOT EXISTS participation_archive (
    id_participation INT,
    id_randonneur INT,
    id_randonnee INT,
    date_realisation DATE,
    temps_realise TIME,
    commentaire TEXT,
    note TINYINT,
    date_archivage DATETIME,
    PRIMARY KEY (id_participation, date_archivage)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

DELIMITER $$

DROP EVENT IF EXISTS nettoyer_anciennes_participations$$

CREATE EVENT nettoyer_anciennes_participations
ON SCHEDULE EVERY 1 MONTH
STARTS CURRENT_TIMESTAMP
DO
BEGIN
    -- Archiver les participations de plus de 5 ans
    INSERT INTO participation_archive
    SELECT *, NOW()
    FROM participation
    WHERE date_realisation < DATE_SUB(CURDATE(), INTERVAL 5 YEAR);

    -- Supprimer les participations archivées
    DELETE FROM participation
    WHERE date_realisation < DATE_SUB(CURDATE(), INTERVAL 5 YEAR);
END$$

DELIMITER ;
```

**Test** :

```sql
SHOW EVENTS WHERE Name = 'nettoyer_anciennes_participations';
```

## 5. Vue : `vue_randonnees_populaires`

**Nature** : vue SQL.

**Fonctionnement** : joint les tables `randonnee` et `participation` pour calculer automatiquement, par randonnée, le nombre total de participations, la note moyenne (arrondie à 2 décimales) et le temps moyen de réalisation, en plus des informations de base (nom, type, difficulté, distance, dénivelé). Seules les randonnées ayant au moins une participation sont affichées, triées par note moyenne décroissante puis par nombre de participations.

**Utilité** : simplifier la consultation des randonnées populaires, identifier celles à promouvoir en priorité ou à améliorer, générer des tableaux de bord, faciliter les analyses comparatives entre randonnées.

```sql
DROP VIEW IF EXISTS vue_randonnees_populaires;

CREATE VIEW vue_randonnees_populaires AS
SELECT
    r.id_randonnee,
    r.nom AS nom_randonnee,
    r.type,
    r.difficulte,
    r.distance_km,
    r.denivele_m,
    COUNT(p.id_participation) AS nombre_participations,
    ROUND(AVG(p.note), 2) AS note_moyenne,
    SEC_TO_TIME(AVG(TIME_TO_SEC(p.temps_realise))) AS temps_moyen_realise,
    r.duree_estimee
FROM randonnee r
LEFT JOIN participation p ON r.id_randonnee = p.id_randonnee
GROUP BY r.id_randonnee, r.nom, r.type, r.difficulte,
         r.distance_km, r.denivele_m, r.duree_estimee
HAVING COUNT(p.id_participation) > 0
ORDER BY note_moyenne DESC, nombre_participations DESC;
```

**Test** :

```sql
-- Vue complète
SELECT * FROM vue_randonnees_populaires;

-- Randonnées triées par note moyenne décroissante
SELECT id_randonnee, nom_randonnee, type, difficulte,
       distance_km, denivele_m, nombre_participations,
       note_moyenne, temps_moyen_realise, duree_estimee
FROM vue_randonnees_populaires
ORDER BY note_moyenne DESC;

-- Comparaison durée estimée vs temps moyen réel
SELECT
    nom_randonnee,
    duree_estimee,
    temps_moyen_realise,
    TIMEDIFF(temps_moyen_realise, duree_estimee) AS difference
FROM vue_randonnees_populaires;
```

## Tableau récapitulatif

| Nom | Type | Objectif principal |
|---|---|---|
| `calculer_age_randonneur` | Fonction | Calculer l'âge d'un randonneur pour vérifier l'éligibilité aux randonnées avec restrictions d'âge |
| `verifier_note_participation` | Trigger | Garantir l'intégrité des données en vérifiant que toutes les notes sont comprises entre 1 et 5 |
| `generer_rapport_randonnees` | Procédure stockée avec curseur | Produire des statistiques complètes sur toutes les randonnées (participations, notes, temps moyens) |
| `nettoyer_anciennes_participations` | Événement | Archiver automatiquement chaque mois les participations de plus de 5 ans pour optimiser les performances |
| `vue_randonnees_populaires` | Vue | Simplifier la consultation des randonnées les plus populaires avec leurs statistiques agrégées |

## Conclusion

Ces cinq objets base de données apportent une valeur ajoutée au projet RandoLib en automatisant des tâches essentielles (archivage, vérifications), en garantissant l'intégrité et la cohérence des données, en facilitant l'analyse statistique et la prise de décision, en optimisant les performances de la base et en simplifiant l'accès aux informations stratégiques. Ils illustrent une maîtrise des concepts avancés de MySQL : fonctions déterministes, triggers avec gestion d'erreurs, procédures stockées avec curseurs, événements planifiés et vues SQL avec agrégations.
