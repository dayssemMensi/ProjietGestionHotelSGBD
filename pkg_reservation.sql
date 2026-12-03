-- =====================================================================
-- pkg_reservation.sql : cas d'utilisation "Gestion des r�servations"
-- Pr�requis : pkg_messages.sql et fn_role_courant.sql d�j� ex�cut�s.
-- Ex�cuter le fichier entier avec F5 (connexion HOTEL).
--
-- Droits (selon le sujet) :
--   ajouter                : RECEPTIONNISTE (pendant ses heures de travail)
--   modifier_dates         : RECEPTIONNISTE (heures de travail) et CHEF_PERSONNEL
--   chercher               : RECEPTIONNISTE (heures de travail) et CHEF_PERSONNEL
--   enregistrer_paiement   : CHEF_PERSONNEL seul (= "valider" une r�servation)
--   annuler, terminer      : CHEF_PERSONNEL seul
--   proc�dures du job      : CHEF_PERSONNEL ou propri�taire (le job tourne sous HOTEL)
--   PROPRIETAIRE (compte HOTEL) : tous les droits, pour le d�veloppement et les tests
-- =====================================================================

-------------------------------- SPECIFICATION ---------------------------
CREATE OR REPLACE PACKAGE pkg_reservation AS

    g_maj_systeme BOOLEAN := FALSE;
    c_heure_debut  CONSTANT NUMBER := 8;    -- d�but des heures de travail du r�ceptionniste
    c_heure_fin    CONSTANT NUMBER := 18;   -- fin des heures de travail du r�ceptionniste
    c_jours_rappel CONSTANT NUMBER := 2;    -- le rappel part au plus tard 2 jours avant l'arriv�e

    -- Partie application -------------------------------------------------
    FUNCTION est_disponible(p_chambre VARCHAR2, p_debut DATE, p_fin DATE,
                            p_exclure NUMBER DEFAULT NULL) RETURN BOOLEAN;

    FUNCTION calculer_montant(p_chambre VARCHAR2, p_debut DATE, p_fin DATE) RETURN NUMBER;

    PROCEDURE ajouter(p_idclt NUMBER, p_chambre VARCHAR2, p_nbpers NUMBER,
                      p_debut DATE, p_fin DATE, p_acompte NUMBER, p_numreserv OUT NUMBER);

    PROCEDURE modifier_dates(p_numreserv NUMBER, p_debut DATE, p_fin DATE);

    PROCEDURE enregistrer_paiement(p_numreserv NUMBER);

    PROCEDURE annuler(p_numreserv NUMBER);

    PROCEDURE terminer(p_numreserv NUMBER);

    FUNCTION chercher(
                      p_numreserv NUMBER   DEFAULT NULL,
                      p_idclt     NUMBER   DEFAULT NULL,
                      p_chambre   VARCHAR2 DEFAULT NULL,
                      p_date      DATE     DEFAULT NULL) RETURN SYS_REFCURSOR;

    -- Partie syst�me (appel�e par les triggers et par le job quotidien) -----
    PROCEDURE recalculer_statut_chambre(p_chambre VARCHAR2);
    PROCEDURE synchroniser_statuts_chambres;
    PROCEDURE annuler_non_payees;
    PROCEDURE terminer_sejours_echus;
    PROCEDURE envoyer_rappels;
    PROCEDURE traitement_quotidien;

END pkg_reservation;
/

