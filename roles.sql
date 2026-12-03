-- =====================================================================
-- roles.sql : les 3 rôles Oracle et leurs privilèges
-- Prérequis : vues.sql et les trois packages exécutés ; HOTEL doit posséder les droits CREATE ROLE
-- et CREATE SESSION WITH ADMIN OPTION.
-- Exécuter le fichier entier avec F5 (connexion HOTEL).
-- =====================================================================

-------------------------------- Création des rôles ----------------------
DECLARE
    PROCEDURE creer_role(p_nom VARCHAR2) IS
    BEGIN
        EXECUTE IMMEDIATE 'CREATE ROLE ' || p_nom;
    EXCEPTION
        WHEN OTHERS THEN
            IF SQLCODE <> -1921 THEN      -- -1921 : le rôle existe déjà
                RAISE;
            END IF;
    END creer_role;
BEGIN
    creer_role('ROLE_RECEPTIONNISTE');
    creer_role('ROLE_CHEF_PERSONNEL');
    creer_role('ROLE_FEMME_DE_CHAMBRE');
END;
/

-------------------------------- Connexion à la base ---------------------
GRANT CREATE SESSION TO ROLE_RECEPTIONNISTE;
GRANT CREATE SESSION TO ROLE_CHEF_PERSONNEL;
GRANT CREATE SESSION TO ROLE_FEMME_DE_CHAMBRE;

-------------------------------- Réceptionniste --------------------------
GRANT EXECUTE ON PKG_RESERVATION          TO ROLE_RECEPTIONNISTE;
GRANT EXECUTE ON PKG_NETTOYAGE            TO ROLE_RECEPTIONNISTE;
GRANT SELECT  ON V_RESERVATIONS_RECEPTION TO ROLE_RECEPTIONNISTE;
GRANT SELECT  ON V_PLANNING_NETTOYAGE     TO ROLE_RECEPTIONNISTE;
GRANT SELECT  ON V_NOTIFICATIONS          TO ROLE_RECEPTIONNISTE;

-------------------------------- Chef du personnel -----------------------
GRANT EXECUTE ON PKG_RESERVATION          TO ROLE_CHEF_PERSONNEL;
GRANT EXECUTE ON PKG_NETTOYAGE            TO ROLE_CHEF_PERSONNEL;
GRANT EXECUTE ON PKG_CHAMBRE              TO ROLE_CHEF_PERSONNEL;
GRANT SELECT  ON V_CHAMBRES_CONSULTATION  TO ROLE_CHEF_PERSONNEL;
GRANT SELECT  ON V_RESERVATIONS_RECEPTION TO ROLE_CHEF_PERSONNEL;
GRANT SELECT  ON V_PLANNING_NETTOYAGE     TO ROLE_CHEF_PERSONNEL;
GRANT SELECT  ON V_NOTIFICATIONS          TO ROLE_CHEF_PERSONNEL;
GRANT SELECT  ON V_PERSONNEL              TO ROLE_CHEF_PERSONNEL;
GRANT SELECT  ON V_ALERTES_DONNEES        TO ROLE_CHEF_PERSONNEL;
GRANT SELECT  ON V_ALERTES_STRUCTURE      TO ROLE_CHEF_PERSONNEL;
GRANT SELECT  ON V_ALERTES_CONNEXIONS     TO ROLE_CHEF_PERSONNEL;

-------------------------------- Femme de chambre ------------------------
GRANT EXECUTE ON PKG_NETTOYAGE            TO ROLE_FEMME_DE_CHAMBRE;
GRANT EXECUTE ON PKG_CHAMBRE              TO ROLE_FEMME_DE_CHAMBRE;
GRANT SELECT  ON V_MES_NETTOYAGES         TO ROLE_FEMME_DE_CHAMBRE;
GRANT SELECT  ON V_CHAMBRES_CONSULTATION  TO ROLE_FEMME_DE_CHAMBRE;







SELECT role FROM dba_roles
WHERE role IN ('ROLE_RECEPTIONNISTE', 'ROLE_CHEF_PERSONNEL', 'ROLE_FEMME_DE_CHAMBRE');

SELECT grantee, table_name, privilege
FROM user_tab_privs
WHERE grantee IN ('ROLE_RECEPTIONNISTE', 'ROLE_CHEF_PERSONNEL', 'ROLE_FEMME_DE_CHAMBRE')
ORDER BY grantee, privilege, table_name;



