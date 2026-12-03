-- =====================================================================
-- comptes_oracle.sql : crée un compte Oracle par ligne de la table UTILISATEUR
-- Prérequis : roles.sql exécuté ; HOTEL doit posséder le droit CREATE USER.
-- Exécuter le fichier entier avec F5 (connexion HOTEL).
--
-- Principe : le nom du compte Oracle = le Login de la table UTILISATEUR (c'est ce que lit la fonction
-- fn_role_courant), et il reçoit le rôle Oracle correspondant à son ROLE ('ROLE_' + ROLE).
-- Mot de passe de démonstration : <login>#2026  (le même que dans les données du projet).
-- Le script peut être relancé : un compte déjà créé n'est pas recréé, son rôle est simplement (ré)accordé.
-- =====================================================================
SET SERVEROUTPUT ON

DECLARE
    v_existe NUMBER;
    v_login  VARCHAR2(30);
BEGIN
    FOR u IN (SELECT Login, ROLE FROM UTILISATEUR ORDER BY IdUtilisateur) LOOP
        v_login := DBMS_ASSERT.SIMPLE_SQL_NAME(u.Login);      -- refuse tout nom qui ne serait pas un identifiant simple
        SELECT COUNT(*) INTO v_existe FROM all_users WHERE username = UPPER(v_login);
        IF v_existe = 0 THEN
            EXECUTE IMMEDIATE 'CREATE USER ' || v_login || ' IDENTIFIED BY "' || u.Login || '#2026"';
            DBMS_OUTPUT.PUT_LINE('Compte cree   : ' || UPPER(v_login) || ' (' || u.ROLE || ')');
        ELSE
            DBMS_OUTPUT.PUT_LINE('Compte existe : ' || UPPER(v_login) || ' (' || u.ROLE || ')');
        END IF;
        EXECUTE IMMEDIATE 'GRANT ROLE_' || u.ROLE || ' TO ' || v_login;
    END LOOP;
END;
/


SELECT DISTINCT ROLE FROM UTILISATEUR;