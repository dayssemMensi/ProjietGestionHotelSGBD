-- =====================================================================
-- job_quotidien.sql : job planifié qui exécute le traitement quotidien des réservations
-- Prérequis : pkg_reservation.sql exécuté ; HOTEL doit posséder le droit CREATE JOB.
-- Exécuter le fichier entier avec F5 (connexion HOTEL).
--
-- Le job tourne chaque jour à 00:05 sous le compte HOTEL (rôle "propriétaire") et appelle
-- pkg_reservation.traitement_quotidien, qui enchaîne :
--   1. annuler_non_payees         : annule les réservations non payées dont le jour d'arrivée est atteint
--   2. terminer_sejours_echus     : passe à TERMINEE les séjours dont la date de départ est atteinte
--   3. synchroniser_statuts_chambres : recalcule OCCUPEE / DISPONIBLE de chaque chambre d'après les dates
--   4. envoyer_rappels            : enregistre le rappel (une seule fois) pour les arrivées proches
-- Pourquoi un job : aucun trigger ne se déclenche "à une date" ; c'est lui qui rend vraies les règles
-- "annulation automatique le jour d'arrivée" et "chambre occupée dès le début du séjour".
-- Le script peut être relancé : le job existant est remplacé.
-- =====================================================================
DECLARE
    v_nb NUMBER;
BEGIN
    SELECT COUNT(*) INTO v_nb FROM user_scheduler_jobs WHERE job_name = 'JOB_TRAITEMENT_QUOTIDIEN';
    IF v_nb > 0 THEN
        DBMS_SCHEDULER.DROP_JOB(job_name => 'JOB_TRAITEMENT_QUOTIDIEN', force => TRUE);
    END IF;

    DBMS_SCHEDULER.CREATE_JOB(
        job_name        => 'JOB_TRAITEMENT_QUOTIDIEN',
        job_type        => 'PLSQL_BLOCK',
        job_action      => 'BEGIN pkg_reservation.traitement_quotidien; END;',
        repeat_interval => 'FREQ=DAILY; BYHOUR=0; BYMINUTE=5; BYSECOND=0',
        enabled         => TRUE,
        auto_drop       => FALSE,
        comments        => 'Annulation des reservations non payees, fin des sejours, statuts des chambres, rappels');
END;
/

-- Vérification : le job existe, il est activé et sa prochaine exécution est planifiée
SELECT job_name, enabled, state, repeat_interval, next_run_date
  FROM user_scheduler_jobs
 WHERE job_name = 'JOB_TRAITEMENT_QUOTIDIEN';




SELECT trigger_name, triggering_event, status
FROM user_triggers
WHERE trigger_name IN ('TRG_ALERTE_LOGON', 'TRG_ALERTE_LOGOFF');

SELECT job_name, enabled, state, repeat_interval, next_run_date
FROM user_scheduler_jobs
WHERE job_name = 'JOB_TRAITEMENT_QUOTIDIEN';