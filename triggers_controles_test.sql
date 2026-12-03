-- =====================================================================
-- triggers_controles_test.sql : Tests unitaires CLIENT et EMPLOYE
-- Executer le fichier entier avec F5 (connexion HOTEL)
-- =====================================================================
SET SERVEROUTPUT ON;

-- =====================================================================
-- TEST 1 (trg_client_controles) : Telephone tunisien invalide refuse
-- =====================================================================
BEGIN
    DBMS_OUTPUT.PUT_LINE('--- TEST 1 : Insertion client avec telephone invalide (11223344) ---');
    INSERT INTO CLIENT (IdClt, IdentifiantClt, NomClt, PrenomClt, TelClt, EmailClt)
    VALUES (SEQ_CLIENT.NEXTVAL, 'CIN99901', 'Test', 'Tel', '11223344', 'test@mail.tn');
    DBMS_OUTPUT.PUT_LINE('ECHEC : aurait du bloquer le telephone invalide !');
EXCEPTION
    WHEN OTHERS THEN
        DBMS_OUTPUT.PUT_LINE('SUCCES TEST 1 -> Bloque comme prevu : ' || SQLERRM);
END;
/

-- =====================================================================
-- TEST 2 (trg_client_controles) : Format e-mail invalide refuse
-- =====================================================================
BEGIN
    DBMS_OUTPUT.PUT_LINE('--- TEST 2 : Insertion client avec e-mail invalide ---');
    INSERT INTO CLIENT (IdClt, IdentifiantClt, NomClt, PrenomClt, TelClt, EmailClt)
    VALUES (SEQ_CLIENT.NEXTVAL, 'CIN99902', 'Test', 'Email', '+21622334455', 'email_sans_arobase.tn');
    DBMS_OUTPUT.PUT_LINE('ECHEC : aurait du bloquer l e-mail invalide !');
EXCEPTION
    WHEN OTHERS THEN
        DBMS_OUTPUT.PUT_LINE('SUCCES TEST 2 -> Bloque comme prevu : ' || SQLERRM);
END;
/

-- =====================================================================
-- TEST 3 (trg_client_controles) : Normalisation + blocage de doublon
-- =====================================================================
DECLARE
    v_ident_existant CLIENT.IdentifiantClt%TYPE;
    v_id_test        CLIENT.IdClt%TYPE;
    v_email_norm     CLIENT.EmailClt%TYPE;
BEGIN
    DBMS_OUTPUT.PUT_LINE('--- TEST 3 : Normalisation saisie et detection de doublon client ---');
    SELECT IdentifiantClt INTO v_ident_existant FROM CLIENT WHERE ROWNUM = 1;

    -- 3A : Insertion valide avec espaces et minuscules/majuscules melangees
    v_id_test := SEQ_CLIENT.NEXTVAL;
    INSERT INTO CLIENT (IdClt, IdentifiantClt, NomClt, PrenomClt, TelClt, EmailClt)
    VALUES (v_id_test, '  ab998877  ', 'Ben Ali', 'Sami', ' 55112233 ', '  SAMI.TEST@GMAIL.COM  ');

    SELECT EmailClt INTO v_email_norm FROM CLIENT WHERE IdClt = v_id_test;
    DBMS_OUTPUT.PUT_LINE('SUCCES TEST 3A -> Email normalise en base : ' || v_email_norm);

    -- 3B : Tentative d insertion d un doublon (meme identifiant en minuscules avec espaces)
    BEGIN
        INSERT INTO CLIENT (IdClt, IdentifiantClt, NomClt, PrenomClt, TelClt, EmailClt)
        VALUES (SEQ_CLIENT.NEXTVAL, '  ' || LOWER(v_ident_existant) || ' ', 'Autre', 'Client', '98112233', 'autre@mail.tn');
        DBMS_OUTPUT.PUT_LINE('ECHEC : aurait du bloquer le doublon client !');
    EXCEPTION
        WHEN OTHERS THEN
            DBMS_OUTPUT.PUT_LINE('SUCCES TEST 3B -> Doublon bloque comme prevu : ' || SQLERRM);
    END;

    ROLLBACK;
END;
/

-- =====================================================================
-- TEST 4 (trg_employe_controles) : Telephone ou e-mail employe invalide
-- =====================================================================
BEGIN
    DBMS_OUTPUT.PUT_LINE('--- TEST 4 : Mise a jour employe avec telephone invalide ---');
    UPDATE EMPLOYE
    SET TelEmp = '00123456'
    WHERE IdEmploye = 1;
    DBMS_OUTPUT.PUT_LINE('ECHEC : aurait du bloquer le telephone employe invalide !');
EXCEPTION
    WHEN OTHERS THEN
        DBMS_OUTPUT.PUT_LINE('SUCCES TEST 4 -> Bloque comme prevu : ' || SQLERRM);
END;
/

ROLLBACK;