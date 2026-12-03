-- =====================================================================
-- pkg_chambre.sql : cas d'utilisation "Gestion des chambres" (option b)
-- Prérequis : pkg_messages.sql, fn_role_courant.sql et pkg_reservation.sql
-- Exécuter le fichier entier avec F5 (connexion HOTEL).
-- =====================================================================

-------------------------------- SPECIFICATION ---------------------------
CREATE OR REPLACE PACKAGE pkg_chambre AS

    g_maj_maintenance BOOLEAN := FALSE;

    TYPE t_liste_equipements IS TABLE OF NUMBER INDEX BY PLS_INTEGER;

    FUNCTION nb_equipements(p_chambre CHAMBRE.NumChambre%TYPE) RETURN NUMBER;

    PROCEDURE ajouter(
        p_numero      IN CHAMBRE.NumChambre%TYPE,
        p_type        IN CHAMBRE.TypeChambre%TYPE,
        p_capacite    IN CHAMBRE.Capacite%TYPE,
        p_position    IN CHAMBRE.PositionMer%TYPE,
        p_prix        IN CHAMBRE.PRIX_NUIT%TYPE,
        p_equipements IN t_liste_equipements
    );

    PROCEDURE modifier(
        p_numero    IN CHAMBRE.NumChambre%TYPE,
        p_type      IN CHAMBRE.TypeChambre%TYPE DEFAULT NULL,
        p_capacite  IN CHAMBRE.Capacite%TYPE DEFAULT NULL,
        p_position  IN CHAMBRE.PositionMer%TYPE DEFAULT NULL,
        p_prix      IN CHAMBRE.PRIX_NUIT%TYPE DEFAULT NULL
    );

    PROCEDURE ajouter_equipement(
        p_numero  IN CHAMBRE.NumChambre%TYPE,
        p_idequip IN EQUIPEMENT.IdEquip%TYPE
    );

    PROCEDURE retirer_equipement(
        p_numero  IN CHAMBRE.NumChambre%TYPE,
        p_idequip IN EQUIPEMENT.IdEquip%TYPE
    );

    PROCEDURE mettre_en_maintenance(p_numero IN CHAMBRE.NumChambre%TYPE);
    PROCEDURE remettre_en_service(p_numero IN CHAMBRE.NumChambre%TYPE);

    FUNCTION consulter(p_numero IN CHAMBRE.NumChambre%TYPE) RETURN SYS_REFCURSOR;

    FUNCTION chercher(
        p_numchambre   IN CHAMBRE.NumChambre%TYPE DEFAULT NULL,
        p_typechambre  IN CHAMBRE.TypeChambre%TYPE DEFAULT NULL,
        p_statut       IN CHAMBRE.STATUT%TYPE DEFAULT NULL,
        p_capacite_min IN CHAMBRE.Capacite%TYPE DEFAULT NULL,
        p_position     IN CHAMBRE.PositionMer%TYPE DEFAULT NULL,
        p_prix_min     IN CHAMBRE.PRIX_NUIT%TYPE DEFAULT NULL,
        p_prix_max     IN CHAMBRE.PRIX_NUIT%TYPE DEFAULT NULL,
        p_equipement   IN EQUIPEMENT.LibelleEquip%TYPE DEFAULT NULL
    ) RETURN SYS_REFCURSOR;

END pkg_chambre;
/

