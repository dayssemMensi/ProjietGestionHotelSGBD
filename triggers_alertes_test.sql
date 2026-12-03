-- =====================================================================
-- triggers_alertes_test.sql : Test des alertes LMD et LDD
-- Executer avec F5 sous HOTEL
-- =====================================================================
SET SERVEROUTPUT ON;

DECLARE
    v_max_id_avant NUMBER;
    v_nb_alertes   NUMBER;
BEGIN
    SELECT NVL(MAX(IdAlerte), 0) INTO v_max_id_avant FROM JOURNAL_ALERTES;

    -- 1. Test LMD sur CLIENT + ROLLBACK (l'alerte doit survivre au ROLLBACK)
    INSERT INTO CLIENT (IdClt, IdentifiantClt, NomClt, PrenomClt, TelClt, EmailClt)
    VALUES (SEQ_CLIENT.NEXTVAL, 'TEST99999', 'Journal', 'Test', '22112233', 'journal@test.tn');
    ROLLBACK;

    SELECT COUNT(*) INTO v_nb_alertes
    FROM JOURNAL_ALERTES
    WHERE IdAlerte > v_max_id_avant
      AND TypeEvenement = 'INSERT'
      AND Objet = 'CLIENT';

    IF v_nb_alertes = 1 THEN
        DBMS_OUTPUT.PUT_LINE('SUCCES TEST 1 -> Alerte LMD (CLIENT) enregistree et conservee malgre le ROLLBACK.');
    ELSE
        DBMS_OUTPUT.PUT_LINE('ECHEC TEST 1 -> Alerte LMD non trouvee.');
    END IF;
END;
/

-- 2. Test LDD (CREATE et DROP d'une table fictive)
CREATE TABLE TMP_TEST_AUDIT (id NUMBER);
DROP TABLE TMP_TEST_AUDIT PURGE;

-- 3. Affichage des alertes generees pendant ce test
SELECT IdAlerte, Utilisateur, TypeEvenement, Objet, Detail
FROM JOURNAL_ALERTES
WHERE Detail LIKE '%TEST99999%'
   OR Objet LIKE '%TMP_TEST_AUDIT%'
   OR (Objet = 'CLIENT' AND IdAlerte = (SELECT MAX(IdAlerte) FROM JOURNAL_ALERTES WHERE Objet = 'CLIENT'))
ORDER BY IdAlerte;

-- 4. Nettoyage des traces de ce test unitaire
DELETE FROM JOURNAL_ALERTES
WHERE Objet LIKE '%TMP_TEST_AUDIT%'
   OR (Objet = 'CLIENT' AND IdAlerte = (SELECT MAX(IdAlerte) FROM JOURNAL_ALERTES WHERE Objet = 'CLIENT'));
COMMIT;