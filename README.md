# RandoLib — Base de données pour la gestion de randonnées organisées

Projet de conception et d'implémentation d'une base de données relationnelle MySQL, réalisé dans le cadre du cours NF16, par **Yves Chekoua** et **Francky Fotio**.

## Sujet

L'association **RandoLib** souhaite gérer son activité de randonnées organisées : les randonnées proposées, les points d'intérêt visités, les randonneurs inscrits, les équipements recommandés et les participations des randonneurs.

Le projet couvre l'ensemble du cycle de développement d'une base de données relationnelle :

1. **Analyse et modélisation du besoin** (modèle entité-association)
2. **Traduction en modèle relationnel**
3. **Création de la base sous MySQL**
4. **Remplissage de la base avec des données fictives**
5. **Création d'objets base de données** (fonction, trigger, procédure stockée, événement, vue)

### Règles métier à respecter

- Une randonnée a un nom, une description, un type (boucle, aller-retour, traversée), une distance, un dénivelé, une durée estimée, un lieu de départ et d'arrivée, et un niveau de difficulté (facile, moyenne, difficile).
- Chaque randonnée passe par un ou plusieurs points d'intérêt (belvédère, sommet, cascade, refuge, etc.) dans un ordre donné.
- Des équipements sont recommandés pour chaque randonnée (certains sont obligatoires).
- Des randonneurs s'inscrivent et participent à une ou plusieurs randonnées.
- À l'issue de chaque participation, on note la date, la durée réelle, un commentaire et une note (de 1 à 5).
- Un randonneur peut participer plusieurs fois à une même randonnée.

### Objets base de données à implémenter

Pour chaque objet : sa fonction dans le projet, les données utilisées, et les commandes permettant de l'exécuter.

- Fonction
- Trigger
- Procédure stockée avec curseur
- Événement
- Vue

## Structure du projet

```
RandoLib-NF16/
├── modelisation/
│   ├── modele_EA_RandoLib.png      Modèle entité-association (cardinalités, identifiants)
│   └── looping_randolib.png        Modèle réalisé avec l'outil Looping
├── sql/
│   ├── 01_creation_tables.sql      Script de création des tables (modèle relationnel)
│   ├── 02_insertion_donnees.sql    Script d'insertion de données fictives
│   └── 03_export_final.sql         Export complet de la base finale (tables, données, objets BD)
└── docs/
    ├── objets_base_de_donnees.md   Documentation des 5 objets BD (fonction, trigger, procédure, événement, vue)
    └── documentation_objets_bd.pdf Version illustrée (captures d'écran des tests)
```

## Modèle entité-association

Le modèle E/A a été réalisé avec l'outil [Looping](https://www.looping-mcd.fr/), en respectant les cardinalités, les identifiants et les contraintes métier énoncées ci-dessus.

![Modèle E/A RandoLib](modelisation/modele_EA_RandoLib.png)

## Base de données

- **Création des tables** : [sql/01_creation_tables.sql](sql/01_creation_tables.sql) — traduction du modèle E/A en modèle relationnel, avec toutes les contraintes (clés primaires, clés étrangères).
- **Données fictives** : [sql/02_insertion_donnees.sql](sql/02_insertion_donnees.sql) — jeu de données couvrant randonneurs, randonnées, points d'intérêt, équipements et participations.
- **Export final** : [sql/03_export_final.sql](sql/03_export_final.sql) — export complet de la base de données obtenue (structure, données, et objets base de données).

## Objets base de données

Cinq objets ont été créés pour automatiser des tâches et garantir l'intégrité des données :

| Nom | Type | Objectif |
|---|---|---|
| `calculer_age_randonneur` | Fonction | Calculer l'âge d'un randonneur à partir de sa date de naissance |
| `verifier_note_participation` | Trigger | Garantir que toute note de participation est comprise entre 1 et 5 |
| `generer_rapport_randonnees` | Procédure stockée (curseur) | Produire un rapport statistique sur toutes les randonnées |
| `nettoyer_anciennes_participations` | Événement | Archiver mensuellement les participations de plus de 5 ans |
| `vue_randonnees_populaires` | Vue | Donner une vue agrégée des randonnées les plus populaires |

Détails complets (fonctionnement, code, tests) : [docs/objets_base_de_donnees.md](docs/objets_base_de_donnees.md).
