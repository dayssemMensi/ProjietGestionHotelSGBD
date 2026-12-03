-- =====================================================================
-- pkg_nettoyage.sql : cas d'utilisation "Gestion du nettoyage"
-- Prérequis : pkg_messages.sql (version mise à jour) et fn_role_courant.sql déjà exécutés.
-- Exécuter le fichier entier avec F5 (connexion HOTEL).
--
-- Droits :
--   affecter, annuler                     : CHEF_PERSONNEL
--   modifier                              : CHEF_PERSONNEL (nombre, état, observation)
--                                           FEMME_DE_CHAMBRE (état et observation de SES nettoyages seulement)
--   chercher, nb_nettoyages, observations : CHEF_PERSONNEL, RECEPTIONNISTE (consultation),
--                                           FEMME_DE_CHAMBRE (SES nettoyages seulement)
--   PROPRIETAIRE (compte HOTEL)           : tous les droits (développement et tests)
-- Modèle : une ligne = une chambre à une date. Un deuxième passage le même jour = nombre de
-- nettoyages >= 2 avec observation obligatoire. Annuler = passer à l'état ANNULE (suppression logique).
-- =====================================================================

-------------------------------- SPECIFICATION ---------------------------
CREATE OR REPLACE PACKAGE pkg_nettoyage AS

    c_max_chambres CONSTANT NUMBER := 5;   -- chambres maximum par employée et par demi-journée

    FUNCTION nb_chambres_affectees(p_employe NUMBER, p_date DATE, p_demi VARCHAR2) RETURN NUMBER;

    PROCEDURE affecter(p_chambre VARCHAR2, p_date DATE, p_employe NUMBER, p_demi VARCHAR2,
                       p_observation VARCHAR2 DEFAULT NULL);

    PROCEDURE modifier(p_chambre VARCHAR2, p_date DATE,
                       p_nombre NUMBER DEFAULT NULL,
                       p_etat VARCHAR2 DEFAULT NULL,
                       p_observation VARCHAR2 DEFAULT NULL);

    PROCEDURE annuler(p_chambre VARCHAR2, p_date DATE);

    FUNCTION chercher(p_chambre VARCHAR2 DEFAULT NULL,
                      p_date    DATE     DEFAULT NULL,
                      p_employe NUMBER   DEFAULT NULL) RETURN SYS_REFCURSOR;

    FUNCTION nb_nettoyages(p_chambre VARCHAR2 DEFAULT NULL,
                           p_debut   DATE     DEFAULT NULL,
                           p_fin     DATE     DEFAULT NULL) RETURN NUMBER;

    FUNCTION observations(p_chambre VARCHAR2 DEFAULT NULL,
                          p_date    DATE     DEFAULT NULL) RETURN SYS_REFCURSOR;

END pkg_nettoyage;
/

