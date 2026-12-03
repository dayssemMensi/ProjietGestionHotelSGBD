-- =====================================================================
-- prc_journaliser.sql : écrit une alerte dans JOURNAL_ALERTES
-- Appelée par tous les triggers d'alertes (données, structure, connexions).
-- Exécuter le fichier entier avec F5 (connexion HOTEL).
--
-- Deux choix de conception :
--  1. TRANSACTION AUTONOME : l'alerte est enregistrée immédiatement et définitivement, même si
--     l'opération surveillée est ensuite annulée (ROLLBACK). Le journal garde donc aussi les tentatives.
--  2. AUCUNE ERREUR REMONTEE : une alerte ne doit jamais bloquer l'opération surveillée
--     (ni une connexion, ni un DROP). En cas de problème, l'alerte est simplement abandonnée.
-- =====================================================================
CREATE OR REPLACE PROCEDURE prc_journaliser(p_type   VARCHAR2,
                                            p_objet  VARCHAR2,
                                            p_detail VARCHAR2 DEFAULT NULL) IS
    PRAGMA AUTONOMOUS_TRANSACTION;
BEGIN
    INSERT INTO JOURNAL_ALERTES (IdAlerte, Utilisateur, TypeEvenement, Objet, Detail)
    VALUES (SEQ_JOURNAL.NEXTVAL,
            SUBSTR(SYS_CONTEXT('USERENV', 'SESSION_USER'), 1, 30),
            p_type,
            SUBSTR(p_objet, 1, 100),
            SUBSTR(p_detail, 1, 255));
    COMMIT;
EXCEPTION
    WHEN OTHERS THEN
        ROLLBACK;
END prc_journaliser;
/
