-- phpMyAdmin SQL Dump
-- version 5.2.1
-- https://www.phpmyadmin.net/
--
-- Hôte : 127.0.0.1:3306
-- Généré le : dim. 07 déc. 2025 à 12:31
-- Version du serveur : 9.1.0
-- Version de PHP : 8.3.14

SET SQL_MODE = "NO_AUTO_VALUE_ON_ZERO";
START TRANSACTION;
SET time_zone = "+00:00";


/*!40101 SET @OLD_CHARACTER_SET_CLIENT=@@CHARACTER_SET_CLIENT */;
/*!40101 SET @OLD_CHARACTER_SET_RESULTS=@@CHARACTER_SET_RESULTS */;
/*!40101 SET @OLD_COLLATION_CONNECTION=@@COLLATION_CONNECTION */;
/*!40101 SET NAMES utf8mb4 */;

--
-- Base de données : `newrandoa25`
--

DELIMITER $$
--
-- Procédures
--
DROP PROCEDURE IF EXISTS `generer_rapport_randonnees`$$
CREATE DEFINER=`root`@`localhost` PROCEDURE `generer_rapport_randonnees` ()   BEGIN
    DECLARE done INT DEFAULT FALSE;
    DECLARE v_id_randonnee INT;
    DECLARE v_nom_randonnee VARCHAR(255);
    DECLARE v_nb_participations INT;
    DECLARE v_note_moyenne DECIMAL(3,2);
    DECLARE v_temps_moyen TIME;
    
    DECLARE cur_randonnees CURSOR FOR 
        SELECT id_randonnee, nom FROM randonnee;
    
    DECLARE CONTINUE HANDLER FOR NOT FOUND SET done = TRUE;
    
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
        
        SELECT 
            COUNT(*),
            IFNULL(AVG(note), 0),
            IFNULL(SEC_TO_TIME(AVG(TIME_TO_SEC(temps_realise))), '00:00:00')
        INTO v_nb_participations, v_note_moyenne, v_temps_moyen
        FROM participation
        WHERE id_randonnee = v_id_randonnee;
        
        INSERT INTO rapport_temp VALUES (
            v_id_randonnee,
            v_nom_randonnee,
            v_nb_participations,
            v_note_moyenne,
            v_temps_moyen
        );
    END LOOP;
    
    CLOSE cur_randonnees;
    
    SELECT * FROM rapport_temp ORDER BY note_moyenne DESC, nb_participations DESC;
    
    DROP TEMPORARY TABLE rapport_temp;
END$$

--
-- Fonctions
--
DROP FUNCTION IF EXISTS `calculer_age_randonneur`$$
CREATE DEFINER=`root`@`localhost` FUNCTION `calculer_age_randonneur` (`date_naiss` DATE) RETURNS INT DETERMINISTIC BEGIN
    DECLARE age INT;
    SET age = TIMESTAMPDIFF(YEAR, date_naiss, CURDATE());
    RETURN age;
END$$

DELIMITER ;

-- --------------------------------------------------------

--
-- Structure de la table `equipement`
--

DROP TABLE IF EXISTS `equipement`;
CREATE TABLE IF NOT EXISTS `equipement` (
  `id_equipement` int NOT NULL AUTO_INCREMENT,
  `nom` varchar(100) NOT NULL,
  `description` text NOT NULL,
  PRIMARY KEY (`id_equipement`)
) ENGINE=InnoDB AUTO_INCREMENT=5 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

--
-- Déchargement des données de la table `equipement`
--

INSERT INTO `equipement` (`id_equipement`, `nom`, `description`) VALUES
(1, 'Chaussures de randonnée', 'Chaussures montantes avec semelles crantées, imperméables et renforcées aux chevilles'),
(2, 'Bâtons de marche', 'Bâtons télescopiques en aluminium pour améliorer l\'équilibre et réduire l\'effort sur les genoux'),
(3, 'Sac à dos 30L', 'Sac à dos de randonnée avec système d\'hydratation, compartiments multiples et ceinture ventrale'),
(4, 'Crampons', 'Crampons à neige pour marcher sur terrain glacé ou neigeux en toute sécurité');

-- --------------------------------------------------------

