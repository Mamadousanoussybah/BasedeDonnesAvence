-- ==========================================================
-- 1️⃣ Séquence pour générer NoDA automatiquement
-- ==========================================================

BEGIN
    -- Supprimer l'ancienne séquence si elle existe
    EXECUTE IMMEDIATE 'DROP SEQUENCE seq_etudiant';
EXCEPTION
    WHEN OTHERS THEN
        IF SQLCODE != -2289 THEN  -- ignore "sequence does not exist"
            RAISE;
        END IF;
END;
/

-- Créer la séquence
CREATE SEQUENCE seq_etudiant
    START WITH 1000
    INCREMENT BY 1
/

-- ==========================================================
-- 2️⃣ Procédure pour ajouter un étudiant
-- ==========================================================

CREATE OR REPLACE PROCEDURE p_AjoutEtudiant (
    p_NoPP NUMBER,
    p_CodeGroupe VARCHAR2,
    p_MoyenneGenerale NUMBER
) AS
BEGIN
    INSERT INTO ETUDIANT (NoDA, NoPP, CodeGroupe, MoyenneGenerale)
    VALUES (seq_etudiant.NEXTVAL, p_NoPP, p_CodeGroupe, p_MoyenneGenerale);
    COMMIT;
END;
/

-- Exemple d'utilisation :
-- EXEC p_AjoutEtudiant(1, 'G1', 85);

-- ==========================================================
-- 3️⃣ Contrainte REGEXP_LIKE sur le code postal
-- ==========================================================

BEGIN
    -- Supprimer l'ancienne contrainte si elle existe
    EXECUTE IMMEDIATE 'ALTER TABLE PERSONNE DROP CONSTRAINT chk_codepostal_format';
EXCEPTION
    WHEN OTHERS THEN
        IF SQLCODE != -2443 THEN  -- ignore "constraint does not exist"
            RAISE;
        END IF;
END;
/

-- Ajouter la nouvelle contrainte
ALTER TABLE PERSONNE
    ADD CONSTRAINT chk_codepostal_format
    CHECK (REGEXP_LIKE(CodePostal, '^[A-Z][0-9][A-Z] [0-9][A-Z][0-9]$'))
/
