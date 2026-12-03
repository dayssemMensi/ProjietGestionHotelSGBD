-- =====================================================================
-- triggers_controles.sql : contrôles des clients et des employés
-- Prérequis : pkg_messages.sql et fonctions_controles.sql déjà exécutés.
-- Exécuter le fichier entier avec F5 (connexion HOTEL).
--
-- Règles du sujet appliquées ici :
--   Clients  : format du téléphone et de l'e-mail vérifié avant l'ajout ou la modification ;
--              le même client ne peut pas être ajouté plusieurs fois (vérifié à l'insertion).
--   Employés : format du téléphone et de l'e-mail vérifié avant l'ajout ou la modification.
--              (Login et mot de passe obligatoires : contraintes NOT NULL de la table UTILISATEUR.)
-- Les trigger "normalisent" aussi les valeurs saisies : identifiant en majuscules sans espaces,
-- e-mail en minuscules sans espaces. Ainsi 'ab12 ' et 'AB12' sont reconnus comme le même client.
-- =====================================================================

-------------------------------- CLIENT ----------------------------------
CREATE OR REPLACE TRIGGER trg_client_controles
BEFORE INSERT OR UPDATE ON CLIENT
FOR EACH ROW
BEGIN
    -- normalisation
    :NEW.IdentifiantClt := UPPER(TRIM(:NEW.IdentifiantClt));
    :NEW.EmailClt       := LOWER(TRIM(:NEW.EmailClt));
    :NEW.TelClt         := TRIM(:NEW.TelClt);

    -- formats
    IF fn_tel_valide(:NEW.TelClt) = 0 THEN
        pkg_messages.erreur(pkg_messages.c_tel_invalide);
    END IF;
    IF fn_email_valide(:NEW.EmailClt) = 0 THEN
        pkg_messages.erreur(pkg_messages.c_email_invalide);
    END IF;

    -- doublon : même identifiant officiel qu'un autre client déjà enregistré
    IF :NEW.IdentifiantClt IS NOT NULL
       AND fn_client_existe(:NEW.IdentifiantClt, :NEW.IdClt) > 0 THEN
        pkg_messages.erreur(pkg_messages.c_client_doublon);
    END IF;
END trg_client_controles;
/

-------------------------------- EMPLOYE ---------------------------------
CREATE OR REPLACE TRIGGER trg_employe_controles
BEFORE INSERT OR UPDATE ON EMPLOYE
FOR EACH ROW
BEGIN
    -- normalisation
    :NEW.EmailEmp := LOWER(TRIM(:NEW.EmailEmp));
    :NEW.TelEmp   := TRIM(:NEW.TelEmp);

    -- formats
    IF fn_tel_valide(:NEW.TelEmp) = 0 THEN
        pkg_messages.erreur(pkg_messages.c_tel_invalide);
    END IF;
    IF fn_email_valide(:NEW.EmailEmp) = 0 THEN
        pkg_messages.erreur(pkg_messages.c_email_invalide);
    END IF;
END trg_employe_controles;
/
