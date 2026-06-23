USE newrandoa25;


-- 1. INSERTION DES RANDONNEURS 

INSERT INTO randonneur (nom, prenom, email, date_naissance, niveau) VALUES
('Chekoua', 'Yves', 'yves.chekoua@email.com', '1990-05-15', 'expert'),
('Martin', 'Lucas', 'lucas.martin@email.com', '1985-03-22', 'intermediaire'),
('Bernard', 'Emma', 'emma.bernard@email.com', '1995-11-08', 'debutant'),
('Petit', 'Thomas', 'thomas.petit@email.com', '1988-07-30', 'expert'),
('Robert', 'Camille', 'camille.robert@email.com', '1992-09-12', 'intermediaire');

-- 2. INSERTION DES ÉQUIPEMENTS 

INSERT INTO equipement (nom, description) VALUES
('Chaussures de randonnée', 'Chaussures montantes avec semelles crantées, imperméables et renforcées aux chevilles'),
('Bâtons de marche', 'Bâtons télescopiques en aluminium pour améliorer l''équilibre et réduire l''effort sur les genoux'),
('Sac à dos 30L', 'Sac à dos de randonnée avec système d''hydratation, compartiments multiples et ceinture ventrale'),
('Crampons', 'Crampons à neige pour marcher sur terrain glacé ou neigeux en toute sécurité');

-- 3. INSERTION DES POINTS D'INTÉRÊT 

INSERT INTO point_interet (nom, description, type, latitude, longitude, altitude) VALUES
('Belvédère du Lac Blanc', 'Point de vue panoramique offrant une vue spectaculaire sur le lac et les montagnes environnantes', 'belvédère', 45.123456, 6.234567, 2352),
('Sommet du Mont Granier', 'Plus haut sommet de la Chartreuse, vue à 360° sur les Alpes', 'sommet', 45.456789, 5.987654, 1933),
('Cascade de la Pisse', 'Cascade impressionnante de 90 mètres de hauteur', 'cascade', 45.234567, 6.345678, 1420),
('Refuge de la Croix', 'Refuge gardé avec restauration, point de repos idéal', 'refuge', 45.345678, 6.123456, 1850),
('Col de la Vanoise', 'Col de haute montagne reliant deux vallées', 'col', 45.567890, 6.456789, 2517),
('Lac d''Annecy (rive)', 'Départ depuis les rives du lac le plus pur d''Europe', 'point d''eau', 45.678901, 6.234567, 447),
('Grotte des Échelles', 'Grotte naturelle avec stalactites et stalagmites', 'grotte', 45.432109, 5.765432, 890),
('Plateau des Glières', 'Plateau historique avec mémorial de la Résistance', 'plateau', 45.987654, 6.345678, 1450),
('Pont Suspendu de Léchere', 'Pont suspendu au-dessus d''une gorge profonde', 'pont', 45.234987, 6.543210, 1150),
('Belvédère de la Dent du Chat', 'Point de vue dominant le lac du Bourget', 'belvédère', 45.678543, 5.876543, 1390);

-- 4. INSERTION DES RANDONNÉES 

INSERT INTO randonnee (nom, description, lieu_depart, lieu_arrivee, distance_km, denivele_m, duree_estimee, type, difficulte) VALUES
('Tour du Lac Blanc', 'Magnifique randonnée en boucle autour du lac Blanc avec vues panoramiques sur les massifs alpins', 'Parking du Lac Blanc', 'Parking du Lac Blanc', 12.50, 650, '05:30:00', 'boucle', 'moyenne'),
('Ascension du Mont Granier', 'Randonnée sportive vers le sommet emblématique de Chartreuse avec passage en crête', 'Village des Entremonts', 'Village des Entremonts', 10.20, 1100, '06:00:00', 'boucle', 'difficile'),
('Cascade de la Pisse', 'Balade familiale vers une cascade spectaculaire à travers la forêt', 'La Chapelle-en-Vercors', 'La Chapelle-en-Vercors', 5.80, 320, '02:30:00', 'aller-retour', 'facile'),
('Traversée de la Vanoise', 'Grande traversée alpine reliant plusieurs refuges', 'Modane', 'Pralognan-la-Vanoise', 28.00, 1800, '10:00:00', 'traversée', 'difficile'),
('Rives du Lac d''Annecy', 'Promenade facile le long des berges du lac avec baignade possible', 'Annecy', 'Veyrier-du-Lac', 8.50, 150, '03:00:00', 'aller-retour', 'facile'),
('Circuit des Grottes et Plateaux', 'Découverte des grottes et plateaux de Chartreuse', 'Saint-Pierre-d''Entremont', 'Saint-Pierre-d''Entremont', 15.30, 780, '06:30:00', 'boucle', 'moyenne'),
('Balcon du Lac du Bourget', 'Randonnée panoramique dominant le plus grand lac naturel de France', 'Le Bourget-du-Lac', 'Le Bourget-du-Lac', 11.00, 890, '05:00:00', 'boucle', 'moyenne');

-- 5. INSERTION DES ÉTAPES 

-- Randonnée 1 : Tour du Lac Blanc
INSERT INTO etape (id_randonnee, id_point, ordre) VALUES
(1, 1, 1),  -- Belvédère du Lac Blanc
(1, 3, 2),  -- Cascade de la Pisse
(1, 4, 3);  -- Refuge de la Croix