-------------------------------- CORPS -----------------------------------
CREATE OR REPLACE PACKAGE BODY pkg_nettoyage AS

    ---------------------------------------------------------------------
    -- Fonctions et procédures PRIVEES
    ---------------------------------------------------------------------

    -- Identifiant de l'employé correspondant à la session Oracle (NULL si inconnu)
    FUNCTION employe_courant RETURN NUMBER IS
        v_id UTILISATEUR.IdEmploye%TYPE;
    BEGIN
        SELECT IdEmploye INTO v_id FROM UTILISATEUR
         WHERE UPPER(Login) = UPPER(SYS_CONTEXT('USERENV', 'SESSION_USER'));
        RETURN v_id;
    EXCEPTION
        WHEN NO_DATA_FOUND THEN
            RETURN NULL;
    END employe_courant;

    -- Vérifie que le rôle de l'appelant fait partie des rôles autorisés (le propriétaire a tous les droits)
    PROCEDURE verifier_role(p_role1 VARCHAR2, p_role2 VARCHAR2 DEFAULT NULL, p_role3 VARCHAR2 DEFAULT NULL) IS
        v_role VARCHAR2(30) := fn_role_courant;
    BEGIN
        IF v_role = 'PROPRIETAIRE' OR v_role = p_role1 OR v_role = p_role2 OR v_role = p_role3 THEN
            NULL;
        ELSE
            pkg_messages.erreur(pkg_messages.c_droit_insuffisant);
        END IF;
    END verifier_role;

    -- Une femme de chambre ne peut agir que sur SES nettoyages
    PROCEDURE verifier_proprietaire(p_net NETTOYAGE%ROWTYPE) IS
    BEGIN
        IF fn_role_courant = 'FEMME_DE_CHAMBRE' AND p_net.IdEmploye <> NVL(employe_courant, -1) THEN
            pkg_messages.erreur(pkg_messages.c_droit_insuffisant, 'ce nettoyage ne vous est pas affecte');
        END IF;
    END verifier_proprietaire;

    -- Pour une femme de chambre : son identifiant (la consultation est limitée à ses nettoyages). Sinon NULL.
    FUNCTION employe_impose RETURN NUMBER IS
    BEGIN
        IF fn_role_courant = 'FEMME_DE_CHAMBRE' THEN
            RETURN NVL(employe_courant, -1);
        END IF;
        RETURN NULL;
    END employe_impose;

    FUNCTION lire_nettoyage(p_chambre VARCHAR2, p_date DATE) RETURN NETTOYAGE%ROWTYPE IS
        v_net NETTOYAGE%ROWTYPE;
    BEGIN
        SELECT * INTO v_net FROM NETTOYAGE
         WHERE NumChambre = p_chambre AND DATE_NETTOYAGE = TRUNC(p_date);
        RETURN v_net;
    EXCEPTION
        WHEN NO_DATA_FOUND THEN
            pkg_messages.erreur(pkg_messages.c_nettoyage_introuvable);
    END lire_nettoyage;

    ---------------------------------------------------------------------
    -- Fonctions et procédures PUBLIQUES
    ---------------------------------------------------------------------



    -- Nombre de chambres d'une employée sur une demi-journée (les nettoyages annulés ne comptent pas)
    FUNCTION nb_chambres_affectees(p_employe NUMBER, p_date DATE, p_demi VARCHAR2) RETURN NUMBER IS
        v_nb NUMBER;
    BEGIN
        SELECT COUNT(*) INTO v_nb
          FROM NETTOYAGE
         WHERE IdEmploye = p_employe
           AND DATE_NETTOYAGE = TRUNC(p_date)
           AND DemiJournee = p_demi
           AND EtatNet <> 'ANNULE';
        RETURN v_nb;
    END nb_chambres_affectees;




    -- Le chef du personnel affecte le nettoyage d'une chambre à une femme de chambre en service
    PROCEDURE affecter(p_chambre VARCHAR2, p_date DATE, p_employe NUMBER, p_demi VARCHAR2,
                       p_observation VARCHAR2 DEFAULT NULL) IS
        v_nb     NUMBER;
        v_poste  EMPLOYE.POSTE%TYPE;
        v_statut EMPLOYE.STATUT%TYPE;
    BEGIN
        verifier_role('CHEF_PERSONNEL');

        SELECT COUNT(*) INTO v_nb FROM CHAMBRE WHERE NumChambre = p_chambre;
        IF v_nb = 0 THEN
            pkg_messages.erreur(pkg_messages.c_chambre_introuvable);
        END IF;

        IF p_date IS NULL OR TRUNC(p_date) < TRUNC(SYSDATE) THEN
            pkg_messages.erreur(pkg_messages.c_date_nettoyage_passee);
        END IF;
        IF p_demi IS NULL OR p_demi NOT IN ('MATIN', 'APRES_MIDI') THEN
            pkg_messages.erreur(pkg_messages.c_demi_journee_invalide);
        END IF;

        BEGIN
            SELECT POSTE, STATUT INTO v_poste, v_statut FROM EMPLOYE WHERE IdEmploye = p_employe;
        EXCEPTION
            WHEN NO_DATA_FOUND THEN
                pkg_messages.erreur(pkg_messages.c_employe_non_eligible);
        END;
        IF v_poste <> 'FEMME_DE_CHAMBRE' OR v_statut <> 'ACTIF' THEN
            pkg_messages.erreur(pkg_messages.c_employe_non_eligible);
        END IF;

        SELECT COUNT(*) INTO v_nb FROM NETTOYAGE
         WHERE NumChambre = p_chambre AND DATE_NETTOYAGE = TRUNC(p_date);
        IF v_nb > 0 THEN
            pkg_messages.erreur(pkg_messages.c_nettoyage_existant);
        END IF;

        IF nb_chambres_affectees(p_employe, p_date, p_demi) >= c_max_chambres THEN
            pkg_messages.erreur(pkg_messages.c_limite_chambres);
        END IF;

        INSERT INTO NETTOYAGE (NumChambre, DATE_NETTOYAGE, IdEmploye, DemiJournee, OBSERVATION)
        VALUES (p_chambre, TRUNC(p_date), p_employe, p_demi, p_observation);
        COMMIT;
    EXCEPTION
        WHEN OTHERS THEN
            ROLLBACK;
            RAISE;
    END affecter;



