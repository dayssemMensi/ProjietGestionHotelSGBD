-- =====================================================================
-- fonctions_controles.sql : fonctions utilisées par les triggers de contrôle
-- Exécuter le fichier entier avec F5 (connexion HOTEL).
-- Les formats sont définis ICI, une seule fois, pour les clients et les employés.
-- =====================================================================

-------------------------------- format du téléphone ---------------------
-- Valide : vide (champ facultatif), ou numéro tunisien à 8 chiffres commençant par 2, 3, 4, 5, 7 ou 9,
-- avec ou sans le préfixe +216. Renvoie 1 (valide) ou 0 (invalide).
CREATE OR REPLACE FUNCTION fn_tel_valide(p_tel VARCHAR2) RETURN NUMBER IS
    v_ok NUMBER;
BEGIN
    IF p_tel IS NULL THEN
        RETURN 1;
    END IF;
    SELECT CASE WHEN REGEXP_LIKE(p_tel, '^(\+216)?[2-579][0-9]{7}$') THEN 1 ELSE 0 END
      INTO v_ok FROM dual;
    RETURN v_ok;
END fn_tel_valide;
/

-------------------------------- format de l'e-mail ----------------------
-- Valide : vide (champ facultatif), ou adresse de la forme nom@domaine.extension.
CREATE OR REPLACE FUNCTION fn_email_valide(p_email VARCHAR2) RETURN NUMBER IS
    v_ok NUMBER;
BEGIN
    IF p_email IS NULL THEN
        RETURN 1;
    END IF;
    SELECT CASE WHEN REGEXP_LIKE(p_email, '^[A-Za-z0-9._%+-]+@[A-Za-z0-9.-]+\.[A-Za-z]{2,}$') THEN 1 ELSE 0 END
      INTO v_ok FROM dual;
    RETURN v_ok;
END fn_email_valide;
/

-------------------------------- doublon de client -----------------------
-- Nombre d'AUTRES clients déjà enregistrés avec le même identifiant officiel.
-- Transaction autonome : un trigger ligne par ligne ne peut pas relire sa propre table (ORA-04091),
-- alors que cette fonction lit les données déjà validées (COMMIT). Un doublon encore non validé dans la
-- même transaction est de toute façon refusé par la contrainte UNIQUE.
CREATE OR REPLACE FUNCTION fn_client_existe(p_identifiant VARCHAR2, p_idclt NUMBER) RETURN NUMBER IS
    PRAGMA AUTONOMOUS_TRANSACTION;
    v_nb NUMBER;
BEGIN
    SELECT COUNT(*) INTO v_nb
      FROM CLIENT
     WHERE IdentifiantClt = p_identifiant
       AND (p_idclt IS NULL OR IdClt <> p_idclt);
    ROLLBACK;
    RETURN v_nb;
END fn_client_existe;
/
