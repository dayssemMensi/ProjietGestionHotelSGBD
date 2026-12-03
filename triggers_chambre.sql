-- =====================================================================
-- triggers_chambre.sql : les 4 triggers du cas "Gestion des chambres"
-- Prérequis : pkg_messages.sql (37 codes) et pkg_reservation.sql (avec g_maj_systeme) déjà exécutés.
-- Exécuter le fichier entier avec F5 (connexion HOTEL).
-- Aucun trigger ne fait de COMMIT.
-- =====================================================================

-------------------------------- T1 : contrôles des caractéristiques -----------
-- Mêmes messages que le package, pour toute insertion ou modification directe.

CREATE OR REPLACE TRIGGER trg_chambre_controles
BEFORE INSERT OR UPDATE ON CHAMBRE
FOR EACH ROW
BEGIN
    IF :NEW.Capacite <= 0 THEN
        pkg_messages.erreur(pkg_messages.c_capacite_invalide);
    END IF;

    IF :NEW.PRIX_NUIT < 0 THEN
        pkg_messages.erreur(pkg_messages.c_prix_invalide);
    END IF;

    IF :NEW.PositionMer NOT IN ('FACE_MER', 'VUE_MER', 'SANS_VUE') THEN
        pkg_messages.erreur(pkg_messages.c_position_invalide);
    END IF;
END trg_chambre_controles;
/

-------------------------------- T2 : statut géré par le système ---------------
-- Règle du sujet : le statut OCCUPEE / DISPONIBLE est mis à jour par trigger (à partir des réservations).
-- Une modification manuelle entre ces deux statuts est donc refusée. Sont permis :
--   - les mises à jour automatiques (indicateur pkg_reservation.g_maj_systeme),
--   - l'entrée en maintenance et la sortie de maintenance.
CREATE OR REPLACE TRIGGER trg_chambre_statut
BEFORE UPDATE OF STATUT ON CHAMBRE
FOR EACH ROW
BEGIN
    IF :OLD.STATUT <> :NEW.STATUT
       AND NOT pkg_reservation.g_maj_systeme
       AND NOT pkg_chambre.g_maj_maintenance THEN

        pkg_messages.erreur(
            pkg_messages.c_statut_chambre_interdit
        );

    END IF;
END trg_chambre_statut;
/

-------------------------------- T3 : pas de suppression de chambre ------------
-- Une chambre ne se supprime jamais : on la met en maintenance.
CREATE OR REPLACE TRIGGER trg_chambre_no_delete
BEFORE DELETE ON CHAMBRE
FOR EACH ROW
BEGIN
    pkg_messages.erreur(pkg_messages.c_suppression_interdite);
END trg_chambre_no_delete;
/
-------------------------------- T4 : au moins un équipement -------------------
-- Une chambre garde toujours au moins un équipement. Trigger composé : on note les chambres touchées
-- ligne par ligne, puis on compte APRES l'instruction (ORA-04091 sinon).
CREATE OR REPLACE TRIGGER trg_ce_minimum
FOR DELETE OR UPDATE OF NumChambre ON CHAMBRE_EQUIPEMENT
COMPOUND TRIGGER

    TYPE t_chambres IS TABLE OF CHAMBRE_EQUIPEMENT.NumChambre%TYPE
        INDEX BY PLS_INTEGER;

    g_chambres t_chambres;

    AFTER EACH ROW IS
    BEGIN
        -- Chambre concernée par la suppression ou le déplacement
        IF DELETING OR UPDATING('NumChambre') THEN
            g_chambres(g_chambres.COUNT + 1) := :OLD.NumChambre;
        END IF;
    END AFTER EACH ROW;

    AFTER STATEMENT IS
        v_existe NUMBER;
        v_nb     NUMBER;
    BEGIN
        FOR i IN 1 .. g_chambres.COUNT LOOP

            SELECT COUNT(*)
            INTO v_existe
            FROM CHAMBRE
            WHERE NumChambre = g_chambres(i);

            SELECT COUNT(*)
            INTO v_nb
            FROM CHAMBRE_EQUIPEMENT
            WHERE NumChambre = g_chambres(i);

            IF v_existe > 0 AND v_nb = 0 THEN
                pkg_messages.erreur(pkg_messages.c_aucun_equipement);
            END IF;

        END LOOP;

        g_chambres.DELETE;
    END AFTER STATEMENT;

END trg_ce_minimum;
/


























SELECT trigger_name, table_name, status, trigger_type, triggering_event
FROM user_triggers
WHERE table_name IN ('CHAMBRE', 'CHAMBRE_EQUIPEMENT')
ORDER BY table_name, trigger_name;

SELECT line, text
FROM user_source
WHERE name = 'PKG_MESSAGES'
  AND type = 'PACKAGE'
ORDER BY line;