-- Modification d'un nettoyage (le jour même seulement).
-- Chef du personnel : nombre, état et observation.
-- Femme de chambre : état de ses propres nettoyages uniquement.

PROCEDURE modifier(
    p_chambre VARCHAR2,
    p_date DATE,
    p_nombre NUMBER DEFAULT NULL,
    p_etat VARCHAR2 DEFAULT NULL,
    p_observation VARCHAR2 DEFAULT NULL
) IS
    v_net    NETTOYAGE%ROWTYPE;
    v_nombre NETTOYAGE.NOMBRE_NETTOYAGES%TYPE;
    v_obs    NETTOYAGE.OBSERVATION%TYPE;
BEGIN
    -- 1. Vérifier les droits
    verifier_role('CHEF_PERSONNEL', 'FEMME_DE_CHAMBRE');

    -- 2. Lire le nettoyage
    v_net := lire_nettoyage(p_chambre, p_date);

    -- 3. Vérifier que la femme de chambre intervient sur son propre nettoyage
    verifier_proprietaire(v_net);

    -- 4. La femme de chambre ne peut modifier que l'état
    IF fn_role_courant = 'FEMME_DE_CHAMBRE'
       AND (p_nombre IS NOT NULL OR p_observation IS NOT NULL) THEN

        pkg_messages.erreur(
            pkg_messages.c_droit_insuffisant,
            'la femme de chambre peut modifier uniquement l''etat'
        );
    END IF;

    -- 5. Refuser la modification d'un nettoyage annulé
    IF v_net.EtatNet = 'ANNULE' THEN
        pkg_messages.erreur(pkg_messages.c_nettoyage_annule);
    END IF;

    -- 6. Vérifier que la modification est effectuée le jour même
    IF v_net.DATE_NETTOYAGE <> TRUNC(SYSDATE) THEN
        pkg_messages.erreur(pkg_messages.c_hors_jour_meme);
    END IF;

    -- 7. Vérifier l'ordre des transitions d'état
    IF p_etat IS NOT NULL AND p_etat <> v_net.EtatNet THEN
        IF NOT (
            (v_net.EtatNet = 'PROGRAMMER' AND p_etat = 'ENCOURS')
            OR
            (v_net.EtatNet = 'ENCOURS' AND p_etat = 'TERMINER')
        ) THEN
            pkg_messages.erreur(
                pkg_messages.c_etat_interdit,
                v_net.EtatNet || ' vers ' || p_etat
            );
        END IF;
    END IF;

    -- 8. Vérifier le nombre de nettoyages et l'observation
    v_nombre := NVL(p_nombre, v_net.NOMBRE_NETTOYAGES);
    v_obs    := NVL(p_observation, v_net.OBSERVATION);

   IF v_nombre < 1 OR v_nombre <> TRUNC(v_nombre) THEN
    pkg_messages.erreur(pkg_messages.c_nombre_invalide);
END IF;

    IF v_nombre > 1 AND v_obs IS NULL THEN
        pkg_messages.erreur(pkg_messages.c_observation_requise);
    END IF;

    -- 9. Mettre à jour les informations autorisées
    UPDATE NETTOYAGE
       SET EtatNet = NVL(p_etat, EtatNet),
           NOMBRE_NETTOYAGES = v_nombre,
           OBSERVATION = v_obs
     WHERE NumChambre = p_chambre
       AND DATE_NETTOYAGE = TRUNC(p_date);

    COMMIT;

EXCEPTION
    WHEN OTHERS THEN
        ROLLBACK;
        RAISE;
