-- =====================================================================
-- pkg_messages.sql : package unique pour tous les messages du projet
-- Exécuter le fichier entier avec F5 (connexion HOTEL).
-- Plages de codes (Oracle autorise -20000 à -20999) :
--   -20100 à -20149 : général et droits
--   -20150 à -20199 : chambres
--   -20200 à -20249 : nettoyages
--   -20250 à -20299 : réservations
-- Les textes sont écrits sans accents pour éviter tout problème d'encodage.
-- =====================================================================
-------------------------------- SPECIFICATION ---------------------------
CREATE OR REPLACE PACKAGE pkg_messages AS

    -- Général et droits
    c_droit_insuffisant     CONSTANT NUMBER := -20101;
    c_hors_horaires         CONSTANT NUMBER := -20102;
    c_tel_invalide          CONSTANT NUMBER := -20103;
    c_email_invalide        CONSTANT NUMBER := -20104;
    c_client_doublon        CONSTANT NUMBER := -20105;

    -- Chambres
    c_chambre_introuvable   CONSTANT NUMBER := -20151;
    c_chambre_maintenance   CONSTANT NUMBER := -20152;
    c_capacite_invalide     CONSTANT NUMBER := -20153;
    c_aucun_equipement      CONSTANT NUMBER := -20154;
    c_sejour_en_cours       CONSTANT NUMBER := -20155;
    c_equipement_introuvable CONSTANT NUMBER := -20156;
    c_chambre_existante     CONSTANT NUMBER := -20157;
    c_position_invalide     CONSTANT NUMBER := -20158;
    c_prix_invalide         CONSTANT NUMBER := -20159;
    c_pas_en_maintenance    CONSTANT NUMBER := -20160;
    c_statut_chambre_interdit CONSTANT NUMBER := -20161;

    -- Nettoyages
    c_limite_chambres       CONSTANT NUMBER := -20201;
    c_employe_non_eligible  CONSTANT NUMBER := -20202;
    c_etat_interdit         CONSTANT NUMBER := -20203;
    c_hors_jour_meme        CONSTANT NUMBER := -20204;
    c_observation_requise   CONSTANT NUMBER := -20205;
    c_nettoyage_introuvable CONSTANT NUMBER := -20206;
    c_demi_journee_invalide CONSTANT NUMBER := -20207;
    c_nettoyage_existant    CONSTANT NUMBER := -20208;
    c_nettoyage_annule      CONSTANT NUMBER := -20209;
    c_date_nettoyage_passee CONSTANT NUMBER := -20210;
    c_modification_interdite CONSTANT NUMBER := -20211;
    c_nombre_invalide       CONSTANT NUMBER := -20212;

    -- Réservations
    c_chambre_indisponible  CONSTANT NUMBER := -20251;
    c_capacite_depassee     CONSTANT NUMBER := -20252;
    c_arrivee_passee        CONSTANT NUMBER := -20253;
    c_aucune_nuitee         CONSTANT NUMBER := -20254;
    c_acompte_invalide      CONSTANT NUMBER := -20255;
    c_transition_interdite  CONSTANT NUMBER := -20256;
    c_reservation_introuvable CONSTANT NUMBER := -20257;
    c_client_introuvable    CONSTANT NUMBER := -20258;
    c_suppression_interdite CONSTANT NUMBER := -20259;

    -- Texte associé à un code
    FUNCTION get_msg(p_code NUMBER) RETURN VARCHAR2;

    -- Lève l'erreur correspondant au code (détail facultatif entre parenthèses)
    PROCEDURE erreur(p_code NUMBER, p_detail VARCHAR2 DEFAULT NULL);

    -- Textes des notifications envoyées au client (enregistrées dans NOTIFICATION par PKG_RESERVATION)
    FUNCTION texte_confirmation(p_numreserv NUMBER) RETURN VARCHAR2;
    FUNCTION texte_rappel(p_numreserv NUMBER) RETURN VARCHAR2;
    FUNCTION texte_annulation(p_numreserv NUMBER) RETURN VARCHAR2;

END pkg_messages;
/

