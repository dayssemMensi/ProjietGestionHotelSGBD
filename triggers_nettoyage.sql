-- =====================================================================
-- triggers_nettoyage.sql : les 5 triggers du cas "Gestion du nettoyage"
-- Prérequis : pkg_messages.sql (version à 31 codes) et pkg_nettoyage.sql déjà exécutés.
-- Exécuter le fichier entier avec F5 (connexion HOTEL).
-- IMPORTANT : ces triggers imposent qu'un nettoyage commence à l'état PROGRAMMER et à une date
-- non passée. Pour recharger le jeu de données (donnees.sql), il faut donc le faire AVANT de créer
-- ces triggers (ordre : reset, sequences, tables, donnees, packages, triggers).
-- Aucun trigger ne fait de COMMIT.
-- =====================================================================

-------------------------------- T1 : contrôles à l'insertion ------------------
-- - la date de nettoyage n'est pas dans le passé
-- - un nettoyage commence à l'état PROGRAMMER (ordre : PROGRAMMER, ENCOURS, TERMINER)
-- - l'employé doit être une femme de chambre en service (active)
CREATE OR REPLACE TRIGGER trg_net_avant_insert
BEFORE INSERT ON NETTOYAGE
FOR EACH ROW
DECLARE
    v_poste  EMPLOYE.POSTE%TYPE;
    v_statut EMPLOYE.STATUT%TYPE;
BEGIN
    IF :NEW.DATE_NETTOYAGE < TRUNC(SYSDATE) THEN
        pkg_messages.erreur(pkg_messages.c_date_nettoyage_passee);
    END IF;
    IF :NEW.EtatNet <> 'PROGRAMMER' THEN
        pkg_messages.erreur(pkg_messages.c_etat_interdit, 'un nettoyage commence a l''etat PROGRAMMER');
    END IF;
    BEGIN
        SELECT POSTE, STATUT INTO v_poste, v_statut FROM EMPLOYE WHERE IdEmploye = :NEW.IdEmploye;
    EXCEPTION
        WHEN NO_DATA_FOUND THEN
            pkg_messages.erreur(pkg_messages.c_employe_non_eligible);
    END;
    IF v_poste <> 'FEMME_DE_CHAMBRE' OR v_statut <> 'ACTIF' THEN
        pkg_messages.erreur(pkg_messages.c_employe_non_eligible);
    END IF;
END trg_net_avant_insert;
/

-------------------------------- T2 : modifications autorisées -----------------
-- Règles du sujet : seuls le nombre, l'état ou l'observation peuvent être modifiés,
-- et le nombre ou l'observation seulement le jour même. Un nettoyage annulé ne change plus.
CREATE OR REPLACE TRIGGER trg_net_modification
BEFORE UPDATE ON NETTOYAGE
FOR EACH ROW
BEGIN
    IF :OLD.EtatNet = 'ANNULE' THEN
        pkg_messages.erreur(pkg_messages.c_nettoyage_annule);
    END IF;
    IF :NEW.NumChambre <> :OLD.NumChambre
       OR :NEW.DATE_NETTOYAGE <> :OLD.DATE_NETTOYAGE
       OR :NEW.IdEmploye <> :OLD.IdEmploye
       OR :NEW.DemiJournee <> :OLD.DemiJournee THEN
        pkg_messages.erreur(pkg_messages.c_modification_interdite);
    END IF;
    IF (:NEW.NOMBRE_NETTOYAGES <> :OLD.NOMBRE_NETTOYAGES
        OR NVL(:NEW.OBSERVATION, ' ') <> NVL(:OLD.OBSERVATION, ' '))
       AND :OLD.DATE_NETTOYAGE <> TRUNC(SYSDATE) THEN
        pkg_messages.erreur(pkg_messages.c_hors_jour_meme);
    END IF;
END trg_net_modification;
/

-------------------------------- T3 : ordre des états --------------------------
-- Transitions permises : PROGRAMMER -> ENCOURS -> TERMINER, et PROGRAMMER -> ANNULE.
-- Passer à ENCOURS ou TERMINER n'est possible que le jour du nettoyage.
CREATE OR REPLACE TRIGGER trg_net_etats
BEFORE UPDATE OF EtatNet ON NETTOYAGE
FOR EACH ROW
BEGIN
    IF :OLD.EtatNet <> :NEW.EtatNet THEN
        IF NOT ((:OLD.EtatNet = 'PROGRAMMER' AND :NEW.EtatNet IN ('ENCOURS', 'ANNULE'))
             OR (:OLD.EtatNet = 'ENCOURS'    AND :NEW.EtatNet = 'TERMINER')) THEN
            pkg_messages.erreur(pkg_messages.c_etat_interdit, :OLD.EtatNet || ' vers ' || :NEW.EtatNet);
        END IF;
        IF :NEW.EtatNet IN ('ENCOURS', 'TERMINER') AND :OLD.DATE_NETTOYAGE <> TRUNC(SYSDATE) THEN
            pkg_messages.erreur(pkg_messages.c_hors_jour_meme);
        END IF;
    END IF;
END trg_net_etats;
/

-------------------------------- T4 : limite de 5 chambres ---------------------
-- Règle du sujet : au plus 5 chambres par employée et par demi-journée.
-- Trigger composé : on note les clés (employée, date, demi-journée) ligne par ligne, puis on compte
-- APRES l'instruction (un trigger ligne par ligne ne peut pas relire NETTOYAGE : erreur ORA-04091).
-- Cette règle est aussi contrôlée par le package ; le trigger la garantit pour toute insertion directe.
CREATE OR REPLACE TRIGGER trg_net_limite
FOR INSERT ON NETTOYAGE
COMPOUND TRIGGER

    TYPE t_cle  IS RECORD (emp NUMBER, jour DATE, demi VARCHAR2(10));
    TYPE t_cles IS TABLE OF t_cle INDEX BY PLS_INTEGER;
    g_cles t_cles;

    AFTER EACH ROW IS
        v_cle t_cle;
    BEGIN
        v_cle.emp  := :NEW.IdEmploye;
        v_cle.jour := :NEW.DATE_NETTOYAGE;
        v_cle.demi := :NEW.DemiJournee;
        g_cles(g_cles.COUNT + 1) := v_cle;
    END AFTER EACH ROW;

    AFTER STATEMENT IS
        v_nb NUMBER;
    BEGIN
        FOR i IN 1 .. g_cles.COUNT LOOP
            SELECT COUNT(*) INTO v_nb
              FROM NETTOYAGE
             WHERE IdEmploye = g_cles(i).emp
               AND DATE_NETTOYAGE = g_cles(i).jour
               AND DemiJournee = g_cles(i).demi
               AND EtatNet <> 'ANNULE';
            IF v_nb > pkg_nettoyage.c_max_chambres THEN
                g_cles.DELETE;
                pkg_messages.erreur(pkg_messages.c_limite_chambres);
            END IF;
        END LOOP;
        g_cles.DELETE;
    END AFTER STATEMENT;

END trg_net_limite;
/

-------------------------------- T5 : suppression logique ----------------------
-- Un nettoyage ne se supprime jamais : on l'annule (état ANNULE).
CREATE OR REPLACE TRIGGER trg_net_no_delete
BEFORE DELETE ON NETTOYAGE
FOR EACH ROW
BEGIN
    pkg_messages.erreur(pkg_messages.c_suppression_interdite);
END trg_net_no_delete;
/