END modifier;




    -- Annulation logique : seul un nettoyage encore PROGRAMMER peut être annulé
    PROCEDURE annuler(p_chambre VARCHAR2, p_date DATE) IS
        v_net NETTOYAGE%ROWTYPE;
    BEGIN
        verifier_role('CHEF_PERSONNEL');
        v_net := lire_nettoyage(p_chambre, p_date);
        IF v_net.EtatNet <> 'PROGRAMMER' THEN
            pkg_messages.erreur(pkg_messages.c_etat_interdit, v_net.EtatNet || ' vers ANNULE');
        END IF;
        UPDATE NETTOYAGE SET EtatNet = 'ANNULE'
         WHERE NumChambre = p_chambre AND DATE_NETTOYAGE = TRUNC(p_date);
        COMMIT;
    EXCEPTION
        WHEN OTHERS THEN
            ROLLBACK;
            RAISE;
    END annuler;



    -- Consultation par numéro de chambre, date de nettoyage et/ou employée responsable
    FUNCTION chercher(p_chambre VARCHAR2 DEFAULT NULL,
                      p_date    DATE     DEFAULT NULL,
                      p_employe NUMBER   DEFAULT NULL) RETURN SYS_REFCURSOR IS
        v_cur SYS_REFCURSOR;
        v_imp NUMBER;
    BEGIN
        verifier_role('CHEF_PERSONNEL', 'RECEPTIONNISTE', 'FEMME_DE_CHAMBRE');
        v_imp := employe_impose;
        OPEN v_cur FOR
            SELECT n.NumChambre, n.DATE_NETTOYAGE, n.IdEmploye, e.NomEmp, e.PrenomEmp,
                   n.DemiJournee, n.NOMBRE_NETTOYAGES, n.OBSERVATION, n.EtatNet
              FROM NETTOYAGE n
              JOIN EMPLOYE e ON e.IdEmploye = n.IdEmploye
             WHERE (p_chambre IS NULL OR n.NumChambre = p_chambre)
               AND (p_date    IS NULL OR n.DATE_NETTOYAGE = TRUNC(p_date))
               AND (p_employe IS NULL OR n.IdEmploye = p_employe)
               AND (v_imp     IS NULL OR n.IdEmploye = v_imp)
             ORDER BY n.DATE_NETTOYAGE, n.DemiJournee, n.NumChambre;
        RETURN v_cur;
    END chercher;

    

    -- Nombre de nettoyages EFFECTUES (état TERMINER), éventuellement par chambre et par période
    FUNCTION nb_nettoyages(p_chambre VARCHAR2 DEFAULT NULL,
                           p_debut   DATE     DEFAULT NULL,
                           p_fin     DATE     DEFAULT NULL) RETURN NUMBER IS
        v_total NUMBER;
        v_imp   NUMBER;
    BEGIN
        verifier_role('CHEF_PERSONNEL', 'RECEPTIONNISTE', 'FEMME_DE_CHAMBRE');
        v_imp := employe_impose;
        SELECT NVL(SUM(NOMBRE_NETTOYAGES), 0) INTO v_total
          FROM NETTOYAGE
         WHERE EtatNet = 'TERMINER'
           AND (p_chambre IS NULL OR NumChambre = p_chambre)
           AND (p_debut   IS NULL OR DATE_NETTOYAGE >= TRUNC(p_debut))
           AND (p_fin     IS NULL OR DATE_NETTOYAGE <= TRUNC(p_fin))
           AND (v_imp     IS NULL OR IdEmploye = v_imp);
        RETURN v_total;
    END nb_nettoyages;

    -- Observations associées aux nettoyages (mêmes colonnes que chercher)
    FUNCTION observations(p_chambre VARCHAR2 DEFAULT NULL,
                          p_date    DATE     DEFAULT NULL) RETURN SYS_REFCURSOR IS
        v_cur SYS_REFCURSOR;
        v_imp NUMBER;
    BEGIN
        verifier_role('CHEF_PERSONNEL', 'RECEPTIONNISTE', 'FEMME_DE_CHAMBRE');
        v_imp := employe_impose;
        OPEN v_cur FOR
            SELECT n.NumChambre, n.DATE_NETTOYAGE, n.IdEmploye, e.NomEmp, e.PrenomEmp,
                   n.DemiJournee, n.NOMBRE_NETTOYAGES, n.OBSERVATION, n.EtatNet
              FROM NETTOYAGE n
              JOIN EMPLOYE e ON e.IdEmploye = n.IdEmploye
             WHERE n.OBSERVATION IS NOT NULL
               AND (p_chambre IS NULL OR n.NumChambre = p_chambre)
               AND (p_date    IS NULL OR n.DATE_NETTOYAGE = TRUNC(p_date))
               AND (v_imp     IS NULL OR n.IdEmploye = v_imp)
             ORDER BY n.DATE_NETTOYAGE, n.NumChambre;
        RETURN v_cur;
    END observations;

END pkg_nettoyage;
/