-------------------------------- CORPS -----------------------------------
CREATE OR REPLACE PACKAGE BODY pkg_reservation AS

    ---------------------------------------------------------------------
    -- Fonctions et proc�dures PRIVEES (d�finies avant leur utilisation)
    ---------------------------------------------------------------------

    FUNCTION dans_horaires RETURN BOOLEAN IS
        v_heure NUMBER := TO_NUMBER(TO_CHAR(SYSDATE, 'HH24'));
    BEGIN
        RETURN v_heure >= c_heure_debut AND v_heure < c_heure_fin;
    END dans_horaires;

    -- V�rifie que le r�le de l'appelant fait partie des r�les autoris�s.
    -- Le propri�taire (HOTEL) a tous les droits. Le r�ceptionniste n'agit que pendant ses heures de travail.
    PROCEDURE verifier_role(p_role1 VARCHAR2, p_role2 VARCHAR2 DEFAULT NULL) IS
        v_role VARCHAR2(30) := fn_role_courant;
    BEGIN
        IF v_role = 'PROPRIETAIRE' OR v_role = p_role1 OR v_role = p_role2 THEN
            NULL;
        ELSE
            pkg_messages.erreur(pkg_messages.c_droit_insuffisant);
        END IF;
        IF v_role = 'RECEPTIONNISTE' AND NOT dans_horaires THEN
            pkg_messages.erreur(pkg_messages.c_hors_horaires);
        END IF;
    END verifier_role;





    FUNCTION lire_reservation(p_numreserv NUMBER) RETURN RESERVATION%ROWTYPE IS
        v_res RESERVATION%ROWTYPE;
    BEGIN
        SELECT * INTO v_res FROM RESERVATION WHERE NumReserv = p_numreserv;
        RETURN v_res;
    EXCEPTION
        WHEN NO_DATA_FOUND THEN
            pkg_messages.erreur(pkg_messages.c_reservation_introuvable);
    END lire_reservation;




    -- Enregistre une notification dans la table NOTIFICATION (pas de COMMIT : l'appelant s'en charge)
    PROCEDURE enregistrer_notification(p_numreserv NUMBER, p_type VARCHAR2, p_message VARCHAR2) IS
    BEGIN
        INSERT INTO NOTIFICATION (IdNotif, NumReserv, IdClt, TypeNotif, Message)
        SELECT SEQ_NOTIFICATION.NEXTVAL, NumReserv, IdClt, p_type, p_message
          FROM RESERVATION WHERE NumReserv = p_numreserv;
    END enregistrer_notification;

    ---------------------------------------------------------------------
    -- PARTIE APPLICATION
    ---------------------------------------------------------------------

    -- Vrai si aucune r�servation non annul�e ne chevauche la p�riode.
    -- Une arriv�e le jour du d�part d'une autre r�servation n'est PAS un chevauchement.
    FUNCTION est_disponible(p_chambre VARCHAR2, p_debut DATE, p_fin DATE,
                            p_exclure NUMBER DEFAULT NULL) RETURN BOOLEAN IS
        v_nb NUMBER;
    BEGIN
        SELECT COUNT(*) INTO v_nb
          FROM RESERVATION
         WHERE NumChambre = p_chambre
          -- AND STATUT <> 'ANNULEE'
           AND STATUT IN ('EN_ATTENTE', 'CONFIRMEE')
           AND DATE_ARRIVEE < p_fin
           AND p_debut < DATE_DEPART
           AND (p_exclure IS NULL OR NumReserv <> p_exclure);
        RETURN v_nb = 0;
    END est_disponible;


FUNCTION calculer_montant(
    p_chambre VARCHAR2,
    p_debut DATE,
    p_fin DATE
) RETURN NUMBER IS

    v_prix    CHAMBRE.PRIX_NUIT%TYPE;
    v_montant NUMBER;

BEGIN
    SELECT PRIX_NUIT INTO v_prix
    FROM CHAMBRE
    WHERE NumChambre = p_chambre;

    IF v_prix < 0 THEN
        pkg_messages.erreur(pkg_messages.c_prix_invalide);
    ELSE
        v_montant := v_prix * (TRUNC(p_fin) - TRUNC(p_debut));
        RETURN v_montant;
    END IF;

EXCEPTION
    WHEN NO_DATA_FOUND THEN
        pkg_messages.erreur(pkg_messages.c_chambre_introuvable);

END calculer_montant;





