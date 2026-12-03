-- =====================================================================
-- fn_role_courant.sql : retrouve le rôle de l'utilisateur Oracle connecté
-- Principe : le nom de la session Oracle doit être égal au Login de la table UTILISATEUR
-- (les comptes Oracle seront créés à l'étape "rôles et privilèges").
-- Cas particuliers :
--   HOTEL (propriétaire du schéma) -> 'PROPRIETAIRE' : tous les droits (développement, tests, jobs)
--   utilisateur inconnu            -> NULL : aucun droit
-- Exécuter le fichier entier avec F5 (connexion HOTEL).
-- =====================================================================
CREATE OR REPLACE FUNCTION fn_role_courant RETURN VARCHAR2 IS
    v_user VARCHAR2(30) := UPPER(SYS_CONTEXT('USERENV', 'SESSION_USER'));
    v_role UTILISATEUR.ROLE%TYPE;
BEGIN
    IF v_user = 'HOTEL' THEN
        RETURN 'PROPRIETAIRE';
    END IF;
    SELECT ROLE INTO v_role FROM UTILISATEUR WHERE UPPER(Login) = v_user;
    RETURN v_role;
EXCEPTION
    WHEN NO_DATA_FOUND THEN
        RETURN NULL;
END fn_role_courant;
/
