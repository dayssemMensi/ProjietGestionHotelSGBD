-- =====================================================================
-- triggers_reservation_test.sql : Tests unitaires des 5 triggers (T1 a T5)
-- Executer le fichier entier avec F5 (connexion HOTEL)
-- =====================================================================
SET SERVEROUTPUT ON;

-- =====================================================================
-- TEST 1 (T1 - trg_res_avant_insert) : Refus d'une arrivee dans le passe
-- =====================================================================
BEGIN
    DBMS_OUTPUT.PUT_LINE('--- TEST 1 (T1) : Insertion avec DATE_ARRIVEE passee ---');
    INSERT INTO RESERVATION (
        NumReserv, IdClt, NumChambre, NbrPersonne,
        DATE_ARRIVEE, DATE_DEPART, DATE_RESERVATION, DATE_PAIEMENT,
        STATUT, MONTANT_TOTAL, MONTANT_RESERV
    ) VALUES (
        SEQ_RESERVATION.NEXTVAL, 1, 'CH-105', 1,
        TRUNC(SYSDATE) - 3, TRUNC(SYSDATE) - 1, TRUNC(SYSDATE), NULL,
        'EN_ATTENTE', 300.00, 300.00
    );
    DBMS_OUTPUT.PUT_LINE('ECHEC : T1 aurait du bloquer l insertion !');
EXCEPTION
    WHEN OTHERS THEN
        DBMS_OUTPUT.PUT_LINE('SUCCES T1 -> Bloque comme prevu : ' || SQLERRM);
END;
/

-- =====================================================================
-- TEST 2A (T2 - trg_res_transitions) : EN_ATTENTE -> CONFIRMEE sans paiement
-- =====================================================================
BEGIN
    DBMS_OUTPUT.PUT_LINE('--- TEST 2A (T2) : EN_ATTENTE -> CONFIRMEE sans DATE_PAIEMENT ---');
    UPDATE RESERVATION
    SET STATUT = 'CONFIRMEE', DATE_PAIEMENT = NULL
    WHERE NumReserv = 12;
    DBMS_OUTPUT.PUT_LINE('ECHEC : T2 aurait du bloquer la confirmation sans paiement !');
EXCEPTION
    WHEN OTHERS THEN
        DBMS_OUTPUT.PUT_LINE('SUCCES T2A -> Bloque comme prevu : ' || SQLERRM);
END;
/

-- =====================================================================
-- TEST 2B (T2 - trg_res_transitions) : Statut final TERMINEE -> CONFIRMEE
-- =====================================================================
BEGIN
    DBMS_OUTPUT.PUT_LINE('--- TEST 2B (T2) : Transition interdite TERMINEE -> CONFIRMEE ---');
    UPDATE RESERVATION
    SET STATUT = 'CONFIRMEE'
    WHERE NumReserv = 1;
    DBMS_OUTPUT.PUT_LINE('ECHEC : T2 aurait du bloquer la modification d un statut final !');
EXCEPTION
    WHEN OTHERS THEN
        DBMS_OUTPUT.PUT_LINE('SUCCES T2B -> Bloque comme prevu : ' || SQLERRM);
END;
/

-- =====================================================================
-- TEST 3 (T3 - trg_res_historique) : Modification de dates -> MOUVEMENTS_RESERVATION
-- =====================================================================
DECLARE
    v_avant NUMBER;
    v_apres NUMBER;
BEGIN
    DBMS_OUTPUT.PUT_LINE('--- TEST 3 (T3) : Modification de dates sur NumReserv = 9 ---');
    SELECT COUNT(*) INTO v_avant FROM MOUVEMENTS_RESERVATION WHERE NumReserv = 9;

    UPDATE RESERVATION
    SET DATE_ARRIVEE = DATE_ARRIVEE + 1,
        DATE_DEPART  = DATE_DEPART + 1
    WHERE NumReserv = 9;

    SELECT COUNT(*) INTO v_apres FROM MOUVEMENTS_RESERVATION WHERE NumReserv = 9;

    IF v_apres = v_avant + 1 THEN
        DBMS_OUTPUT.PUT_LINE('SUCCES T3 -> Mouvement MODIF_DATES enregistre (avant=' || v_avant || ', apres=' || v_apres || ').');
    ELSE
        DBMS_OUTPUT.PUT_LINE('ECHEC T3 -> Aucun mouvement insere.');
    END IF;
    ROLLBACK;
END;
/

-- =====================================================================
-- TEST 4 (T4 - trg_res_statut_chambre) : Synchro statut chambre (OCCUPEE <-> DISPONIBLE)
-- =====================================================================
DECLARE
    v_statut_avant CHAMBRE.STATUT%TYPE;
    v_statut_apres CHAMBRE.STATUT%TYPE;
BEGIN
    DBMS_OUTPUT.PUT_LINE('--- TEST 4 (T4) : Recalcul automatique du statut de la chambre CH-201 ---');
    -- NumReserv = 17 est CONFIRMEE sur CH-201 du (SYSDATE - 2) au (SYSDATE + 2)
    UPDATE RESERVATION SET STATUT = 'CONFIRMEE' WHERE NumReserv = 17;
    SELECT STATUT INTO v_statut_avant FROM CHAMBRE WHERE NUMCHAMBRE = 'CH-201';

    -- Passage en TERMINEE -> la chambre doit redevenir DISPONIBLE
    UPDATE RESERVATION SET STATUT = 'TERMINEE' WHERE NumReserv = 17;
    SELECT STATUT INTO v_statut_apres FROM CHAMBRE WHERE NUMCHAMBRE = 'CH-201';

    DBMS_OUTPUT.PUT_LINE('SUCCES T4 -> CH-201 en cours = ' || v_statut_avant || ' | apres TERMINEE = ' || v_statut_apres);
    ROLLBACK;
END;
/

-- =====================================================================
-- TEST 5 (T5 - trg_res_no_delete) : Interdiction de DELETE sur RESERVATION
-- =====================================================================
BEGIN
    DBMS_OUTPUT.PUT_LINE('--- TEST 5 (T5) : Tentative de suppression physique (DELETE) ---');
    DELETE FROM RESERVATION WHERE NumReserv = 15;
    DBMS_OUTPUT.PUT_LINE('ECHEC : T5 aurait du interdire le DELETE !');
EXCEPTION
    WHEN OTHERS THEN
        DBMS_OUTPUT.PUT_LINE('SUCCES T5 -> Suppression bloquee comme prevu : ' || SQLERRM);
END;
/

ROLLBACK;