-------------------------------- CORPS -----------------------------------
CREATE OR REPLACE PACKAGE BODY pkg_chambre AS

    ---------------------------------------------------------------------
    -- Fonctions et procédures PRIVEES
    ---------------------------------------------------------------------

    PROCEDURE verifier_role(p_role1 VARCHAR2, p_role2 VARCHAR2 DEFAULT NULL, p_role3 VARCHAR2 DEFAULT NULL) IS
        v_role VARCHAR2(30) := fn_role_courant;
    BEGIN
        IF v_role = 'PROPRIETAIRE' OR v_role = p_role1 OR v_role = p_role2 OR v_role = p_role3 THEN
            NULL;
        ELSE
            pkg_messages.erreur(pkg_messages.c_droit_insuffisant);
        END IF;
    END verifier_role;

    FUNCTION verifier_equipements(p_equipements IN t_liste_equipements) RETURN BOOLEAN IS
        v_nb_trouves NUMBER;
        i PLS_INTEGER;
        j PLS_INTEGER;
    BEGIN
        IF p_equipements.COUNT = 0 THEN
            RETURN FALSE;
        END IF;

        i := p_equipements.FIRST;
        WHILE i IS NOT NULL LOOP
            IF p_equipements(i) IS NULL THEN
                pkg_messages.erreur(pkg_messages.c_equipement_introuvable);
            END IF;

            SELECT COUNT(*) INTO v_nb_trouves
              FROM EQUIPEMENT
             WHERE IdEquip = p_equipements(i);

            IF v_nb_trouves = 0 THEN
                pkg_messages.erreur(pkg_messages.c_equipement_introuvable);
            END IF;

            j := p_equipements.NEXT(i);
            WHILE j IS NOT NULL LOOP
                IF p_equipements(i) = p_equipements(j) THEN
                    pkg_messages.erreur(pkg_messages.c_equipement_introuvable, 'equipement en doublon');
                END IF;
                j := p_equipements.NEXT(j);
            END LOOP;

            i := p_equipements.NEXT(i);
        END LOOP;

        RETURN TRUE;
    END verifier_equipements;

    ---------------------------------------------------------------------
    -- Fonctions et procédures PUBLIQUES
    ---------------------------------------------------------------------

    FUNCTION nb_equipements(p_chambre CHAMBRE.NumChambre%TYPE) RETURN NUMBER IS
        v_nombre NUMBER;
    BEGIN
        SELECT COUNT(*) INTO v_nombre
          FROM CHAMBRE_EQUIPEMENT
         WHERE NumChambre = p_chambre;
        RETURN v_nombre;
    END nb_equipements;

    PROCEDURE ajouter(
        p_numero      IN CHAMBRE.NumChambre%TYPE,
        p_type        IN CHAMBRE.TypeChambre%TYPE,
        p_capacite    IN CHAMBRE.Capacite%TYPE,
        p_position    IN CHAMBRE.PositionMer%TYPE,
        p_prix        IN CHAMBRE.PRIX_NUIT%TYPE,
        p_equipements IN t_liste_equipements
    ) IS
        v_existe NUMBER;
        i PLS_INTEGER;
    BEGIN
        verifier_role('CHEF_PERSONNEL');

        IF p_numero IS NULL OR p_type IS NULL OR p_capacite IS NULL
           OR p_position IS NULL OR p_prix IS NULL THEN
            pkg_messages.erreur(pkg_messages.c_capacite_invalide, 'caracteristiques obligatoires manquantes');
        END IF;

        IF p_capacite <= 0 THEN
            pkg_messages.erreur(pkg_messages.c_capacite_invalide);
        END IF;

        IF p_position NOT IN ('FACE_MER', 'VUE_MER', 'SANS_VUE') THEN
            pkg_messages.erreur(pkg_messages.c_position_invalide);
        END IF;

        IF p_prix < 0 THEN
            pkg_messages.erreur(pkg_messages.c_prix_invalide);
        END IF;

        SELECT COUNT(*) INTO v_existe FROM CHAMBRE WHERE NumChambre = p_numero;
        IF v_existe > 0 THEN
            pkg_messages.erreur(pkg_messages.c_chambre_existante);
        END IF;

        IF NOT verifier_equipements(p_equipements) THEN
            pkg_messages.erreur(pkg_messages.c_aucun_equipement);
        END IF;

        INSERT INTO CHAMBRE (NumChambre, TypeChambre, Capacite, PositionMer, PRIX_NUIT)
        VALUES (p_numero, p_type, p_capacite, p_position, p_prix);

        i := p_equipements.FIRST;
        WHILE i IS NOT NULL LOOP
            INSERT INTO CHAMBRE_EQUIPEMENT (NumChambre, IdEquip)
            VALUES (p_numero, p_equipements(i));
            i := p_equipements.NEXT(i);
        END LOOP;

        COMMIT;
    EXCEPTION
        WHEN OTHERS THEN
            ROLLBACK;
            RAISE;
    END ajouter;

    PROCEDURE modifier(
        p_numero    IN CHAMBRE.NumChambre%TYPE,
        p_type      IN CHAMBRE.TypeChambre%TYPE DEFAULT NULL,
        p_capacite  IN CHAMBRE.Capacite%TYPE DEFAULT NULL,
        p_position  IN CHAMBRE.PositionMer%TYPE DEFAULT NULL,
        p_prix      IN CHAMBRE.PRIX_NUIT%TYPE DEFAULT NULL
    ) IS
        v_existe NUMBER;
    BEGIN
        verifier_role('CHEF_PERSONNEL');

        SELECT COUNT(*) INTO v_existe FROM CHAMBRE WHERE NumChambre = p_numero;
        IF v_existe = 0 THEN
            pkg_messages.erreur(pkg_messages.c_chambre_introuvable);
        END IF;

        IF p_type IS NULL AND p_capacite IS NULL AND p_position IS NULL AND p_prix IS NULL THEN
            pkg_messages.erreur(pkg_messages.c_capacite_invalide, 'aucune modification fournie');
        END IF;

        IF p_capacite IS NOT NULL AND p_capacite <= 0 THEN
            pkg_messages.erreur(pkg_messages.c_capacite_invalide);
        END IF;

        IF p_position IS NOT NULL AND p_position NOT IN ('FACE_MER', 'VUE_MER', 'SANS_VUE') THEN
            pkg_messages.erreur(pkg_messages.c_position_invalide);
        END IF;

        IF p_prix IS NOT NULL AND p_prix < 0 THEN
            pkg_messages.erreur(pkg_messages.c_prix_invalide);
        END IF;

        UPDATE CHAMBRE
           SET TypeChambre = NVL(p_type, TypeChambre),
               Capacite    = NVL(p_capacite, Capacite),
               PositionMer = NVL(p_position, PositionMer),
               PRIX_NUIT   = NVL(p_prix, PRIX_NUIT)
         WHERE NumChambre = p_numero;

        COMMIT;
    EXCEPTION
        WHEN OTHERS THEN
            ROLLBACK;
            RAISE;
    END modifier;

    PROCEDURE ajouter_equipement(
        p_numero  IN CHAMBRE.NumChambre%TYPE,
        p_idequip IN EQUIPEMENT.IdEquip%TYPE
    ) IS
        v_existe NUMBER;
    BEGIN
        verifier_role('CHEF_PERSONNEL');

        SELECT COUNT(*) INTO v_existe FROM CHAMBRE WHERE NumChambre = p_numero;
        IF v_existe = 0 THEN
            pkg_messages.erreur(pkg_messages.c_chambre_introuvable);
        END IF;

        SELECT COUNT(*) INTO v_existe FROM EQUIPEMENT WHERE IdEquip = p_idequip;
        IF v_existe = 0 THEN
            pkg_messages.erreur(pkg_messages.c_equipement_introuvable);
        END IF;

        SELECT COUNT(*) INTO v_existe
          FROM CHAMBRE_EQUIPEMENT
         WHERE NumChambre = p_numero AND IdEquip = p_idequip;
        IF v_existe > 0 THEN
            pkg_messages.erreur(pkg_messages.c_equipement_introuvable, 'equipement deja associe');
        END IF;

        INSERT INTO CHAMBRE_EQUIPEMENT (NumChambre, IdEquip)
        VALUES (p_numero, p_idequip);

        COMMIT;
    EXCEPTION
        WHEN OTHERS THEN
            ROLLBACK;
            RAISE;
    END ajouter_equipement;

    PROCEDURE retirer_equipement(
        p_numero  IN CHAMBRE.NumChambre%TYPE,
        p_idequip IN EQUIPEMENT.IdEquip%TYPE
    ) IS
        v_existe NUMBER;
        v_nb_equipements NUMBER;
        v_numero_chambre CHAMBRE.NumChambre%TYPE;
    BEGIN
        verifier_role('CHEF_PERSONNEL');

        BEGIN
            SELECT NumChambre INTO v_numero_chambre
              FROM CHAMBRE
             WHERE NumChambre = p_numero
               FOR UPDATE;
        EXCEPTION
            WHEN NO_DATA_FOUND THEN
                pkg_messages.erreur(pkg_messages.c_chambre_introuvable);
        END;

        SELECT COUNT(*) INTO v_existe FROM EQUIPEMENT WHERE IdEquip = p_idequip;
        IF v_existe = 0 THEN
            pkg_messages.erreur(pkg_messages.c_equipement_introuvable);
        END IF;

        SELECT COUNT(*) INTO v_existe
          FROM CHAMBRE_EQUIPEMENT
         WHERE NumChambre = p_numero AND IdEquip = p_idequip;
        IF v_existe = 0 THEN
            pkg_messages.erreur(pkg_messages.c_equipement_introuvable, 'non associe a cette chambre');
        END IF;

        v_nb_equipements := nb_equipements(p_numero);
        IF v_nb_equipements <= 1 THEN
            pkg_messages.erreur(pkg_messages.c_aucun_equipement);
        END IF;

        DELETE FROM CHAMBRE_EQUIPEMENT
         WHERE NumChambre = p_numero AND IdEquip = p_idequip;

        COMMIT;
    EXCEPTION
        WHEN OTHERS THEN
            ROLLBACK;
            RAISE;
    END retirer_equipement;

    PROCEDURE mettre_en_maintenance(p_numero IN CHAMBRE.NumChambre%TYPE) IS
        v_statut CHAMBRE.STATUT%TYPE;
        v_nb_reservations NUMBER;
    BEGIN
        verifier_role('CHEF_PERSONNEL');

        SELECT STATUT INTO v_statut
          FROM CHAMBRE
         WHERE NumChambre = p_numero
           FOR UPDATE;

        IF v_statut = 'MAINTENANCE' THEN
            pkg_messages.erreur(pkg_messages.c_chambre_maintenance);
        END IF;

        SELECT COUNT(*) INTO v_nb_reservations
          FROM RESERVATION
         WHERE NumChambre = p_numero
           AND STATUT = 'CONFIRMEE'
           AND DATE_ARRIVEE <= TRUNC(SYSDATE)
           AND TRUNC(SYSDATE) < DATE_DEPART;

        IF v_nb_reservations > 0 THEN
            pkg_messages.erreur(pkg_messages.c_sejour_en_cours);
        END IF;

        g_maj_maintenance := TRUE;
        UPDATE CHAMBRE SET STATUT = 'MAINTENANCE' WHERE NumChambre = p_numero;
        g_maj_maintenance := FALSE;

        COMMIT;
    EXCEPTION
        WHEN NO_DATA_FOUND THEN
            g_maj_maintenance := FALSE;
            ROLLBACK;
            pkg_messages.erreur(pkg_messages.c_chambre_introuvable);
        WHEN OTHERS THEN
            g_maj_maintenance := FALSE;
            ROLLBACK;
            RAISE;
    END mettre_en_maintenance;

    PROCEDURE remettre_en_service(p_numero IN CHAMBRE.NumChambre%TYPE) IS
        v_statut CHAMBRE.STATUT%TYPE;
    BEGIN
        verifier_role('CHEF_PERSONNEL');

        SELECT STATUT INTO v_statut
          FROM CHAMBRE
         WHERE NumChambre = p_numero
           FOR UPDATE;

        IF v_statut <> 'MAINTENANCE' THEN
            pkg_messages.erreur(pkg_messages.c_pas_en_maintenance);
        END IF;

        g_maj_maintenance := TRUE;
        UPDATE CHAMBRE SET STATUT = 'DISPONIBLE' WHERE NumChambre = p_numero;
        g_maj_maintenance := FALSE;

        pkg_reservation.recalculer_statut_chambre(p_numero);

        COMMIT;
    EXCEPTION
        WHEN NO_DATA_FOUND THEN
            g_maj_maintenance := FALSE;
            ROLLBACK;
            pkg_messages.erreur(pkg_messages.c_chambre_introuvable);
        WHEN OTHERS THEN
            g_maj_maintenance := FALSE;
            ROLLBACK;
            RAISE;
    END remettre_en_service;

    FUNCTION consulter(p_numero IN CHAMBRE.NumChambre%TYPE) RETURN SYS_REFCURSOR IS
        v_resultat SYS_REFCURSOR;
        v_existe NUMBER;
    BEGIN
        verifier_role('CHEF_PERSONNEL', 'FEMME_DE_CHAMBRE');

        SELECT COUNT(*) INTO v_existe FROM CHAMBRE WHERE NumChambre = p_numero;
        IF v_existe = 0 THEN
            pkg_messages.erreur(pkg_messages.c_chambre_introuvable);
        END IF;

        OPEN v_resultat FOR
            SELECT c.NumChambre, c.TypeChambre, c.Capacite, c.PositionMer, c.PRIX_NUIT, c.STATUT,
                   NVL(LISTAGG(e.LibelleEquip, ', ') WITHIN GROUP (ORDER BY e.LibelleEquip), 'Aucun equipement') AS equipements
              FROM CHAMBRE c
              LEFT JOIN CHAMBRE_EQUIPEMENT ce ON c.NumChambre = ce.NumChambre
              LEFT JOIN EQUIPEMENT e ON ce.IdEquip = e.IdEquip
             WHERE c.NumChambre = p_numero
             GROUP BY c.NumChambre, c.TypeChambre, c.Capacite, c.PositionMer, c.PRIX_NUIT, c.STATUT;

        RETURN v_resultat;
    END consulter;

    FUNCTION chercher(
        p_numchambre   IN CHAMBRE.NumChambre%TYPE DEFAULT NULL,
        p_typechambre  IN CHAMBRE.TypeChambre%TYPE DEFAULT NULL,
        p_statut       IN CHAMBRE.STATUT%TYPE DEFAULT NULL,
        p_capacite_min IN CHAMBRE.Capacite%TYPE DEFAULT NULL,
        p_position     IN CHAMBRE.PositionMer%TYPE DEFAULT NULL,
        p_prix_min     IN CHAMBRE.PRIX_NUIT%TYPE DEFAULT NULL,
        p_prix_max     IN CHAMBRE.PRIX_NUIT%TYPE DEFAULT NULL,
        p_equipement   IN EQUIPEMENT.LibelleEquip%TYPE DEFAULT NULL
    ) RETURN SYS_REFCURSOR IS
        v_resultat SYS_REFCURSOR;
    BEGIN
        verifier_role('CHEF_PERSONNEL', 'FEMME_DE_CHAMBRE');

        IF p_prix_min IS NOT NULL AND p_prix_max IS NOT NULL AND p_prix_min > p_prix_max THEN
            pkg_messages.erreur(pkg_messages.c_prix_invalide, 'prix minimum superieur au prix maximum');
        END IF;

        OPEN v_resultat FOR
            SELECT c.NumChambre, c.TypeChambre, c.Capacite, c.PositionMer, c.PRIX_NUIT, c.STATUT,
                   NVL(LISTAGG(e.LibelleEquip, ', ') WITHIN GROUP (ORDER BY e.LibelleEquip), 'Aucun equipement') AS equipements
              FROM CHAMBRE c
              LEFT JOIN CHAMBRE_EQUIPEMENT ce ON c.NumChambre = ce.NumChambre
              LEFT JOIN EQUIPEMENT e ON ce.IdEquip = e.IdEquip
             WHERE (p_numchambre   IS NULL OR c.NumChambre = p_numchambre)
               AND (p_typechambre  IS NULL OR UPPER(c.TypeChambre) = UPPER(p_typechambre))
               AND (p_statut       IS NULL OR c.STATUT = UPPER(p_statut))
               AND (p_capacite_min IS NULL OR c.Capacite >= p_capacite_min)
               AND (p_position     IS NULL OR c.PositionMer = UPPER(p_position))
               AND (p_prix_min     IS NULL OR c.PRIX_NUIT >= p_prix_min)
               AND (p_prix_max     IS NULL OR c.PRIX_NUIT <= p_prix_max)
               AND (p_equipement   IS NULL OR EXISTS (
                       SELECT 1
                         FROM CHAMBRE_EQUIPEMENT ce2
                         JOIN EQUIPEMENT e2 ON ce2.IdEquip = e2.IdEquip
                        WHERE ce2.NumChambre = c.NumChambre
                          AND UPPER(e2.LibelleEquip) LIKE '%' || UPPER(p_equipement) || '%'
                   ))
             GROUP BY c.NumChambre, c.TypeChambre, c.Capacite, c.PositionMer, c.PRIX_NUIT, c.STATUT
             ORDER BY c.NumChambre;

        RETURN v_resultat;
    END chercher;

END pkg_chambre;
/