PROCEDURE ajouter(
    p_idclt    NUMBER,
    p_chambre  VARCHAR2,
    p_nbpers   NUMBER,
    p_debut    DATE,
    p_fin      DATE,
    p_acompte  NUMBER,
    p_numreserv OUT NUMBER
) IS
    v_nb       NUMBER;
    v_capacite CHAMBRE.Capacite%TYPE;
    v_statut   CHAMBRE.STATUT%TYPE;
    v_total    NUMBER;
BEGIN
    -- 1. V�rifier les droits de l'utilisateur
    verifier_role('RECEPTIONNISTE');

    -- 2. V�rifier l'existence du client
    SELECT COUNT(*)
    INTO v_nb
    FROM CLIENT
    WHERE IdClt = p_idclt;

    IF v_nb = 0 THEN
        pkg_messages.erreur(pkg_messages.c_client_introuvable);
    END IF;

    -- 3. V�rifier l'existence de la chambre
    SELECT COUNT(*)
    INTO v_nb
    FROM CHAMBRE
    WHERE NumChambre = p_chambre;

    IF v_nb = 0 THEN
        pkg_messages.erreur(pkg_messages.c_chambre_introuvable);
    ELSE
        SELECT Capacite, STATUT
        INTO v_capacite, v_statut
        FROM CHAMBRE
        WHERE NumChambre = p_chambre;
    END IF;

    -- 4. V�rifier que la chambre n'est pas en maintenance
    IF v_statut = 'MAINTENANCE' THEN
        pkg_messages.erreur(pkg_messages.c_chambre_maintenance);
    END IF;

    -- 5. V�rifier les dates du s�jour
    IF TRUNC(p_debut) < TRUNC(SYSDATE) THEN
        pkg_messages.erreur(pkg_messages.c_arrivee_passee);
    END IF;

    IF TRUNC(p_fin) <= TRUNC(p_debut) THEN
        pkg_messages.erreur(pkg_messages.c_aucune_nuitee);
    END IF;

    -- 6. V�rifier le nombre de personnes
    IF p_nbpers IS NULL
       OR p_nbpers <= 0
       OR p_nbpers > v_capacite THEN
        pkg_messages.erreur(pkg_messages.c_capacite_depassee);
    END IF;

    -- 7. Calculer le montant total du s�jour
    v_total := calculer_montant(p_chambre, p_debut, p_fin);

    -- 8. V�rifier le montant de l'acompte
    IF p_acompte IS NULL
       OR p_acompte <= 0
       OR p_acompte > v_total THEN
        pkg_messages.erreur(pkg_messages.c_acompte_invalide);
    END IF;

    -- 9. V�rifier la disponibilit� de la chambre
    IF NOT est_disponible(p_chambre, TRUNC(p_debut), TRUNC(p_fin)) THEN
        pkg_messages.erreur(pkg_messages.c_chambre_indisponible);
    END IF;

    -- 10. Ins�rer la r�servation
    INSERT INTO RESERVATION (
        NumReserv,
        IdClt,
        NumChambre,
        NbrPersonne,
        DATE_ARRIVEE,
        DATE_DEPART,
        STATUT,
        MONTANT_TOTAL,
        MONTANT_RESERV           
    )
    VALUES (
        SEQ_RESERVATION.NEXTVAL,
        p_idclt,
        p_chambre,
        p_nbpers,
        TRUNC(p_debut),
        TRUNC(p_fin),
        'EN_ATTENTE',
        v_total,
        p_acompte
    )
    RETURNING NumReserv INTO p_numreserv;

   

    -- 12. Valider la transaction
    COMMIT;

EXCEPTION
    WHEN OTHERS THEN
        ROLLBACK;
        RAISE;
