CREATE OR REPLACE VIEW V_MES_NETTOYAGES AS
SELECT n.NumChambre, n.DATE_NETTOYAGE, n.DemiJournee, n.NOMBRE_NETTOYAGES, n.OBSERVATION, n.EtatNet
  FROM NETTOYAGE n
  JOIN UTILISATEUR u ON u.IdEmploye = n.IdEmploye
 WHERE UPPER(u.Login) = UPPER(SYS_CONTEXT('USERENV', 'SESSION_USER'))
WITH READ ONLY;
-------------------------------- Planning des nettoyages -----------------
CREATE OR REPLACE VIEW V_PLANNING_NETTOYAGE AS
SELECT n.DATE_NETTOYAGE, n.DemiJournee, n.NumChambre, e.NomEmp, e.PrenomEmp,
       n.NOMBRE_NETTOYAGES, n.OBSERVATION, n.EtatNet
  FROM NETTOYAGE n
  JOIN EMPLOYE e ON e.IdEmploye = n.IdEmploye
WITH READ ONLY;
-------------------------------- Chambres --------------------------------
CREATE OR REPLACE VIEW V_CHAMBRES_CONSULTATION AS
SELECT c.NumChambre, c.TypeChambre, c.Capacite, c.PositionMer, c.PRIX_NUIT, c.STATUT,
       (SELECT LISTAGG(e.LibelleEquip, ', ') WITHIN GROUP (ORDER BY e.LibelleEquip)
          FROM CHAMBRE_EQUIPEMENT ce
          JOIN EQUIPEMENT e ON e.IdEquip = ce.IdEquip
         WHERE ce.NumChambre = c.NumChambre) AS EQUIPEMENTS
  FROM CHAMBRE c
WITH READ ONLY;
-------------------------------- Réservations ----------------------------
CREATE OR REPLACE VIEW V_RESERVATIONS_RECEPTION AS
SELECT r.NumReserv, c.NomClt, c.PrenomClt, r.NumChambre, r.DATE_ARRIVEE, r.DATE_DEPART,
       r.NbrPersonne, r.STATUT, r.MONTANT_TOTAL, r.MONTANT_RESERV,
       CASE WHEN r.DATE_PAIEMENT IS NULL THEN 'NON' ELSE 'OUI' END AS ACOMPTE_PAYE
  FROM RESERVATION r
  JOIN CLIENT c ON c.IdClt = r.IdClt
WITH READ ONLY;
-------------------------------- Notifications envoyées ------------------
CREATE OR REPLACE VIEW V_NOTIFICATIONS AS
SELECT n.DateEnvoi, n.TypeNotif, c.NomClt, c.PrenomClt, n.NumReserv, n.Message
  FROM NOTIFICATION n
  JOIN CLIENT c ON c.IdClt = n.IdClt
WITH READ ONLY;
-------------------------------- Personnel -------------------------------
-- Sans le salaire.
CREATE OR REPLACE VIEW V_PERSONNEL AS
SELECT IdEmploye, NomEmp, PrenomEmp, POSTE, STATUT, DATE_EMBAUCHE, TelEmp, EmailEmp
  FROM EMPLOYE
WITH READ ONLY;
-------------------------------- Journal des alertes ---------------------
CREATE OR REPLACE VIEW V_ALERTES_DONNEES AS
SELECT IdAlerte, DATE_ALERTE, Utilisateur, TypeEvenement, Objet, Detail
  FROM JOURNAL_ALERTES
 WHERE TypeEvenement IN ('INSERT', 'UPDATE', 'DELETE')
WITH READ ONLY;

CREATE OR REPLACE VIEW V_ALERTES_STRUCTURE AS
SELECT IdAlerte, DATE_ALERTE, Utilisateur, TypeEvenement, Objet, Detail
  FROM JOURNAL_ALERTES
 WHERE TypeEvenement IN ('CREATE', 'ALTER', 'DROP')
WITH READ ONLY;

CREATE OR REPLACE VIEW V_ALERTES_CONNEXIONS AS
SELECT IdAlerte, DATE_ALERTE, Utilisateur, TypeEvenement, Objet, Detail
  FROM JOURNAL_ALERTES
 WHERE TypeEvenement IN ('LOGON', 'LOGOFF')
WITH READ ONLY;
