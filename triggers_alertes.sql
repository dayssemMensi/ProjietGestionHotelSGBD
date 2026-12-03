-- =====================================================================
-- triggers_alertes.sql : alertes LMD (données) et LDD (structure) -> JOURNAL_ALERTES
-- Prérequis : prc_journaliser.sql déjà exécuté.
-- Exécuter le fichier entier avec F5 (connexion HOTEL).
--
-- LMD : un trigger par table surveillée (CLIENT, CHAMBRE, RESERVATION, NETTOYAGE, EMPLOYE, UTILISATEUR).
--       Une alerte par ligne touchée. Les tables alimentées automatiquement (NOTIFICATION,
--       MOUVEMENTS_RESERVATION) et le journal lui-même ne sont pas surveillés.
--       Le mot de passe des comptes n'apparaît jamais dans une alerte.
-- LDD : un trigger sur le schéma : CREATE, ALTER et DROP.
-- Les alertes sont écrites par prc_journaliser (transaction autonome) : elles survivent à un ROLLBACK
-- et ne bloquent jamais l'opération surveillée.
-- =====================================================================

-------------------------------- LMD : CLIENT ----------------------------
CREATE OR REPLACE TRIGGER trg_alerte_client
AFTER INSERT OR UPDATE OR DELETE ON CLIENT
FOR EACH ROW
BEGIN
    prc_journaliser(CASE WHEN INSERTING THEN 'INSERT' WHEN UPDATING THEN 'UPDATE' ELSE 'DELETE' END,
                    'CLIENT',
                    'Client numero ' || NVL(:NEW.IdClt, :OLD.IdClt));
END trg_alerte_client;
/

-------------------------------- LMD : CHAMBRE ---------------------------
-- Une mise à jour qui ne change aucune valeur (recalcul automatique du statut) n'est pas journalisée.
CREATE OR REPLACE TRIGGER trg_alerte_chambre
AFTER INSERT OR UPDATE OR DELETE ON CHAMBRE
FOR EACH ROW
BEGIN
    IF INSERTING OR DELETING
       OR :OLD.STATUT <> :NEW.STATUT
       OR :OLD.TypeChambre <> :NEW.TypeChambre
       OR :OLD.Capacite <> :NEW.Capacite
       OR :OLD.PositionMer <> :NEW.PositionMer
       OR :OLD.PRIX_NUIT <> :NEW.PRIX_NUIT THEN
        prc_journaliser(CASE WHEN INSERTING THEN 'INSERT' WHEN UPDATING THEN 'UPDATE' ELSE 'DELETE' END,
                        'CHAMBRE',
                        'Chambre ' || NVL(:NEW.NumChambre, :OLD.NumChambre)
                        || ' (statut ' || NVL(:NEW.STATUT, :OLD.STATUT) || ')');
    END IF;
END trg_alerte_chambre;
/

-------------------------------- LMD : RESERVATION -----------------------
CREATE OR REPLACE TRIGGER trg_alerte_reservation
AFTER INSERT OR UPDATE OR DELETE ON RESERVATION
FOR EACH ROW
BEGIN
    prc_journaliser(CASE WHEN INSERTING THEN 'INSERT' WHEN UPDATING THEN 'UPDATE' ELSE 'DELETE' END,
                    'RESERVATION',
                    'Reservation numero ' || NVL(:NEW.NumReserv, :OLD.NumReserv)
                    || ' (statut ' || NVL(:NEW.STATUT, :OLD.STATUT) || ')');
END trg_alerte_reservation;
/

-------------------------------- LMD : NETTOYAGE -------------------------
CREATE OR REPLACE TRIGGER trg_alerte_nettoyage
AFTER INSERT OR UPDATE OR DELETE ON NETTOYAGE
FOR EACH ROW
BEGIN
    prc_journaliser(CASE WHEN INSERTING THEN 'INSERT' WHEN UPDATING THEN 'UPDATE' ELSE 'DELETE' END,
                    'NETTOYAGE',
                    'Nettoyage chambre ' || NVL(:NEW.NumChambre, :OLD.NumChambre)
                    || ' du ' || TO_CHAR(NVL(:NEW.DATE_NETTOYAGE, :OLD.DATE_NETTOYAGE), 'DD/MM/YYYY')
                    || ' (etat ' || NVL(:NEW.EtatNet, :OLD.EtatNet) || ')');
END trg_alerte_nettoyage;
/

-------------------------------- LMD : EMPLOYE ---------------------------
CREATE OR REPLACE TRIGGER trg_alerte_employe
AFTER INSERT OR UPDATE OR DELETE ON EMPLOYE
FOR EACH ROW
BEGIN
    prc_journaliser(CASE WHEN INSERTING THEN 'INSERT' WHEN UPDATING THEN 'UPDATE' ELSE 'DELETE' END,
                    'EMPLOYE',
                    'Employe numero ' || NVL(:NEW.IdEmploye, :OLD.IdEmploye));
END trg_alerte_employe;
/

-------------------------------- LMD : UTILISATEUR -----------------------
CREATE OR REPLACE TRIGGER trg_alerte_utilisateur
AFTER INSERT OR UPDATE OR DELETE ON UTILISATEUR
FOR EACH ROW
BEGIN
    prc_journaliser(CASE WHEN INSERTING THEN 'INSERT' WHEN UPDATING THEN 'UPDATE' ELSE 'DELETE' END,
                    'UTILISATEUR',
                    'Compte numero ' || NVL(:NEW.IdUtilisateur, :OLD.IdUtilisateur)
                    || ' (login ' || NVL(:NEW.Login, :OLD.Login) || ')');
END trg_alerte_utilisateur;
/

-------------------------------- LDD : structure du schéma ---------------
-- Se déclenche après chaque CREATE, ALTER ou DROP dans le schéma HOTEL.
-- (Les autres ordres DDL, comme GRANT ou TRUNCATE, ne sont pas journalisés.)
CREATE OR REPLACE TRIGGER trg_alerte_ldd
AFTER DDL ON SCHEMA
BEGIN
    IF ORA_SYSEVENT IN ('CREATE', 'ALTER', 'DROP') THEN
        prc_journaliser(ORA_SYSEVENT,
                        ORA_DICT_OBJ_TYPE || ' ' || ORA_DICT_OBJ_NAME,
                        'Operation ' || ORA_SYSEVENT || ' sur ' || ORA_DICT_OBJ_TYPE || ' ' || ORA_DICT_OBJ_NAME);
    END IF;
END trg_alerte_ldd;
/