-- Randonnée 2 : Ascension du Mont Granier
INSERT INTO etape (id_randonnee, id_point, ordre) VALUES
(2, 2, 1),  -- Sommet du Mont Granier
(2, 8, 2);  -- Plateau des Glières

-- Randonnée 3 : Cascade de la Pisse
INSERT INTO etape (id_randonnee, id_point, ordre) VALUES
(3, 3, 1);  -- Cascade de la Pisse

-- Randonnée 4 : Traversée de la Vanoise
INSERT INTO etape (id_randonnee, id_point, ordre) VALUES
(4, 4, 1),  -- Refuge de la Croix
(4, 5, 2),  -- Col de la Vanoise
(4, 2, 3);  -- Sommet du Mont Granier

-- Randonnée 5 : Rives du Lac d'Annecy
INSERT INTO etape (id_randonnee, id_point, ordre) VALUES
(5, 6, 1);  -- Lac d'Annecy

-- Randonnée 6 : Circuit des Grottes et Plateaux
INSERT INTO etape (id_randonnee, id_point, ordre) VALUES
(6, 7, 1),  -- Grotte des Échelles
(6, 8, 2),  -- Plateau des Glières
(6, 9, 3);  -- Pont Suspendu

-- Randonnée 7 : Balcon du Lac du Bourget
INSERT INTO etape (id_randonnee, id_point, ordre) VALUES
(7, 10, 1), -- Belvédère de la Dent du Chat
(7, 9, 2);  -- Pont Suspendu

-- 6. INSERTION DES ÉQUIPEMENTS CONSEILLÉS

-- Randonnée 1 : Tour du Lac Blanc (moyenne difficulté)
INSERT INTO equipement_conseille (id_randonnee, id_equipement, obligatoire) VALUES
(1, 1, 1),  -- Chaussures obligatoires
(1, 2, 0),  -- Bâtons conseillés
(1, 3, 1);  -- Sac à dos obligatoire

-- Randonnée 2 : Ascension du Mont Granier (difficile)
INSERT INTO equipement_conseille (id_randonnee, id_equipement, obligatoire) VALUES
(2, 1, 1),  -- Chaussures obligatoires
(2, 2, 1),  -- Bâtons obligatoires
(2, 3, 1);  -- Sac à dos obligatoire

-- Randonnée 3 : Cascade de la Pisse (facile)
INSERT INTO equipement_conseille (id_randonnee, id_equipement, obligatoire) VALUES
(3, 1, 1),  -- Chaussures obligatoires
(3, 3, 0);  -- Sac à dos conseillé

-- Randonnée 4 : Traversée de la Vanoise (difficile)
INSERT INTO equipement_conseille (id_randonnee, id_equipement, obligatoire) VALUES
(4, 1, 1),  -- Chaussures obligatoires
(4, 2, 1),  -- Bâtons obligatoires
(4, 3, 1),  -- Sac à dos obligatoire
(4, 4, 1);  -- Crampons obligatoires

-- Randonnée 5 : Rives du Lac d'Annecy (facile)
INSERT INTO equipement_conseille (id_randonnee, id_equipement, obligatoire) VALUES
(5, 1, 0);  -- Chaussures conseillées

-- Randonnée 6 : Circuit des Grottes et Plateaux (moyenne)
INSERT INTO equipement_conseille (id_randonnee, id_equipement, obligatoire) VALUES
(6, 1, 1),  -- Chaussures obligatoires
(6, 2, 0),  -- Bâtons conseillés
(6, 3, 1);  -- Sac à dos obligatoire

-- Randonnée 7 : Balcon du Lac du Bourget (moyenne)
INSERT INTO equipement_conseille (id_randonnee, id_equipement, obligatoire) VALUES
(7, 1, 1),  -- Chaussures obligatoires
(7, 2, 0),  -- Bâtons conseillés
(7, 3, 1);  -- Sac à dos obligatoire

-- 7. INSERTION DES PARTICIPATIONS 

INSERT INTO participation (id_randonneur, id_randonnee, date_realisation, temps_realise, commentaire, note) VALUES
(1, 1, '2024-06-15', '05:45:00', 'Superbe randonnée ! Les vues sur le lac sont magnifiques. Temps parfait.', 5),
(2, 3, '2024-07-20', '02:15:00', 'Parfait pour une sortie en famille. La cascade est impressionnante après les pluies.', 4),
(3, 5, '2024-08-05', '03:30:00', 'Balade très agréable, idéale pour débuter. Possibilité de se baigner.', 5),
(4, 2, '2024-06-28', '05:30:00', 'Ascension technique mais gratifiante. Vue au sommet exceptionnelle !', 5),
(1, 4, '2024-07-10', '11:00:00', 'Grande traversée exigeante mais inoubliable. Refuges bien placés.', 4),
(5, 6, '2024-08-18', '06:00:00', 'Circuit varié et intéressant. Les grottes valent le détour.', 4),
(2, 7, '2024-09-02', '04:45:00', 'Belle randonnée avec panorama sur le lac du Bourget. Légèrement plus rapide que prévu.', 4),
(4, 1, '2024-09-15', '05:20:00', 'Deuxième fois que je fais cette rando, toujours aussi belle. Couleurs d''automne magnifiques.', 5);