END ajouter;






    -- L'historique (MOUVEMENTS_RESERVATION) est aliment� par un trigger, avec les anciennes dates.
    PROCEDURE modifier_dates(p_numreserv NUMBER, p_debut DATE, p_fin DATE) IS
        v_res   RESERVATION%ROWTYPE;
        v_statut CHAMBRE.STATUT%TYPE;
        v_total NUMBER;
    BEGIN
        verifier_role('RECEPTIONNISTE', 'CHEF_PERSONNEL');
        v_res := lire_reservation(p_numreserv);
        SELECT STATUT INTO v_statut
        FROM CHAMBRE
        WHERE NumChambre = v_res.NumChambre;
        IF v_statut = 'MAINTENANCE' THEN
           pkg_messages.erreur(pkg_messages.c_chambre_maintenance);
        END IF;

        IF v_res.STATUT NOT IN ('EN_ATTENTE', 'CONFIRMEE') THEN
            pkg_messages.erreur(pkg_messages.c_transition_interdite,'seule une reservation en attente ou confirmee peut etre modifiee');
        END IF;
        IF TRUNC(p_debut) <> v_res.DATE_ARRIVEE AND TRUNC(p_debut) < TRUNC(SYSDATE) THEN
            pkg_messages.erreur(pkg_messages.c_arrivee_passee);
        END IF;
        IF TRUNC(p_fin) <= TRUNC(p_debut) THEN
            pkg_messages.erreur(pkg_messages.c_aucune_nuitee);
        END IF;
        IF NOT est_disponible(v_res.NumChambre, TRUNC(p_debut), TRUNC(p_fin), p_numreserv) THEN
            pkg_messages.erreur(pkg_messages.c_chambre_indisponible);
        END IF;

        v_total := calculer_montant(v_res.NumChambre, p_debut, p_fin);
        IF v_res.MONTANT_RESERV > v_total THEN
            pkg_messages.erreur(pkg_messages.c_acompte_invalide, 'le nouveau total est inferieur a l''acompte');
        END IF;

        UPDATE RESERVATION
           SET DATE_ARRIVEE = TRUNC(p_debut),
               DATE_DEPART  = TRUNC(p_fin),
               MONTANT_TOTAL = v_total
         WHERE NumReserv = p_numreserv;
        COMMIT;
    EXCEPTION
        WHEN OTHERS THEN
            ROLLBACK;
            RAISE;
    END modifier_dates;




    -- "Valider" une r�servation = enregistrer le paiement de l'acompte (chef du personnel seulement)
    PROCEDURE enregistrer_paiement(p_numreserv NUMBER) IS
    v_res RESERVATION%ROWTYPE;
BEGIN
    verifier_role('CHEF_PERSONNEL');

    v_res := lire_reservation(p_numreserv);

    -- V�rifier que la r�servation est en attente de paiement
    IF v_res.STATUT <> 'EN_ATTENTE' THEN
        pkg_messages.erreur(
            pkg_messages.c_transition_interdite,
            'reservation non en attente de paiement'
        );
    END IF;

    -- V�rifier que l'acompte n'a pas d�j� �t� pay�
    IF v_res.DATE_PAIEMENT IS NOT NULL THEN
        pkg_messages.erreur(
            pkg_messages.c_transition_interdite,
            'acompte deja paye'
        );
    END IF;

    -- Enregistrer le paiement et confirmer la r�servation
    UPDATE RESERVATION
       SET DATE_PAIEMENT = TRUNC(SYSDATE),
           STATUT = 'CONFIRMEE'
     WHERE NumReserv = p_numreserv;

    -- Envoyer la notification de confirmation
    enregistrer_notification(
        p_numreserv,
        'CONFIRMATION',
        pkg_messages.texte_confirmation(p_numreserv)
    );

    COMMIT;

EXCEPTION
    WHEN OTHERS THEN
        ROLLBACK;
        RAISE;
