-- ============================================================
-- INSERTION DES DONNEES
-- ============================================================

-- Départements
INSERT INTO DEPARTEMENT VALUES ('INF', 'Informatique', '123 rue Tech');
INSERT INTO DEPARTEMENT VALUES ('MAT', 'Mathématiques', '456 rue Logique');

-- Cours
INSERT INTO COURS VALUES ('INF101', 'Intro à la prog', 3, 'INF');
INSERT INTO COURS VALUES ('INF102', 'Structures de données', 3, 'INF');
INSERT INTO COURS VALUES ('INF103', 'BD relationnelles', 3, 'INF');
INSERT INTO COURS VALUES ('INF104', 'Web dynamique', 3, 'INF');
INSERT INTO COURS VALUES ('INF105', 'Systèmes d’exploitation', 3, 'INF');

INSERT INTO COURS VALUES ('MAT101', 'Algèbre linéaire', 3, 'MAT');
INSERT INTO COURS VALUES ('MAT102', 'Analyse 1', 3, 'MAT');
INSERT INTO COURS VALUES ('MAT103', 'Probabilités', 3, 'MAT');
INSERT INTO COURS VALUES ('MAT104', 'Statistiques', 3, 'MAT');
INSERT INTO COURS VALUES ('MAT105', 'Logique mathématique', 3, 'MAT');

-- Enseignants
INSERT INTO PERSONNE VALUES (1, 'Tremblay', 'Luc', TO_DATE('1980-05-12','YYYY-MM-DD'), 'G7H 2B1', 'M');
INSERT INTO ENSEIGNANT VALUES (1, 'Professeur');

INSERT INTO PERSONNE VALUES (2, 'Gagnon', 'Marie', TO_DATE('1975-03-22','YYYY-MM-DD'), 'G7H 3C2', 'F');
INSERT INTO ENSEIGNANT VALUES (2, 'Chargée de cours');

INSERT INTO PERSONNE VALUES (3, 'Roy', 'Jean', TO_DATE('1982-11-08','YYYY-MM-DD'), 'G7H 4D3', 'M');
INSERT INTO ENSEIGNANT VALUES (3, 'Professeur');

INSERT INTO PERSONNE VALUES (4, 'Lavoie', 'Sophie', TO_DATE('1988-07-15','YYYY-MM-DD'), 'G7H 5E4', 'F');
INSERT INTO ENSEIGNANT VALUES (4, 'Chargée de cours');

-- Association enseignants-cours
INSERT INTO COURSENSEIGNE VALUES ('INF101', 1, 'Automne', 2025);
INSERT INTO COURSENSEIGNE VALUES ('INF102', 2, 'Automne', 2025);
INSERT INTO COURSENSEIGNE VALUES ('MAT101', 3, 'Automne', 2025);
INSERT INTO COURSENSEIGNE VALUES ('MAT102', 4, 'Automne', 2025);
