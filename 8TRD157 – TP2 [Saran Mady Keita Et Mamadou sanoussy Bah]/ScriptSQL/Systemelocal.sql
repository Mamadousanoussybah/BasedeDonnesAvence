-- ============================================================
-- SCRIPT DE GESTION DES DROITS D’ACCÈS
-- Supprime les utilisateurs s’ils existent et recrée les utilisateurs
-- ============================================================

-- 1️⃣ Suppression des utilisateurs si existent
BEGIN
    EXECUTE IMMEDIATE 'DROP USER C##MSB_ADMIN CASCADE';
EXCEPTION
    WHEN OTHERS THEN
        IF SQLCODE != -01918 THEN  -- Ignore "user does not exist"
            RAISE;
        END IF;
END;
/

BEGIN
    EXECUTE IMMEDIATE 'DROP USER C##MSB_READ CASCADE';
EXCEPTION
    WHEN OTHERS THEN
        IF SQLCODE != -01918 THEN
            RAISE;
        END IF;
END;
/

-- ============================================================
-- 2️⃣ Création de l’utilisateur administrateur
-- ============================================================
CREATE USER C##MSB_ADMIN
IDENTIFIED BY admin123
DEFAULT TABLESPACE users
TEMPORARY TABLESPACE temp
QUOTA UNLIMITED ON users;

GRANT CONNECT, RESOURCE, CREATE SESSION, CREATE TABLE, CREATE VIEW,
      CREATE SEQUENCE, CREATE TRIGGER, CREATE PROCEDURE TO C##MSB_ADMIN;

GRANT UNLIMITED TABLESPACE TO C##MSB_ADMIN;

-- ============================================================
-- 3️⃣ Création de l’utilisateur lecture seule
-- ============================================================
CREATE USER C##MSB_READ
IDENTIFIED BY read123
DEFAULT TABLESPACE users
TEMPORARY TABLESPACE temp
QUOTA 0 ON users;

GRANT CONNECT, CREATE SESSION TO C##MSB_READ;

-- ============================================================
-- 4️⃣ Attribution des droits de lecture sur toutes les tables
-- ============================================================
-- ⚠️ Exécuter après avoir créé les tables dans C##MSB_ADMIN
BEGIN
    FOR t IN (SELECT table_name FROM all_tables WHERE owner = 'C##MSB_ADMIN') LOOP
        EXECUTE IMMEDIATE 'GRANT SELECT ON C##MSB_ADMIN.' || t.table_name || ' TO C##MSB_READ';
    END LOOP;
END;
/

-- ============================================================
-- 5️⃣ Tests à faire
-- ============================================================
-- Connexion comme lecture seule :
-- CONNECT C##MSB_READ/read123
-- Devrait fonctionner :
-- SELECT * FROM C##MSB_ADMIN.COURS;
-- Devrait échouer :
-- INSERT INTO C##MSB_ADMIN.COURS VALUES(...);
