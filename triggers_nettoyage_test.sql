-- =====================================================================
-- triggers_nettoyage_test.sql : Tests unitaires des 5 triggers (T1 a T5)
-- Executer le fichier entier avec F5 (connexion HOTEL)
-- =====================================================================
SET SERVEROUTPUT ON;

-- =====================================================================
-- TEST 1A (T1 - trg_net_avant_insert) : Refus date de nettoyage passee
-- =====================================================================
BEGIN
    DBMS_OUTPUT.PUT_LINE('--- TEST 1A (T1) : Insertion avec DATE_NETTOYAGE passee ---');
    INSERT INTO NETTOYAGE (NumChambre, DATE_NETTOYAGE, IdEmploye, DemiJournee, NOMBRE_NETTOYAGES, Observation, ETATNET)
    VALUES ('CH-105', TRUNC(SYSDATE) - 1, 6, 'MATIN', 1, 'Test date passee', 'PROGRAMMER');
    DBMS_OUTPUT.PUT_LINE('ECHEC : T1A aurait du bloquer la date passee !');
EXCEPTION
    WHEN OTHERS THEN
        DBMS_OUTPUT.PUT_LINE('SUCCES T1A -> Bloque comme prevu : ' || SQLERRM);
END;
/

-- =====================================================================
-- TEST 1B (T1 - trg_net_avant_insert) : Refus etat initial <> PROGRAMMER
-- =====================================================================
BEGIN
    DBMS_OUTPUT.PUT_LINE('--- TEST 1B (T1) : Insertion directe en etat ENCOURS ---');
    INSERT INTO NETTOYAGE (NumChambre, DATE_NETTOYAGE, IdEmploye, DemiJournee, NOMBRE_NETTOYAGES, Observation, ETATNET)
    VALUES ('CH-105', TRUNC(SYSDATE), 6, 'MATIN', 1, 'Test etat initial', 'ENCOURS');
    DBMS_OUTPUT.PUT_LINE('ECHEC : T1B aurait du imposer PROGRAMMER !');
EXCEPTION
    WHEN OTHERS THEN
        DBMS_OUTPUT.PUT_LINE('SUCCES T1B -> Bloque comme prevu : ' || SQLERRM);
END;
/

-- =====================================================================
-- TEST 1C (T1 - trg_net_avant_insert) : Employe non femme de chambre (Id=1) ou inactif (Id=9)
-- =====================================================================
BEGIN
    DBMS_OUTPUT.PUT_LINE('--- TEST 1C (T1) : Affectation a un employe non eligible (IdEmploye = 1) ---');
    INSERT INTO NETTOYAGE (NumChambre, DATE_NETTOYAGE, IdEmploye, DemiJournee, NOMBRE_NETTOYAGES, Observation, ETATNET)
    VALUES ('CH-105', TRUNC(SYSDATE), 1, 'MATIN', 1, 'Test poste invalide', 'PROGRAMMER');
    DBMS_OUTPUT.PUT_LINE('ECHEC : T1C aurait du bloquer un employe non femme de chambre !');
EXCEPTION
    WHEN OTHERS THEN
        DBMS_OUTPUT.PUT_LINE('SUCCES T1C -> Bloque comme prevu : ' || SQLERRM);
END;
/

-- =====================================================================
-- TEST 2A (T2 - trg_net_modification) : Modification d'un nettoyage ANNULE
-- =====================================================================
BEGIN
    DBMS_OUTPUT.PUT_LINE('--- TEST 2A (T2) : Modification sur nettoyage ANNULE (CH-402) ---');
    UPDATE NETTOYAGE
    SET Observation = 'Tentative modification apres annulation'
    WHERE NumChambre = 'CH-402'
      AND DATE_NETTOYAGE = TRUNC(SYSDATE) + 2;
    DBMS_OUTPUT.PUT_LINE('ECHEC : T2A aurait du bloquer la modification d un nettoyage annule !');
EXCEPTION
    WHEN OTHERS THEN
        DBMS_OUTPUT.PUT_LINE('SUCCES T2A -> Bloque comme prevu : ' || SQLERRM);
END;
/

-- =====================================================================
-- TEST 2B (T2 - trg_net_modification) : Changement d'employe ou demi-journee interdit
-- =====================================================================
BEGIN
    DBMS_OUTPUT.PUT_LINE('--- TEST 2B (T2) : Changement de DemiJournee interdit (CH-104) ---');
    UPDATE NETTOYAGE
    SET DemiJournee = 'APRES_MIDI'
    WHERE NumChambre = 'CH-104'
      AND DATE_NETTOYAGE = TRUNC(SYSDATE)
      AND IdEmploye = 5;
    DBMS_OUTPUT.PUT_LINE('ECHEC : T2B aurait du bloquer le changement de demi-journee !');
EXCEPTION
    WHEN OTHERS THEN
        DBMS_OUTPUT.PUT_LINE('SUCCES T2B -> Bloque comme prevu : ' || SQLERRM);
END;
/

-- =====================================================================
-- TEST 2C (T2 - trg_net_modification) : Modification observation hors jour meme (J+1)
-- =====================================================================
BEGIN
    DBMS_OUTPUT.PUT_LINE('--- TEST 2C (T2) : Modification observation hors jour meme (CH-303 J+1) ---');
    UPDATE NETTOYAGE
    SET Observation = 'Modif veille'
    WHERE NumChambre = 'CH-303'
      AND DATE_NETTOYAGE = TRUNC(SYSDATE) + 1;
    DBMS_OUTPUT.PUT_LINE('ECHEC : T2C aurait du bloquer la modification hors jour meme !');
