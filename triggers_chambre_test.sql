-- =====================================================================
-- triggers_chambre_test.sql : Tests unitaires des 4 triggers (T1 a T4)
-- Executer le fichier entier avec F5 (connexion HOTEL)
-- =====================================================================
SET SERVEROUTPUT ON;

-- =====================================================================
-- TEST 1A (T1 - trg_chambre_controles) : Capacite <= 0 refusee
-- =====================================================================
BEGIN
    DBMS_OUTPUT.PUT_LINE('--- TEST 1A (T1) : Insertion chambre avec capacite <= 0 ---');
    INSERT INTO CHAMBRE (NUMCHAMBRE, TYPECHAMBRE, CAPACITE, POSITIONMER, PRIX_NUIT, STATUT)
    VALUES ('CH-999', 'SIMPLE', 0, 'VUE_MER', 120.00, 'DISPONIBLE');
    DBMS_OUTPUT.PUT_LINE('ECHEC : T1A aurait du bloquer une capacite <= 0 !');
EXCEPTION
    WHEN OTHERS THEN
        DBMS_OUTPUT.PUT_LINE('SUCCES T1A -> Bloque comme prevu : ' || SQLERRM);
END;
/

-- =====================================================================
-- TEST 1B (T1 - trg_chambre_controles) : Prix nuit < 0 refuse
-- =====================================================================
BEGIN
    DBMS_OUTPUT.PUT_LINE('--- TEST 1B (T1) : Mise a jour PRIX_NUIT < 0 sur CH-101 ---');
    UPDATE CHAMBRE
    SET PRIX_NUIT = -50
    WHERE NUMCHAMBRE = 'CH-101';
    DBMS_OUTPUT.PUT_LINE('ECHEC : T1B aurait du bloquer un prix negatif !');
EXCEPTION
    WHEN OTHERS THEN
        DBMS_OUTPUT.PUT_LINE('SUCCES T1B -> Bloque comme prevu : ' || SQLERRM);
END;
/

-- =====================================================================
-- TEST 1C (T1 - trg_chambre_controles) : PositionMer invalide refusee
-- =====================================================================
BEGIN
    DBMS_OUTPUT.PUT_LINE('--- TEST 1C (T1) : Mise a jour PositionMer invalide sur CH-101 ---');
    UPDATE CHAMBRE
    SET POSITIONMER = 'BORD_PISCINE'
    WHERE NUMCHAMBRE = 'CH-101';
    DBMS_OUTPUT.PUT_LINE('ECHEC : T1C aurait du bloquer une position mer invalide !');
EXCEPTION
    WHEN OTHERS THEN
        DBMS_OUTPUT.PUT_LINE('SUCCES T1C -> Bloque comme prevu : ' || SQLERRM);
END;
/

-- =====================================================================
-- TEST 2 (T2 - trg_chambre_statut) : Changement manuel de statut interdit
-- =====================================================================
BEGIN
    DBMS_OUTPUT.PUT_LINE('--- TEST 2 (T2) : Changement manuel STATUT DISPONIBLE -> OCCUPEE (CH-101) ---');
    UPDATE CHAMBRE
    SET STATUT = 'OCCUPEE'
    WHERE NUMCHAMBRE = 'CH-101';
    DBMS_OUTPUT.PUT_LINE('ECHEC : T2 aurait du bloquer le changement manuel de statut !');
EXCEPTION
    WHEN OTHERS THEN
        DBMS_OUTPUT.PUT_LINE('SUCCES T2 -> Changement manuel bloque comme prevu : ' || SQLERRM);
END;
/

-- =====================================================================
-- TEST 3 (T3 - trg_chambre_no_delete) : Interdiction de DELETE sur CHAMBRE
-- =====================================================================
BEGIN
    DBMS_OUTPUT.PUT_LINE('--- TEST 3 (T3) : Tentative de suppression physique de CH-105 ---');
    DELETE FROM CHAMBRE
    WHERE NUMCHAMBRE = 'CH-105';
    DBMS_OUTPUT.PUT_LINE('ECHEC : T3 aurait du interdire la suppression d une chambre !');
EXCEPTION
    WHEN OTHERS THEN
        DBMS_OUTPUT.PUT_LINE('SUCCES T3 -> Suppression bloquee comme prevu : ' || SQLERRM);
END;
/

-- =====================================================================
-- TEST 4 (T4 - trg_ce_minimum) : Interdiction de retirer le dernier equipement
-- =====================================================================
DECLARE
    v_chambre CHAMBRE_EQUIPEMENT.NUMCHAMBRE%TYPE;
BEGIN
    DBMS_OUTPUT.PUT_LINE('--- TEST 4 (T4) : Suppression de tous les equipements d une chambre ---');
    SELECT MIN(NUMCHAMBRE) INTO v_chambre FROM CHAMBRE_EQUIPEMENT;

    DELETE FROM CHAMBRE_EQUIPEMENT
    WHERE NUMCHAMBRE = v_chambre;

    DBMS_OUTPUT.PUT_LINE('ECHEC : T4 aurait du bloquer la suppression du dernier equipement !');
    ROLLBACK;
EXCEPTION
    WHEN OTHERS THEN
        DBMS_OUTPUT.PUT_LINE('SUCCES T4 -> Suppression bloquee comme prevu (' || v_chambre || ') : ' || SQLERRM);
        ROLLBACK;
END;
/

ROLLBACK;