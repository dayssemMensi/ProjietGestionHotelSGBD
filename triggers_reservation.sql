-- =====================================================================
-- triggers_reservation.sql : les 5 triggers du cas "Gestion des réservations"
-- Prérequis : pkg_messages.sql (avec le code -20259) et pkg_reservation.sql déjà exécutés.
-- Exécuter le fichier entier avec F5 (connexion HOTEL).
-- IMPORTANT : ces triggers refusent une arrivée dans le passé. Pour recharger le jeu de données
-- (donnees.sql), il faut donc le faire AVANT de créer ces triggers (ordre : reset, sequences,
-- tables, donnees, packages, triggers).
-- Aucun trigger ne fait de COMMIT.
-- =====================================================================

-------------------------------- T1 : date d'arrivée ---------------------
-- Règle du sujet : date d'arrivée >= date système (SYSDATE est interdit dans un CHECK).
CREATE OR REPLACE TRIGGER trg_res_avant_insert
BEFORE INSERT ON RESERVATION
FOR EACH ROW
BEGIN
    IF TRUNC(:NEW.DATE_ARRIVEE) < TRUNC(SYSDATE) THEN
        pkg_messages.erreur(pkg_messages.c_arrivee_passee);
    END IF;
END trg_res_avant_insert;
/


-------------------------------- T2 : transitions de statut --------------------
-- Transitions autorisées :
-- EN_ATTENTE -> CONFIRMEE (après paiement)
-- EN_ATTENTE -> ANNULEE
-- CONFIRMEE  -> ANNULEE
-- CONFIRMEE  -> TERMINEE

CREATE OR REPLACE TRIGGER trg_res_transitions
BEFORE UPDATE OF STATUT ON RESERVATION
FOR EACH ROW
BEGIN
    IF :OLD.STATUT <> :NEW.STATUT THEN

        -- EN_ATTENTE vers CONFIRMEE ou ANNULEE
        IF :OLD.STATUT = 'EN_ATTENTE' THEN

            IF :NEW.STATUT = 'CONFIRMEE' THEN

                -- La confirmation exige un paiement enregistré
                IF :NEW.DATE_PAIEMENT IS NULL THEN
                    pkg_messages.erreur(
                        pkg_messages.c_transition_interdite,
                        'confirmation impossible sans paiement'
                    );
                END IF;

            ELSIF :NEW.STATUT <> 'ANNULEE' THEN
                pkg_messages.erreur(
                    pkg_messages.c_transition_interdite,
                    :OLD.STATUT || ' vers ' || :NEW.STATUT
                );
            END IF;

        -- CONFIRMEE vers ANNULEE ou TERMINEE
        ELSIF :OLD.STATUT = 'CONFIRMEE' THEN

            IF :NEW.STATUT NOT IN ('ANNULEE', 'TERMINEE') THEN
                pkg_messages.erreur(
                    pkg_messages.c_transition_interdite,
                    :OLD.STATUT || ' vers ' || :NEW.STATUT
                );
            END IF;

        ELSE
            -- Aucun changement autorisé depuis les statuts finaux
            pkg_messages.erreur(
                pkg_messages.c_transition_interdite,
                :OLD.STATUT || ' vers ' || :NEW.STATUT
            );
        END IF;

    END IF;
END trg_res_transitions;
/

-------------------------------- T3 : historique -------------------------------
-- Toute modification de dates ou annulation est enregistrée
-- avec les anciennes valeurs (:OLD).

CREATE OR REPLACE TRIGGER trg_res_historique
AFTER UPDATE OF DATE_ARRIVEE, DATE_DEPART, STATUT ON RESERVATION
FOR EACH ROW
BEGIN

    -- Cas 1 : annulation d'une réservation en attente ou confirmée
    IF :OLD.STATUT IN ('EN_ATTENTE', 'CONFIRMEE')
       AND :NEW.STATUT = 'ANNULEE' THEN

        INSERT INTO MOUVEMENTS_RESERVATION (
            IdMouv,
            NumReserv,
            IdClt,
            MONTANT_RESERV,
            DATE_DEB,
            DATE_FIN,
            TypeMouv
        )
        VALUES (
            SEQ_MOUVEMENT.NEXTVAL,
            :OLD.NumReserv,
            :OLD.IdClt,
            :OLD.MONTANT_RESERV,
            :OLD.DATE_ARRIVEE,
            :OLD.DATE_DEPART,
            'ANNULATION'
        );

    -- Cas 2 : modification des dates
    ELSIF :OLD.DATE_ARRIVEE <> :NEW.DATE_ARRIVEE
       OR :OLD.DATE_DEPART <> :NEW.DATE_DEPART THEN

        INSERT INTO MOUVEMENTS_RESERVATION (
            IdMouv,
            NumReserv,
            IdClt,
            MONTANT_RESERV,
            DATE_DEB,
            DATE_FIN,
            TypeMouv
        )
        VALUES (
            SEQ_MOUVEMENT.NEXTVAL,
            :OLD.NumReserv,
            :OLD.IdClt,
            :OLD.MONTANT_RESERV,
            :OLD.DATE_ARRIVEE,
            :OLD.DATE_DEPART,
            'MODIF_DATES'
        );

    END IF;

END trg_res_historique;
/

-------------------------------- T4 : statut de la chambre ---------------------
-- Règle du sujet : Occupee dès le début du séjour, Disponible à la fin, si la réservation est Confirmée.
-- Trigger composé : on note les chambres touchées ligne par ligne, puis on recalcule leur statut
-- APRES l'instruction (un trigger ligne par ligne ne peut pas relire RESERVATION : erreur ORA-04091).
CREATE OR REPLACE TRIGGER trg_res_statut_chambre
FOR INSERT OR UPDATE ON RESERVATION
COMPOUND TRIGGER

    TYPE t_chambres IS TABLE OF RESERVATION.NumChambre%TYPE INDEX BY PLS_INTEGER;
    g_chambres t_chambres;

    AFTER EACH ROW IS
    BEGIN
        g_chambres(g_chambres.COUNT + 1) := :NEW.NumChambre;
        IF UPDATING AND :OLD.NumChambre <> :NEW.NumChambre THEN
            g_chambres(g_chambres.COUNT + 1) := :OLD.NumChambre;
        END IF;
    END AFTER EACH ROW;

    AFTER STATEMENT IS
    BEGIN
        FOR i IN 1 .. g_chambres.COUNT LOOP
            pkg_reservation.recalculer_statut_chambre(g_chambres(i));
        END LOOP;
        g_chambres.DELETE;
    END AFTER STATEMENT;

END trg_res_statut_chambre;
/

-------------------------------- T5 : suppression logique ----------------------
-- Une réservation ne se supprime jamais : on l'annule (changement de statut).
CREATE OR REPLACE TRIGGER trg_res_no_delete
BEFORE DELETE ON RESERVATION
FOR EACH ROW
BEGIN
    pkg_messages.erreur(pkg_messages.c_suppression_interdite);
END trg_res_no_delete;
/











SELECT trigger_name, status, trigger_type, triggering_event
FROM user_triggers
WHERE table_name = 'RESERVATION'
ORDER BY trigger_name;