-------------------------------- CORPS -----------------------------------
CREATE OR REPLACE PACKAGE BODY pkg_messages AS

    FUNCTION get_msg(p_code NUMBER) RETURN VARCHAR2 IS
    BEGIN
        RETURN CASE p_code
            WHEN c_droit_insuffisant     THEN 'Droit insuffisant pour effectuer cette operation.'
            WHEN c_hors_horaires         THEN 'Operation refusee : en dehors des heures de travail.'
            WHEN c_tel_invalide          THEN 'Numero de telephone invalide.'
            WHEN c_email_invalide        THEN 'Adresse e-mail invalide.'
            WHEN c_client_doublon        THEN 'Ce client existe deja.'
            WHEN c_chambre_introuvable   THEN 'Chambre introuvable.'
            WHEN c_chambre_maintenance   THEN 'Chambre en maintenance : operation impossible.'
            WHEN c_capacite_invalide     THEN 'La capacite de la chambre doit etre superieure a zero.'
            WHEN c_aucun_equipement      THEN 'Une chambre doit avoir au moins un equipement.'
            WHEN c_sejour_en_cours       THEN 'Chambre occupee par un sejour en cours : operation impossible.'
            WHEN c_equipement_introuvable THEN 'Equipement introuvable ou non associe a cette chambre.'
            WHEN c_chambre_existante     THEN 'Ce numero de chambre existe deja.'
            WHEN c_position_invalide     THEN 'Position invalide : FACE_MER, VUE_MER ou SANS_VUE attendu.'
            WHEN c_prix_invalide         THEN 'Le prix par nuit ne peut pas etre negatif.'
            WHEN c_pas_en_maintenance    THEN 'La chambre n''est pas en maintenance.'
            WHEN c_statut_chambre_interdit THEN 'Le statut occupee ou disponible est gere automatiquement par les reservations.'
            WHEN c_limite_chambres       THEN 'Limite atteinte : 5 chambres maximum par employe et par demi-journee.'
            WHEN c_employe_non_eligible  THEN 'Employe non eligible : il doit etre femme de chambre et actif.'
            WHEN c_etat_interdit         THEN 'Changement d''etat de nettoyage interdit.'
            WHEN c_hors_jour_meme        THEN 'Modification possible le jour du nettoyage uniquement.'
            WHEN c_observation_requise   THEN 'Une observation est obligatoire a partir du deuxieme nettoyage du jour.'
            WHEN c_nettoyage_introuvable THEN 'Nettoyage introuvable.'
            WHEN c_demi_journee_invalide THEN 'Demi-journee invalide : MATIN ou APRES_MIDI attendu.'
            WHEN c_nettoyage_existant    THEN 'Cette chambre est deja programmee a cette date : pour un deuxieme passage, modifiez le nombre de nettoyages.'
            WHEN c_nettoyage_annule      THEN 'Nettoyage annule : modification impossible.'
            WHEN c_date_nettoyage_passee THEN 'La date de nettoyage ne peut pas etre dans le passe.'
            WHEN c_modification_interdite THEN 'Seuls le nombre, l''etat et l''observation d''un nettoyage peuvent etre modifies.'
            WHEN c_nombre_invalide       THEN 'Le nombre de nettoyages doit etre superieur ou egal a 1.'
            WHEN c_chambre_indisponible  THEN 'Chambre indisponible sur la periode demandee.'
            WHEN c_capacite_depassee     THEN 'Le nombre de personnes depasse la capacite de la chambre.'
            WHEN c_arrivee_passee        THEN 'La date d''arrivee doit etre superieure ou egale a la date du jour.'
            WHEN c_aucune_nuitee         THEN 'La reservation doit comporter au moins une nuitee.'
            WHEN c_acompte_invalide      THEN 'Montant de l''acompte invalide.'
            WHEN c_transition_interdite  THEN 'Changement de statut de reservation interdit.'
            WHEN c_reservation_introuvable THEN 'Reservation introuvable.'
            WHEN c_client_introuvable    THEN 'Client introuvable.'
            WHEN c_suppression_interdite THEN 'Suppression interdite : utilisez l''annulation (changement de statut).'
            ELSE 'Erreur inconnue.'
        END;
    END get_msg;

    PROCEDURE erreur(p_code NUMBER, p_detail VARCHAR2 DEFAULT NULL) IS
    BEGIN
        IF p_detail IS NULL THEN
            RAISE_APPLICATION_ERROR(p_code, get_msg(p_code));
        ELSE
            RAISE_APPLICATION_ERROR(p_code, get_msg(p_code) || ' (' || p_detail || ')');
        END IF;
    END erreur;

    FUNCTION texte_confirmation(p_numreserv NUMBER) RETURN VARCHAR2 IS
        v_chambre RESERVATION.NumChambre%TYPE;
        v_acompte RESERVATION.MONTANT_RESERV%TYPE;
    BEGIN
        SELECT NumChambre, MONTANT_RESERV INTO v_chambre, v_acompte
          FROM RESERVATION WHERE NumReserv = p_numreserv;
        RETURN 'Reservation confirmee : chambre ' || v_chambre || ', acompte de ' || v_acompte || ' TND.';
    EXCEPTION
        WHEN NO_DATA_FOUND THEN
            erreur(c_reservation_introuvable);
    END texte_confirmation;

    FUNCTION texte_rappel(p_numreserv NUMBER) RETURN VARCHAR2 IS
        v_chambre RESERVATION.NumChambre%TYPE;
        v_arrivee RESERVATION.DATE_ARRIVEE%TYPE;
    BEGIN
        SELECT NumChambre, DATE_ARRIVEE INTO v_chambre, v_arrivee
          FROM RESERVATION WHERE NumReserv = p_numreserv;
        RETURN 'Rappel : votre sejour en chambre ' || v_chambre || ' commence le ' || TO_CHAR(v_arrivee, 'DD/MM/YYYY') || '.';
    EXCEPTION
        WHEN NO_DATA_FOUND THEN
            erreur(c_reservation_introuvable);
    END texte_rappel;

    FUNCTION texte_annulation(p_numreserv NUMBER) RETURN VARCHAR2 IS
        v_chambre RESERVATION.NumChambre%TYPE;
        v_arrivee RESERVATION.DATE_ARRIVEE%TYPE;
        v_depart  RESERVATION.DATE_DEPART%TYPE;
    BEGIN
        SELECT NumChambre, DATE_ARRIVEE, DATE_DEPART INTO v_chambre, v_arrivee, v_depart
          FROM RESERVATION WHERE NumReserv = p_numreserv;
        RETURN 'Reservation annulee : chambre ' || v_chambre || ', sejour du ' || TO_CHAR(v_arrivee, 'DD/MM/YYYY') || ' au ' || TO_CHAR(v_depart, 'DD/MM/YYYY') || '.';
    EXCEPTION
        WHEN NO_DATA_FOUND THEN
            erreur(c_reservation_introuvable);
    END texte_annulation;

END pkg_messages;
/