EXCEPTION
    WHEN OTHERS THEN
        DBMS_OUTPUT.PUT_LINE('SUCCES T2C -> Bloque comme prevu : ' || SQLERRM);
END;
/

-- =====================================================================
-- TEST 3A (T3 - trg_net_etats) : Saut interdit PROGRAMMER -> TERMINER
-- =====================================================================
BEGIN
    DBMS_OUTPUT.PUT_LINE('--- TEST 3A (T3) : Transition interdite PROGRAMMER -> TERMINER (CH-104) ---');
    UPDATE NETTOYAGE
    SET ETATNET = 'TERMINER'
    WHERE NumChambre = 'CH-104'
      AND DATE_NETTOYAGE = TRUNC(SYSDATE)
      AND IdEmploye = 5;
    DBMS_OUTPUT.PUT_LINE('ECHEC : T3A aurait du bloquer PROGRAMMER -> TERMINER !');
EXCEPTION
    WHEN OTHERS THEN
        DBMS_OUTPUT.PUT_LINE('SUCCES T3A -> Bloque comme prevu : ' || SQLERRM);
END;
/

-- =====================================================================
-- TEST 3B (T3 - trg_net_etats) : Passage a ENCOURS hors jour meme (J+1)
-- =====================================================================
BEGIN
    DBMS_OUTPUT.PUT_LINE('--- TEST 3B (T3) : Passage a ENCOURS demain (CH-303 J+1) ---');
    UPDATE NETTOYAGE
    SET ETATNET = 'ENCOURS'
    WHERE NumChambre = 'CH-303'
      AND DATE_NETTOYAGE = TRUNC(SYSDATE) + 1;
    DBMS_OUTPUT.PUT_LINE('ECHEC : T3B aurait du bloquer ENCOURS hors jour meme !');
EXCEPTION
    WHEN OTHERS THEN
        DBMS_OUTPUT.PUT_LINE('SUCCES T3B -> Bloque comme prevu : ' || SQLERRM);
END;
/

-- =====================================================================
-- TEST 3C (T3 - trg_net_etats) : Cycle nominal PROGRAMMER -> ENCOURS -> TERMINER
-- =====================================================================
BEGIN
    DBMS_OUTPUT.PUT_LINE('--- TEST 3C (T3) : Cycle nominal le jour meme sur CH-104 ---');
    UPDATE NETTOYAGE
    SET ETATNET = 'ENCOURS', NOMBRE_NETTOYAGES = 2, Observation = 'Second passage demande'
    WHERE NumChambre = 'CH-104'
      AND DATE_NETTOYAGE = TRUNC(SYSDATE)
      AND IdEmploye = 5;

    UPDATE NETTOYAGE
    SET ETATNET = 'TERMINER'
    WHERE NumChambre = 'CH-104'
      AND DATE_NETTOYAGE = TRUNC(SYSDATE)
      AND IdEmploye = 5;

    DBMS_OUTPUT.PUT_LINE('SUCCES T3C -> Transition PROGRAMMER -> ENCOURS -> TERMINER reussie.');
    ROLLBACK;
END;
/

-- =====================================================================
-- TEST 4 (T4 - trg_net_limite) : Depassement du plafond de 5 chambres (IdEmploye = 5)
-- =====================================================================
BEGIN
    DBMS_OUTPUT.PUT_LINE('--- TEST 4 (T4) : Insertion d une 6e chambre pour employee 5 aujourd hui MATIN ---');
    INSERT INTO NETTOYAGE (NumChambre, DATE_NETTOYAGE, IdEmploye, DemiJournee, NOMBRE_NETTOYAGES, Observation, ETATNET)
    VALUES ('CH-205', TRUNC(SYSDATE), 5, 'MATIN', 1, '6e chambre (doit echouer)', 'PROGRAMMER');
    DBMS_OUTPUT.PUT_LINE('ECHEC : T4 aurait du bloquer la 6e chambre !');
    ROLLBACK;
EXCEPTION
    WHEN OTHERS THEN
        DBMS_OUTPUT.PUT_LINE('SUCCES T4 -> Plafond de 5 chambres respecte : ' || SQLERRM);
        ROLLBACK;
END;
/

-- =====================================================================
-- TEST 5 (T5 - trg_net_no_delete) : Interdiction de DELETE sur NETTOYAGE
-- =====================================================================
BEGIN
    DBMS_OUTPUT.PUT_LINE('--- TEST 5 (T5) : Tentative de suppression physique (DELETE) ---');
    DELETE FROM NETTOYAGE
    WHERE NumChambre = 'CH-303'
      AND DATE_NETTOYAGE = TRUNC(SYSDATE) + 1;
    DBMS_OUTPUT.PUT_LINE('ECHEC : T5 aurait du interdire le DELETE !');
EXCEPTION
    WHEN OTHERS THEN
        DBMS_OUTPUT.PUT_LINE('SUCCES T5 -> Suppression bloquee comme prevu : ' || SQLERRM);
END;
/

ROLLBACK;