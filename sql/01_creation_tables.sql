-- phpMyAdmin SQL Dump
-- version 5.2.1
-- https://www.phpmyadmin.net/
--
-- Hôte : 127.0.0.1:3306
-- Généré le : ven. 14 nov. 2025 à 02:56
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
-- Base de données : `randolib`
--

-- --------------------------------------------------------

--
-- Structure de la table `equipement`
--

DROP TABLE IF EXISTS `equipement`;
CREATE TABLE IF NOT EXISTS `equipement` (
  `num_equip` tinyint NOT NULL AUTO_INCREMENT,
  `nom_equip` varchar(50) COLLATE utf8mb4_unicode_ci NOT NULL,
  `type_equip` varchar(50) COLLATE utf8mb4_unicode_ci NOT NULL,
  PRIMARY KEY (`num_equip`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- --------------------------------------------------------

--
-- Structure de la table `participe`
--

DROP TABLE IF EXISTS `participe`;
CREATE TABLE IF NOT EXISTS `participe` (
  `num_randonneur` tinyint NOT NULL,
  `num_randonnee` tinyint NOT NULL,
  `date_participation` date NOT NULL,
  `duree_reelle` time NOT NULL,
  `commentaire` varchar(50) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `note` decimal(2,1) DEFAULT NULL,
  PRIMARY KEY (`num_randonneur`,`num_randonnee`,`date_participation`),
  KEY `idx_participe_date` (`date_participation`),
  KEY `idx_participe_randonneur` (`num_randonneur`),
  KEY `idx_participe_randonnee` (`num_randonnee`)
) ;

-- --------------------------------------------------------

--
-- Structure de la table `passe_par`
--

DROP TABLE IF EXISTS `passe_par`;
CREATE TABLE IF NOT EXISTS `passe_par` (
  `num_randonnee` tinyint NOT NULL,
  `num_point` tinyint NOT NULL,
  `ordre_passage` varchar(50) COLLATE utf8mb4_unicode_ci NOT NULL,
  PRIMARY KEY (`num_randonnee`,`num_point`),
  UNIQUE KEY `num_randonnee` (`num_randonnee`,`ordre_passage`),
  KEY `num_point` (`num_point`),
  KEY `idx_passage_ordre` (`num_randonnee`,`ordre_passage`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- --------------------------------------------------------

--
-- Structure de la table `point_interet`
--

DROP TABLE IF EXISTS `point_interet`;
CREATE TABLE IF NOT EXISTS `point_interet` (
  `num_point` tinyint NOT NULL AUTO_INCREMENT,
  `nom_point` varchar(50) COLLATE utf8mb4_unicode_ci NOT NULL,
  `type_point` varchar(50) COLLATE utf8mb4_unicode_ci NOT NULL,
  `description` varchar(50) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  PRIMARY KEY (`num_point`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- --------------------------------------------------------

--
-- Structure de la table `randonnee`
--

DROP TABLE IF EXISTS `randonnee`;
CREATE TABLE IF NOT EXISTS `randonnee` (
  `num_randonnee` tinyint NOT NULL AUTO_INCREMENT,
  `nom` varchar(50) COLLATE utf8mb4_unicode_ci NOT NULL,
  `description` varchar(50) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `type_parcours` enum('boucle','aller-retour','traversée') COLLATE utf8mb4_unicode_ci NOT NULL,
  `distance` double NOT NULL,
  `denivele` varchar(50) COLLATE utf8mb4_unicode_ci NOT NULL,
  `duree_estimee` time NOT NULL,
  `lieu_dp` varchar(50) COLLATE utf8mb4_unicode_ci NOT NULL,
  `lieu_arr` varchar(50) COLLATE utf8mb4_unicode_ci NOT NULL,
  `niveau_diff` enum('facile','moyenne','difficile') COLLATE utf8mb4_unicode_ci NOT NULL,
  PRIMARY KEY (`num_randonnee`)
) ;

-- --------------------------------------------------------

--
-- Structure de la table `randonneur`
--

DROP TABLE IF EXISTS `randonneur`;
CREATE TABLE IF NOT EXISTS `randonneur` (
  `num_randonneur` tinyint NOT NULL AUTO_INCREMENT,
  `nom` varchar(50) COLLATE utf8mb4_unicode_ci NOT NULL,
  `prenom` varchar(50) COLLATE utf8mb4_unicode_ci NOT NULL,
  `telephone` decimal(10,0) DEFAULT NULL,
  `email` varchar(50) COLLATE utf8mb4_unicode_ci NOT NULL,
  `date_inscription` date NOT NULL,
  PRIMARY KEY (`num_randonneur`),
  UNIQUE KEY `email` (`email`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- --------------------------------------------------------

--
-- Structure de la table `recommande`
--

DROP TABLE IF EXISTS `recommande`;
CREATE TABLE IF NOT EXISTS `recommande` (
  `num_randonnee` tinyint NOT NULL,
  `num_equip` tinyint NOT NULL,
  `obligatoire` tinyint(1) NOT NULL DEFAULT '0',
  PRIMARY KEY (`num_randonnee`,`num_equip`),
  KEY `num_equip` (`num_equip`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Contraintes pour les tables déchargées
--

--
-- Contraintes pour la table `participe`
--
ALTER TABLE `participe`
  ADD CONSTRAINT `participe_ibfk_1` FOREIGN KEY (`num_randonneur`) REFERENCES `randonneur` (`num_randonneur`) ON DELETE CASCADE ON UPDATE CASCADE,
  ADD CONSTRAINT `participe_ibfk_2` FOREIGN KEY (`num_randonnee`) REFERENCES `randonnee` (`num_randonnee`) ON DELETE CASCADE ON UPDATE CASCADE;

--
-- Contraintes pour la table `passe_par`
--
ALTER TABLE `passe_par`
  ADD CONSTRAINT `passe_par_ibfk_1` FOREIGN KEY (`num_randonnee`) REFERENCES `randonnee` (`num_randonnee`) ON DELETE CASCADE ON UPDATE CASCADE,
  ADD CONSTRAINT `passe_par_ibfk_2` FOREIGN KEY (`num_point`) REFERENCES `point_interet` (`num_point`) ON DELETE RESTRICT ON UPDATE CASCADE;

--
-- Contraintes pour la table `recommande`
--
ALTER TABLE `recommande`
  ADD CONSTRAINT `recommande_ibfk_1` FOREIGN KEY (`num_randonnee`) REFERENCES `randonnee` (`num_randonnee`) ON DELETE CASCADE ON UPDATE CASCADE,
  ADD CONSTRAINT `recommande_ibfk_2` FOREIGN KEY (`num_equip`) REFERENCES `equipement` (`num_equip`) ON DELETE CASCADE ON UPDATE CASCADE;
COMMIT;

/*!40101 SET CHARACTER_SET_CLIENT=@OLD_CHARACTER_SET_CLIENT */;
/*!40101 SET CHARACTER_SET_RESULTS=@OLD_CHARACTER_SET_RESULTS */;
/*!40101 SET COLLATION_CONNECTION=@OLD_COLLATION_CONNECTION */;
