/******************************************************************************************
 TRIGGER POSTGRESQL
 LISTE DES ÉTUDIANTS ÂGÉS DE PLUS DE 30 ANS
 Compatible PostgreSQL 11+
******************************************************************************************/

------------------------------------------------------------
-- 1. TABLE DES ÉTUDIANTS
------------------------------------------------------------

DROP TABLE IF EXISTS etudiant CASCADE;

CREATE TABLE etudiant
(
    id_etudiant SERIAL PRIMARY KEY,
    nom VARCHAR(100) NOT NULL,
    prenom VARCHAR(100) NOT NULL,
    date_naissance DATE NOT NULL,
    sexe VARCHAR(10),
    filiere VARCHAR(100),
    niveau VARCHAR(50),
    date_inscription TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

------------------------------------------------------------
-- 2. TABLE D'AUDIT
------------------------------------------------------------

DROP TABLE IF EXISTS audit_etudiant_30ans;

CREATE TABLE audit_etudiant_30ans
(
    id_audit SERIAL PRIMARY KEY,
    id_etudiant INT,
    nom_complet VARCHAR(250),
    age INT,
    date_detection TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    utilisateur VARCHAR(100),
    operation VARCHAR(20)
);

------------------------------------------------------------
-- 3. FONCTION DU TRIGGER
------------------------------------------------------------

CREATE OR REPLACE FUNCTION verifier_age_etudiant()
RETURNS TRIGGER
AS $$
DECLARE
    age_etudiant INT;
BEGIN

    -- Calcul de l'âge
    age_etudiant :=
        DATE_PART('year', AGE(CURRENT_DATE, NEW.date_naissance));

    -- Si l'étudiant a plus de 30 ans
    IF age_etudiant > 30 THEN

        INSERT INTO audit_etudiant_30ans
        (
            id_etudiant,
            nom_complet,
            age,
            date_detection,
            utilisateur,
            operation
        )
        VALUES
        (
            NEW.id_etudiant,
            NEW.nom || ' ' || NEW.prenom,
            age_etudiant,
            CURRENT_TIMESTAMP,
            CURRENT_USER,
            TG_OP
        );

    END IF;

    RETURN NEW;

END;
$$
LANGUAGE plpgsql;

------------------------------------------------------------
-- 4. CRÉATION DU TRIGGER
------------------------------------------------------------

CREATE TRIGGER trg_verifier_age
AFTER INSERT OR UPDATE
ON etudiant
FOR EACH ROW
EXECUTE FUNCTION verifier_age_etudiant();

------------------------------------------------------------
-- 5. DONNÉES DE TEST
------------------------------------------------------------

INSERT INTO etudiant
(nom, prenom, date_naissance, sexe, filiere, niveau)
VALUES
('Mukeba','Jean','1988-05-10','M','Informatique','L3'),
('Kasongo','Paul','2003-09-18','M','Mathématiques','L2'),
('Kabeya','Grace','1990-01-25','F','Médecine','M2'),
('Bahati','Aline','1999-07-15','F','Droit','L3'),
('Mugisha','Eric','1985-11-08','M','Économie','M1');

------------------------------------------------------------
-- 6. AFFICHER LES ÉTUDIANTS AYANT PLUS DE 30 ANS
------------------------------------------------------------

SELECT
    id_etudiant,
    nom,
    prenom,
    DATE_PART('year', AGE(CURRENT_DATE, date_naissance)) AS age,
    filiere,
    niveau
FROM etudiant
WHERE DATE_PART('year', AGE(CURRENT_DATE, date_naissance)) > 30
ORDER BY age DESC;

------------------------------------------------------------
-- 7. CONSULTER L'AUDIT
------------------------------------------------------------

SELECT *
FROM audit_etudiant_30ans
ORDER BY date_detection DESC;