--
-- Structure de la table `equipement_conseille`
--

DROP TABLE IF EXISTS `equipement_conseille`;
CREATE TABLE IF NOT EXISTS `equipement_conseille` (
  `id_randonnee` int NOT NULL,
  `id_equipement` int NOT NULL,
  `obligatoire` tinyint(1) DEFAULT '0',
  PRIMARY KEY (`id_randonnee`,`id_equipement`),
  KEY `id_randonneee` (`id_randonnee`),
  KEY `id_equipement` (`id_equipement`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

--
-- Déchargement des données de la table `equipement_conseille`
--

INSERT INTO `equipement_conseille` (`id_randonnee`, `id_equipement`, `obligatoire`) VALUES
(1, 1, 1),
(1, 2, 0),
(1, 3, 1),
(2, 1, 1),
(2, 2, 1),
(2, 3, 1),
(3, 1, 1),
(3, 3, 0),
(4, 1, 1),
(4, 2, 1),
(4, 3, 1),
(4, 4, 1),
(5, 1, 0),
(6, 1, 1),
(6, 2, 0),
(6, 3, 1),
(7, 1, 1),
(7, 2, 0),
(7, 3, 1);

-- --------------------------------------------------------

--
-- Structure de la table `etape`
--

DROP TABLE IF EXISTS `etape`;
CREATE TABLE IF NOT EXISTS `etape` (
  `id_randonnee` int NOT NULL AUTO_INCREMENT,
  `id_point` int NOT NULL,
  `ordre` int NOT NULL,
  PRIMARY KEY (`id_randonnee`,`id_point`),
  KEY `id_randonneee` (`id_randonnee`),
  KEY `id_point` (`id_point`)
) ENGINE=InnoDB AUTO_INCREMENT=8 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

--
-- Déchargement des données de la table `etape`
--

INSERT INTO `etape` (`id_randonnee`, `id_point`, `ordre`) VALUES
(1, 1, 1),
(1, 3, 2),
(1, 4, 3),
(2, 2, 1),
(2, 8, 2),
(3, 3, 1),
(4, 2, 3),
(4, 4, 1),
(4, 5, 2),
(5, 6, 1),
(6, 7, 1),
(6, 8, 2),
(6, 9, 3),
(7, 9, 2),
(7, 10, 1);

-- --------------------------------------------------------

--
-- Structure de la table `participation`
--

DROP TABLE IF EXISTS `participation`;
CREATE TABLE IF NOT EXISTS `participation` (
  `id_participation` int NOT NULL AUTO_INCREMENT,
  `id_randonneur` int NOT NULL,
  `id_randonnee` int NOT NULL,
  `date_realisation` date NOT NULL,
  `temps_realise` time NOT NULL,
  `commentaire` text NOT NULL,
  `note` tinyint DEFAULT NULL,
  PRIMARY KEY (`id_participation`),
  UNIQUE KEY `id_participation` (`id_participation`,`id_randonneur`,`id_randonnee`,`date_realisation`),
  KEY `id_randonneur` (`id_randonneur`),
  KEY `id_randonnee` (`id_randonnee`)
) ENGINE=MyISAM AUTO_INCREMENT=10 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

--
-- Déchargement des données de la table `participation`
--

INSERT INTO `participation` (`id_participation`, `id_randonneur`, `id_randonnee`, `date_realisation`, `temps_realise`, `commentaire`, `note`) VALUES
(1, 1, 1, '2024-06-15', '05:45:00', 'Superbe randonnée ! Les vues sur le lac sont magnifiques. Temps parfait.', 5),
(2, 2, 3, '2024-07-20', '02:15:00', 'Parfait pour une sortie en famille. La cascade est impressionnante après les pluies.', 4),
(3, 3, 5, '2024-08-05', '03:30:00', 'Balade très agréable, idéale pour débuter. Possibilité de se baigner.', 5),
(4, 4, 2, '2024-06-28', '05:30:00', 'Ascension technique mais gratifiante. Vue au sommet exceptionnelle !', 5),
(5, 1, 4, '2024-07-10', '11:00:00', 'Grande traversée exigeante mais inoubliable. Refuges bien placés.', 4),
(6, 5, 6, '2024-08-18', '06:00:00', 'Circuit varié et intéressant. Les grottes valent le détour.', 4),
(7, 2, 7, '2024-09-02', '04:45:00', 'Belle randonnée avec panorama sur le lac du Bourget. Légèrement plus rapide que prévu.', 4),
(8, 4, 1, '2024-09-15', '05:20:00', 'Deuxième fois que je fais cette rando, toujours aussi belle. Couleurs d\'automne magnifiques.', 5),
(9, 1, 2, '2024-10-20', '06:30:00', 'Test trigger avec note valide', 4);

--
-- Déclencheurs `participation`
--
DROP TRIGGER IF EXISTS `verifier_note_participation`;
DELIMITER $$
CREATE TRIGGER `verifier_note_participation` BEFORE INSERT ON `participation` FOR EACH ROW BEGIN
    IF NEW.note IS NOT NULL AND (NEW.note < 1 OR NEW.note > 5) THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'La note doit être comprise entre 1 et 5';
    END IF;
END
$$
DELIMITER ;

-- --------------------------------------------------------

--
-- Structure de la table `point_interet`
--

DROP TABLE IF EXISTS `point_interet`;
CREATE TABLE IF NOT EXISTS `point_interet` (
  `id_point` int NOT NULL AUTO_INCREMENT,
  `nom` varchar(255) NOT NULL,
  `description` text NOT NULL,
  `type` varchar(100) NOT NULL,
  `latitude` decimal(10,7) DEFAULT NULL,
  `longitude` decimal(10,7) DEFAULT NULL,
  `altitude` int NOT NULL,
  PRIMARY KEY (`id_point`)
) ENGINE=InnoDB AUTO_INCREMENT=11 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

--
-- Déchargement des données de la table `point_interet`
--

INSERT INTO `point_interet` (`id_point`, `nom`, `description`, `type`, `latitude`, `longitude`, `altitude`) VALUES
(1, 'Belvédère du Lac Blanc', 'Point de vue panoramique offrant une vue spectaculaire sur le lac et les montagnes environnantes', 'belvédère', 45.1234560, 6.2345670, 2352),
(2, 'Sommet du Mont Granier', 'Plus haut sommet de la Chartreuse, vue à 360° sur les Alpes', 'sommet', 45.4567890, 5.9876540, 1933),
(3, 'Cascade de la Pisse', 'Cascade impressionnante de 90 mètres de hauteur', 'cascade', 45.2345670, 6.3456780, 1420),
(4, 'Refuge de la Croix', 'Refuge gardé avec restauration, point de repos idéal', 'refuge', 45.3456780, 6.1234560, 1850),
(5, 'Col de la Vanoise', 'Col de haute montagne reliant deux vallées', 'col', 45.5678900, 6.4567890, 2517),
(6, 'Lac d\'Annecy (rive)', 'Départ depuis les rives du lac le plus pur d\'Europe', 'point d\'eau', 45.6789010, 6.2345670, 447),
(7, 'Grotte des Échelles', 'Grotte naturelle avec stalactites et stalagmites', 'grotte', 45.4321090, 5.7654320, 890),
(8, 'Plateau des Glières', 'Plateau historique avec mémorial de la Résistance', 'plateau', 45.9876540, 6.3456780, 1450),
(9, 'Pont Suspendu de Léchere', 'Pont suspendu au-dessus d\'une gorge profonde', 'pont', 45.2349870, 6.5432100, 1150),
(10, 'Belvédère de la Dent du Chat', 'Point de vue dominant le lac du Bourget', 'belvédère', 45.6785430, 5.8765430, 1390);

-- --------------------------------------------------------

--
-- Structure de la table `randonnee`
--

DROP TABLE IF EXISTS `randonnee`;
CREATE TABLE IF NOT EXISTS `randonnee` (
  `id_randonnee` int NOT NULL AUTO_INCREMENT,
  `nom` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL,
  `description` text NOT NULL,
  `lieu_depart` varchar(255) NOT NULL,
  `lieu_arrivee` varchar(255) NOT NULL,
  `distance_km` decimal(5,2) DEFAULT NULL,
  `denivele_m` int NOT NULL,
  `duree_estimee` time NOT NULL,
  `type` enum('boucle','aller-retour','traversée') NOT NULL,
  `difficulte` enum('facile','moyenne','difficile') NOT NULL,
  PRIMARY KEY (`id_randonnee`)
) ENGINE=InnoDB AUTO_INCREMENT=8 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

--
-- Déchargement des données de la table `randonnee`
--

INSERT INTO `randonnee` (`id_randonnee`, `nom`, `description`, `lieu_depart`, `lieu_arrivee`, `distance_km`, `denivele_m`, `duree_estimee`, `type`, `difficulte`) VALUES
(1, 'Tour du Lac Blanc', 'Magnifique randonnée en boucle autour du lac Blanc avec vues panoramiques sur les massifs alpins', 'Parking du Lac Blanc', 'Parking du Lac Blanc', 12.50, 650, '05:30:00', 'boucle', 'moyenne'),
(2, 'Ascension du Mont Granier', 'Randonnée sportive vers le sommet emblématique de Chartreuse avec passage en crête', 'Village des Entremonts', 'Village des Entremonts', 10.20, 1100, '06:00:00', 'boucle', 'difficile'),
(3, 'Cascade de la Pisse', 'Balade familiale vers une cascade spectaculaire à travers la forêt', 'La Chapelle-en-Vercors', 'La Chapelle-en-Vercors', 5.80, 320, '02:30:00', 'aller-retour', 'facile'),
(4, 'Traversée de la Vanoise', 'Grande traversée alpine reliant plusieurs refuges', 'Modane', 'Pralognan-la-Vanoise', 28.00, 1800, '10:00:00', 'traversée', 'difficile'),
(5, 'Rives du Lac d\'Annecy', 'Promenade facile le long des berges du lac avec baignade possible', 'Annecy', 'Veyrier-du-Lac', 8.50, 150, '03:00:00', 'aller-retour', 'facile'),
(6, 'Circuit des Grottes et Plateaux', 'Découverte des grottes et plateaux de Chartreuse', 'Saint-Pierre-d\'Entremont', 'Saint-Pierre-d\'Entremont', 15.30, 780, '06:30:00', 'boucle', 'moyenne'),
(7, 'Balcon du Lac du Bourget', 'Randonnée panoramique dominant le plus grand lac naturel de France', 'Le Bourget-du-Lac', 'Le Bourget-du-Lac', 11.00, 890, '05:00:00', 'boucle', 'moyenne');

-- --------------------------------------------------------

--
-- Structure de la table `randonneur`
--

DROP TABLE IF EXISTS `randonneur`;
CREATE TABLE IF NOT EXISTS `randonneur` (
  `id_randonneur` int NOT NULL AUTO_INCREMENT,
  `nom` varchar(100) NOT NULL,
  `prenom` varchar(100) NOT NULL,
  `email` varchar(255) NOT NULL,
  `date_naissance` date NOT NULL,
  `niveau` enum('debutant','intermediaire','expert') NOT NULL,
  PRIMARY KEY (`id_randonneur`)
) ENGINE=InnoDB AUTO_INCREMENT=6 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

--
-- Déchargement des données de la table `randonneur`
--

INSERT INTO `randonneur` (`id_randonneur`, `nom`, `prenom`, `email`, `date_naissance`, `niveau`) VALUES
(1, 'Chekoua', 'Yves', 'yves.chekoua@email.com', '1990-05-15', 'expert'),
(2, 'Martin', 'Lucas', 'lucas.martin@email.com', '1985-03-22', 'intermediaire'),
(3, 'Bernard', 'Emma', 'emma.bernard@email.com', '1995-11-08', 'debutant'),
(4, 'Petit', 'Thomas', 'thomas.petit@email.com', '1988-07-30', 'expert'),
(5, 'Robert', 'Camille', 'camille.robert@email.com', '1992-09-12', 'intermediaire');

-- --------------------------------------------------------

--
-- Doublure de structure pour la vue `vue_randonnees_populaires`
-- (Voir ci-dessous la vue réelle)
--
DROP VIEW IF EXISTS `vue_randonnees_populaires`;
CREATE TABLE IF NOT EXISTS `vue_randonnees_populaires` (
`id_randonnee` int
,`nom_randonnee` varchar(255)
,`type` enum('boucle','aller-retour','traversée')
,`difficulte` enum('facile','moyenne','difficile')
,`distance_km` decimal(5,2)
,`denivele_m` int
,`nombre_participations` bigint
,`note_moyenne` decimal(6,2)
,`temps_moyen_realise` time(4)
,`duree_estimee` time
);

-- --------------------------------------------------------

--
-- Structure de la vue `vue_randonnees_populaires`
--
DROP TABLE IF EXISTS `vue_randonnees_populaires`;

DROP VIEW IF EXISTS `vue_randonnees_populaires`;
CREATE ALGORITHM=UNDEFINED DEFINER=`root`@`localhost` SQL SECURITY DEFINER VIEW `vue_randonnees_populaires`  AS SELECT `r`.`id_randonnee` AS `id_randonnee`, `r`.`nom` AS `nom_randonnee`, `r`.`type` AS `type`, `r`.`difficulte` AS `difficulte`, `r`.`distance_km` AS `distance_km`, `r`.`denivele_m` AS `denivele_m`, count(`p`.`id_participation`) AS `nombre_participations`, round(avg(`p`.`note`),2) AS `note_moyenne`, sec_to_time(avg(time_to_sec(`p`.`temps_realise`))) AS `temps_moyen_realise`, `r`.`duree_estimee` AS `duree_estimee` FROM (`randonnee` `r` left join `participation` `p` on((`r`.`id_randonnee` = `p`.`id_randonnee`))) GROUP BY `r`.`id_randonnee`, `r`.`nom`, `r`.`type`, `r`.`difficulte`, `r`.`distance_km`, `r`.`denivele_m`, `r`.`duree_estimee` HAVING (count(`p`.`id_participation`) > 0) ORDER BY `note_moyenne` DESC, `nombre_participations` DESC ;

--
-- Contraintes pour les tables déchargées
--

--
-- Contraintes pour la table `equipement_conseille`
--
ALTER TABLE `equipement_conseille`
  ADD CONSTRAINT `equipement_conseille_ibfk_1` FOREIGN KEY (`id_randonnee`) REFERENCES `randonnee` (`id_randonnee`) ON DELETE RESTRICT ON UPDATE RESTRICT,
  ADD CONSTRAINT `equipement_conseille_ibfk_2` FOREIGN KEY (`id_equipement`) REFERENCES `equipement` (`id_equipement`) ON DELETE RESTRICT ON UPDATE RESTRICT;

--
-- Contraintes pour la table `etape`
--
ALTER TABLE `etape`
  ADD CONSTRAINT `etape_ibfk_2` FOREIGN KEY (`id_point`) REFERENCES `point_interet` (`id_point`) ON DELETE RESTRICT ON UPDATE RESTRICT,
  ADD CONSTRAINT `etape_ibfk_3` FOREIGN KEY (`id_randonnee`) REFERENCES `randonnee` (`id_randonnee`) ON DELETE RESTRICT ON UPDATE RESTRICT;

DELIMITER $$
--
-- Évènements
--
DROP EVENT IF EXISTS `nettoyer_anciennes_participations`$$
CREATE DEFINER=`root`@`localhost` EVENT `nettoyer_anciennes_participations` ON SCHEDULE EVERY 1 MONTH STARTS '2025-12-07 13:26:13' ON COMPLETION NOT PRESERVE ENABLE DO BEGIN
    INSERT INTO participation_archive
    SELECT *, NOW() 
    FROM participation 
    WHERE date_realisation < DATE_SUB(CURDATE(), INTERVAL 5 YEAR);
    
    DELETE FROM participation 
    WHERE date_realisation < DATE_SUB(CURDATE(), INTERVAL 5 YEAR);
END$$

DELIMITER ;
COMMIT;

/*!40101 SET CHARACTER_SET_CLIENT=@OLD_CHARACTER_SET_CLIENT */;
/*!40101 SET CHARACTER_SET_RESULTS=@OLD_CHARACTER_SET_RESULTS */;
/*!40101 SET COLLATION_CONNECTION=@OLD_COLLATION_CONNECTION */;
