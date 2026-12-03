-- =====================================================================
-- triggers_connexions.sql : alertes sur les instances utilisateurs (connexion et déconnexion)
-- Prérequis : prc_journaliser.sql exécuté, ET ce droit accordé depuis la connexion SYSTEM :
--     GRANT ADMINISTER DATABASE TRIGGER TO HOTEL;
-- Exécuter ensuite le fichier entier avec F5 (connexion HOTEL).
--
-- Pourquoi un trigger sur la BASE ET NON sur le schéma : les futurs comptes du personnel (étape des rôles)
-- se connecteront avec leur propre compte Oracle ; un trigger "ON SCHEMA" ne verrait que les connexions
-- de HOTEL. Le trigger filtre : seules les connexions de HOTEL et des logins de la table UTILISATEUR
-- sont journalisées (pas SYSTEM ni les autres comptes de la base).
--
-- PRECAUTIONS : un trigger de connexion s'exécute pour tous les utilisateurs de la base. Celui-ci est écrit
-- pour ne JAMAIS provoquer d'erreur (toute erreur est ignorée). Si, malgré tout, un utilisateur ne
-- pouvait plus se connecter, se connecter en SYSDBA et exécuter :
--     ALTER TRIGGER HOTEL.trg_alerte_logon DISABLE;
--     ALTER TRIGGER HOTEL.trg_alerte_logoff DISABLE;
-- =====================================================================

CREATE OR REPLACE TRIGGER trg_alerte_logon
AFTER LOGON ON DATABASE
DECLARE
    v_nb NUMBER;
BEGIN
    SELECT COUNT(*) INTO v_nb FROM UTILISATEUR WHERE UPPER(Login) = ORA_LOGIN_USER;
    IF v_nb > 0 OR ORA_LOGIN_USER = 'HOTEL' THEN
        prc_journaliser('LOGON', 'SESSION', 'Connexion de ' || ORA_LOGIN_USER);
    END IF;
EXCEPTION
    WHEN OTHERS THEN
        NULL;
END trg_alerte_logon;
/

CREATE OR REPLACE TRIGGER trg_alerte_logoff
BEFORE LOGOFF ON DATABASE
DECLARE
    v_nb NUMBER;
BEGIN
    SELECT COUNT(*) INTO v_nb FROM UTILISATEUR WHERE UPPER(Login) = ORA_LOGIN_USER;
    IF v_nb > 0 OR ORA_LOGIN_USER = 'HOTEL' THEN
        prc_journaliser('LOGOFF', 'SESSION', 'Deconnexion de ' || ORA_LOGIN_USER);
    END IF;
EXCEPTION
    WHEN OTHERS THEN
        NULL;
END trg_alerte_logoff;
/