END enregistrer_paiement;



    -- Annulation manuelle = suppression logique (changement de statut). Chef du personnel seulement.
    PROCEDURE annuler(p_numreserv NUMBER) IS
        v_res RESERVATION%ROWTYPE;
    BEGIN
        verifier_role('CHEF_PERSONNEL');
        v_res := lire_reservation(p_numreserv);
        IF v_res.STATUT NOT IN ('EN_ATTENTE', 'CONFIRMEE') THEN
            pkg_messages.erreur(pkg_messages.c_transition_interdite, v_res.STATUT || ' vers ANNULEE');
        END IF;
        UPDATE RESERVATION SET STATUT = 'ANNULEE' WHERE NumReserv = p_numreserv;
        enregistrer_notification(p_numreserv, 'ANNULATION', pkg_messages.texte_annulation(p_numreserv));
        COMMIT;
    EXCEPTION
        WHEN OTHERS THEN
            ROLLBACK;
            RAISE;
    END annuler;







    PROCEDURE terminer(p_numreserv NUMBER) IS
        v_res RESERVATION%ROWTYPE;
    BEGIN
        verifier_role('CHEF_PERSONNEL');
        v_res := lire_reservation(p_numreserv);
        IF v_res.STATUT <> 'CONFIRMEE' THEN
            pkg_messages.erreur(pkg_messages.c_transition_interdite, v_res.STATUT || ' vers TERMINEE');
        END IF;
        IF v_res.DATE_DEPART > TRUNC(SYSDATE) THEN
            pkg_messages.erreur(pkg_messages.c_transition_interdite, 'le sejour n''est pas termine');
        END IF;
        UPDATE RESERVATION SET STATUT = 'TERMINEE' WHERE NumReserv = p_numreserv;
        COMMIT;
    EXCEPTION
        WHEN OTHERS THEN
            ROLLBACK;
            RAISE;
    END terminer;



   -- Recherche par numéro, client, chambre et/ou date (critères combinés avec ET).
    -- Renvoie un SYS_REFCURSOR directement exploitable par JDBC (ResultSet / TableView).
    FUNCTION chercher(
        p_numreserv NUMBER   DEFAULT NULL,
        p_idclt     NUMBER   DEFAULT NULL,
        p_chambre   VARCHAR2 DEFAULT NULL,
        p_date      DATE     DEFAULT NULL
    ) RETURN SYS_REFCURSOR IS
        v_cur SYS_REFCURSOR;
    BEGIN
        verifier_role('RECEPTIONNISTE', 'CHEF_PERSONNEL');

        OPEN v_cur FOR
            SELECT r.NumReserv, r.IdClt, c.NomClt, c.PrenomClt,
                   r.NumChambre, r.DATE_ARRIVEE, r.DATE_DEPART,
                   r.NbrPersonne, r.STATUT, r.MONTANT_TOTAL,
                   r.MONTANT_RESERV, r.DATE_PAIEMENT
              FROM RESERVATION r
              JOIN CLIENT c ON c.IdClt = r.IdClt
             WHERE (p_numreserv IS NULL OR r.NumReserv = p_numreserv)
               AND (p_idclt     IS NULL OR r.IdClt = p_idclt)
               AND (p_chambre   IS NULL OR r.NumChambre = p_chambre)
               AND (p_date      IS NULL OR (TRUNC(p_date) >= r.DATE_ARRIVEE AND TRUNC(p_date) < r.DATE_DEPART))
             ORDER BY r.DATE_ARRIVEE, r.NumReserv;

        RETURN v_cur;
    END chercher;











    ---------------------------------------------------------------------
    -- PARTIE SYSTEME
    ---------------------------------------------------------------------

    -- Recalcule le statut d'une chambre d'apr�s les r�servations CONFIRMEES en cours aujourd'hui.
    -- Une chambre en MAINTENANCE n'est jamais modifi�e. Pas de COMMIT (appel�e par un trigger).
   PROCEDURE recalculer_statut_chambre(p_chambre VARCHAR2) IS
    v_nb NUMBER;
   BEGIN
      SELECT COUNT(*) INTO v_nb
      FROM RESERVATION
      WHERE NumChambre = p_chambre
      AND STATUT = 'CONFIRMEE'
      AND DATE_ARRIVEE <= TRUNC(SYSDATE)
      AND TRUNC(SYSDATE) < DATE_DEPART;
      g_maj_systeme := TRUE;

      UPDATE CHAMBRE
      SET STATUT = CASE
                WHEN v_nb > 0 THEN 'OCCUPEE'
                ELSE 'DISPONIBLE'
                END
                WHERE NumChambre = p_chambre AND STATUT <> 'MAINTENANCE';

    g_maj_systeme := FALSE;

EXCEPTION
    WHEN OTHERS THEN
        g_maj_systeme := FALSE;
        RAISE;
END recalculer_statut_chambre;



    PROCEDURE synchroniser_statuts_chambres IS
    BEGIN
        verifier_role('CHEF_PERSONNEL');
        FOR c IN (SELECT NumChambre FROM CHAMBRE) LOOP
            recalculer_statut_chambre(c.NumChambre);
        END LOOP;
        COMMIT;
    END synchroniser_statuts_chambres;





    -- Annulation automatique : le jour d'arriv�e (ou apr�s), si l'acompte n'est toujours pas pay�.
    PROCEDURE annuler_non_payees IS
    BEGIN
        verifier_role('CHEF_PERSONNEL');
        FOR r IN (SELECT NumReserv FROM RESERVATION
                   WHERE STATUT = 'EN_ATTENTE' AND DATE_PAIEMENT IS NULL
                     AND DATE_ARRIVEE <= TRUNC(SYSDATE)) LOOP
            UPDATE RESERVATION SET STATUT = 'ANNULEE' WHERE NumReserv = r.NumReserv;
            enregistrer_notification(r.NumReserv, 'ANNULATION', pkg_messages.texte_annulation(r.NumReserv));
        END LOOP;
        COMMIT;
    END annuler_non_payees;





    -- Fin de s�jour : les r�servations confirm�es dont la date de d�part est atteinte passent � TERMINEE.
    PROCEDURE terminer_sejours_echus IS
    BEGIN
        verifier_role('CHEF_PERSONNEL');
        FOR r IN (SELECT NumReserv FROM RESERVATION
                   WHERE STATUT = 'CONFIRMEE' AND DATE_DEPART <= TRUNC(SYSDATE)) LOOP
            UPDATE RESERVATION SET STATUT = 'TERMINEE' WHERE NumReserv = r.NumReserv;
        END LOOP;
        COMMIT;
    END terminer_sejours_echus;

    -- Rappel avant l'arriv�e : une seule fois par r�servation (on v�rifie qu'aucun rappel n'existe d�j�).
    PROCEDURE envoyer_rappels IS
    BEGIN
        verifier_role('CHEF_PERSONNEL');
        FOR r IN (SELECT r.NumReserv FROM RESERVATION r
                   WHERE r.STATUT IN ('EN_ATTENTE', 'CONFIRMEE')
                     AND r.DATE_ARRIVEE BETWEEN TRUNC(SYSDATE) AND TRUNC(SYSDATE) + c_jours_rappel
                     AND NOT EXISTS (SELECT 1 FROM NOTIFICATION n
                                      WHERE n.NumReserv = r.NumReserv AND n.TypeNotif = 'RAPPEL')) LOOP
            enregistrer_notification(r.NumReserv, 'RAPPEL', pkg_messages.texte_rappel(r.NumReserv));
        END LOOP;
        COMMIT;
    END envoyer_rappels;

    -- Proc�dure appel�e une fois par jour par le job planifi� (�tape "jobs")
    PROCEDURE traitement_quotidien IS
    BEGIN
        verifier_role('CHEF_PERSONNEL');
        annuler_non_payees;
        terminer_sejours_echus;
        synchroniser_statuts_chambres;
        envoyer_rappels;
    END traitement_quotidien;

END pkg_reservation;
/
