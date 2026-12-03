-- =====================================================================
-- tables.sql : les 11 tables finales du projet (Oracle 11g)
-- Ordre d'exécution : les tables parentes avant les tables enfants.
-- A exécuter APRES sequences.sql.
-- =====================================================================

-------------------------------- 1. CLIENT ------------------------------
-- NomClt = nom d'une personne physique OU raison sociale d'une société.
-- IdentifiantClt (CIN, passeport ou matricule fiscal) empêche d'ajouter deux fois le même client.
CREATE TABLE CLIENT (
    IdClt          NUMBER,
    TypeClt        VARCHAR2(10)  DEFAULT 'PHYSIQUE' NOT NULL,
    NomClt         VARCHAR2(100) NOT NULL,
    PrenomClt      VARCHAR2(50),
    IdentifiantClt VARCHAR2(30)  NOT NULL,
    TelClt         VARCHAR2(20),
    EmailClt       VARCHAR2(100),
    CONSTRAINT PK_CLIENT        PRIMARY KEY (IdClt),
    CONSTRAINT UQ_CLIENT_IDENT  UNIQUE (IdentifiantClt),
    CONSTRAINT CK_CLIENT_TYPE   CHECK (TypeClt IN ('PHYSIQUE', 'MORALE')),
    CONSTRAINT CK_CLIENT_PRENOM CHECK (TypeClt = 'MORALE' OR PrenomClt IS NOT NULL),
    CONSTRAINT CK_CLIENT_TEL    CHECK (TelClt IS NULL OR REGEXP_LIKE(TelClt, '^(\+216)?[2-579][0-9]{7}$')),
    CONSTRAINT CK_CLIENT_EMAIL  CHECK (EmailClt IS NULL OR REGEXP_LIKE(EmailClt, '^[A-Za-z0-9._%+-]+@[A-Za-z0-9.-]+\.[A-Za-z]{2,}$'))
);

-------------------------------- 2. CHAMBRE -----------------------------
-- Le numéro de chambre est un vrai numéro choisi par l'hôtel : pas de séquence.
CREATE TABLE CHAMBRE (
    NumChambre  VARCHAR2(10),
    TypeChambre VARCHAR2(30) NOT NULL,
    Capacite    NUMBER(2)    NOT NULL,
    PositionMer VARCHAR2(20) NOT NULL,
    PRIX_NUIT   NUMBER(10,2) NOT NULL,
    STATUT      VARCHAR2(20) DEFAULT 'DISPONIBLE' NOT NULL,
    CONSTRAINT PK_CHAMBRE        PRIMARY KEY (NumChambre),
    CONSTRAINT CK_CHAMBRE_CAP    CHECK (Capacite > 0),
    CONSTRAINT CK_CHAMBRE_PRIX   CHECK (PRIX_NUIT >= 0),
    CONSTRAINT CK_CHAMBRE_POS    CHECK (PositionMer IN ('FACE_MER', 'VUE_MER', 'SANS_VUE')),
    CONSTRAINT CK_CHAMBRE_STATUT CHECK (STATUT IN ('DISPONIBLE', 'OCCUPEE', 'MAINTENANCE'))
);

-------------------------------- 3. EQUIPEMENT --------------------------
CREATE TABLE EQUIPEMENT (
    IdEquip      NUMBER,
    LibelleEquip VARCHAR2(50) NOT NULL,
    CONSTRAINT PK_EQUIPEMENT     PRIMARY KEY (IdEquip),
    CONSTRAINT UQ_EQUIPEMENT_LIB UNIQUE (LibelleEquip)
);

-------------------------------- 4. CHAMBRE_EQUIPEMENT ------------------
CREATE TABLE CHAMBRE_EQUIPEMENT (
    NumChambre VARCHAR2(10) NOT NULL,
    IdEquip    NUMBER       NOT NULL,
    CONSTRAINT PK_CHAMBRE_EQUIP PRIMARY KEY (NumChambre, IdEquip),
    CONSTRAINT FK_CE_CHAMBRE    FOREIGN KEY (NumChambre) REFERENCES CHAMBRE (NumChambre),
    CONSTRAINT FK_CE_EQUIP      FOREIGN KEY (IdEquip)    REFERENCES EQUIPEMENT (IdEquip)
);

-------------------------------- 5. EMPLOYE -----------------------------
CREATE TABLE EMPLOYE (
    IdEmploye     NUMBER,
    NomEmp        VARCHAR2(50) NOT NULL,
    PrenomEmp     VARCHAR2(50) NOT NULL,
    TelEmp        VARCHAR2(20),
    EmailEmp      VARCHAR2(100),
    POSTE         VARCHAR2(50) NOT NULL,
    DATE_EMBAUCHE DATE DEFAULT SYSDATE,
    SALAIRE       NUMBER(10,2),
    STATUT        VARCHAR2(20) DEFAULT 'ACTIF' NOT NULL,
    CONSTRAINT PK_EMPLOYE         PRIMARY KEY (IdEmploye),
    CONSTRAINT UQ_EMPLOYE_EMAIL   UNIQUE (EmailEmp),
    CONSTRAINT CK_EMPLOYE_SALAIRE CHECK (SALAIRE IS NULL OR SALAIRE >= 0),
    CONSTRAINT CK_EMPLOYE_STATUT  CHECK (STATUT IN ('ACTIF', 'INACTIF')),
    CONSTRAINT CK_EMPLOYE_POSTE   CHECK (POSTE IN ('ADMINISTRATEUR', 'RECEPTIONNISTE', 'CHEF_PERSONNEL', 'FEMME_DE_CHAMBRE')),
    CONSTRAINT CK_EMPLOYE_TEL     CHECK (TelEmp IS NULL OR REGEXP_LIKE(TelEmp, '^(\+216)?[2-579][0-9]{7}$')),
    CONSTRAINT CK_EMPLOYE_EMAIL   CHECK (EmailEmp IS NULL OR REGEXP_LIKE(EmailEmp, '^[A-Za-z0-9._%+-]+@[A-Za-z0-9.-]+\.[A-Za-z]{2,}$'))
);

-------------------------------- 6. UTILISATEUR -------------------------
-- Doit être créée APRES EMPLOYE. Le mot de passe est stocké haché, jamais en clair.
CREATE TABLE UTILISATEUR (
    IdUtilisateur NUMBER,
    IdEmploye     NUMBER        NOT NULL,
    Login         VARCHAR2(20)  NOT NULL,
    MOT_DE_PASSE  VARCHAR2(255) NOT NULL,
    ROLE          VARCHAR2(20)  DEFAULT 'RECEPTIONNISTE' NOT NULL,
    CONSTRAINT PK_UTILISATEUR         PRIMARY KEY (IdUtilisateur),
    CONSTRAINT UQ_UTILISATEUR_LOGIN   UNIQUE (Login),
    CONSTRAINT UQ_UTILISATEUR_EMP     UNIQUE (IdEmploye),
    CONSTRAINT FK_UTILISATEUR_EMPLOYE FOREIGN KEY (IdEmploye) REFERENCES EMPLOYE (IdEmploye),
    CONSTRAINT CK_UTILISATEUR_ROLE    CHECK (ROLE IN ('ADMINISTRATEUR', 'RECEPTIONNISTE', 'CHEF_PERSONNEL', 'FEMME_DE_CHAMBRE'))
);

-------------------------------- 7. RESERVATION -------------------------
-- DATE_PAIEMENT vide = acompte non payé (annulation automatique le jour d'arrivée).
-- La règle "arrivée >= date du jour" est faite par un trigger (SYSDATE interdit dans un CHECK).
CREATE TABLE RESERVATION (
    NumReserv        NUMBER,
    IdClt            NUMBER       NOT NULL,
    NumChambre       VARCHAR2(10) NOT NULL,
    NbrPersonne      NUMBER(2)    NOT NULL,
    DATE_ARRIVEE     DATE         NOT NULL,
    DATE_DEPART      DATE         NOT NULL,
    DATE_RESERVATION DATE DEFAULT SYSDATE NOT NULL,
    DATE_PAIEMENT    DATE,
    STATUT VARCHAR2(20) DEFAULT 'EN_ATTENTE' NOT NULL,
    --STATUT           VARCHAR2(20) DEFAULT 'CONFIRMEE' NOT NULL,
    MONTANT_TOTAL    NUMBER(10,2) NOT NULL,
    MONTANT_RESERV   NUMBER(10,2) NOT NULL,
    CONSTRAINT PK_RESERVATION PRIMARY KEY (NumReserv),
    CONSTRAINT FK_RES_CLIENT  FOREIGN KEY (IdClt)      REFERENCES CLIENT (IdClt),
    CONSTRAINT FK_RES_CHAMBRE FOREIGN KEY (NumChambre) REFERENCES CHAMBRE (NumChambre),
    CONSTRAINT CK_RES_DATES   CHECK (DATE_DEPART > DATE_ARRIVEE),
    --CONSTRAINT CK_RES_STATUT  CHECK (STATUT IN ('CONFIRMEE', 'ANNULEE', 'TERMINEE')),
    CONSTRAINT CK_RES_STATUT CHECK (
    STATUT IN (
        'EN_ATTENTE',
        'CONFIRMEE',
        'ANNULEE',
        'TERMINEE',
        'NOSHOW'
    )
),
    CONSTRAINT CK_RES_NBR     CHECK (NbrPersonne > 0),
    CONSTRAINT CK_RES_MONTANT CHECK (MONTANT_TOTAL >= 0),
    CONSTRAINT CK_RES_ACOMPTE CHECK (MONTANT_RESERV > 0 AND MONTANT_RESERV <= MONTANT_TOTAL)
);

-------------------------------- 8. MOUVEMENTS_RESERVATION --------------
-- Historique des réservations. DATE_DEB et DATE_FIN = dates AVANT le mouvement.
CREATE TABLE MOUVEMENTS_RESERVATION (
    IdMouv         NUMBER,
    DATE_MOUV      DATE DEFAULT SYSDATE NOT NULL,
    NumReserv      NUMBER       NOT NULL,
    IdClt          NUMBER       NOT NULL,
    MONTANT_RESERV NUMBER(10,2),
    DATE_DEB       DATE,
    DATE_FIN       DATE,
    TypeMouv       VARCHAR2(20) NOT NULL,
    CONSTRAINT PK_MOUVEMENT PRIMARY KEY (IdMouv),
    CONSTRAINT FK_MOUV_RES  FOREIGN KEY (NumReserv) REFERENCES RESERVATION (NumReserv),
    CONSTRAINT CK_MOUV_TYPE CHECK (TypeMouv IN ('MODIF_DATES', 'ANNULATION'))
);

-------------------------------- 9. NOTIFICATION ------------------------
-- Trace durable des notifications envoyées aux clients.
CREATE TABLE NOTIFICATION (
    IdNotif   NUMBER,
    NumReserv NUMBER        NOT NULL,
    IdClt     NUMBER        NOT NULL,
    TypeNotif VARCHAR2(20)  NOT NULL,
    Message   VARCHAR2(500) NOT NULL,
    DateEnvoi DATE DEFAULT SYSDATE NOT NULL,
    CONSTRAINT PK_NOTIFICATION PRIMARY KEY (IdNotif),
    CONSTRAINT FK_NOTIF_RES    FOREIGN KEY (NumReserv) REFERENCES RESERVATION (NumReserv),
    CONSTRAINT FK_NOTIF_CLT    FOREIGN KEY (IdClt)     REFERENCES CLIENT (IdClt),
    CONSTRAINT CK_NOTIF_TYPE   CHECK (TypeNotif IN ('CONFIRMATION', 'RAPPEL', 'ANNULATION'))
);

-------------------------------- 10. NETTOYAGE --------------------------
-- 1 ligne = 1 chambre nettoyée à 1 date. Un 2e passage le même jour : NOMBRE_NETTOYAGES >= 2
-- avec OBSERVATION obligatoire. La date doit être sans heure.
CREATE TABLE NETTOYAGE (
    NumChambre        VARCHAR2(10) NOT NULL,
    DATE_NETTOYAGE    DATE         NOT NULL,
    IdEmploye         NUMBER       NOT NULL,
    DemiJournee       VARCHAR2(10) NOT NULL,
    NOMBRE_NETTOYAGES NUMBER DEFAULT 1 NOT NULL,
    OBSERVATION       VARCHAR2(255),
    EtatNet           VARCHAR2(20) DEFAULT 'PROGRAMMER' NOT NULL,
    CONSTRAINT PK_NETTOYAGE         PRIMARY KEY (NumChambre, DATE_NETTOYAGE),
    CONSTRAINT FK_NETTOYAGE_CHAMBRE FOREIGN KEY (NumChambre) REFERENCES CHAMBRE (NumChambre),
    CONSTRAINT FK_NETTOYAGE_EMPLOYE FOREIGN KEY (IdEmploye)  REFERENCES EMPLOYE (IdEmploye),
    CONSTRAINT CK_NETTOYAGE_ETAT    CHECK (EtatNet IN ('PROGRAMMER', 'ENCOURS', 'TERMINER', 'ANNULE')),
    CONSTRAINT CK_NETTOYAGE_DEMI    CHECK (DemiJournee IN ('MATIN', 'APRES_MIDI')),
    --CONSTRAINT CK_NETTOYAGE_NB      CHECK (NOMBRE_NETTOYAGES >= 1),
    CONSTRAINT CK_NETTOYAGE_NB CHECK (NOMBRE_NETTOYAGES >= 1
    AND NOMBRE_NETTOYAGES = TRUNC(NOMBRE_NETTOYAGES)),
    CONSTRAINT CK_NETTOYAGE_OBS     CHECK (NOMBRE_NETTOYAGES = 1 OR OBSERVATION IS NOT NULL),
    CONSTRAINT CK_NETTOYAGE_DATE    CHECK (DATE_NETTOYAGE = TRUNC(DATE_NETTOYAGE))
);

-------------------------------- 11. JOURNAL_ALERTES --------------------
-- Selon la consigne de l'enseignante : ni clé primaire, ni clé étrangère.
-- IdAlerte est un simple numéro d'ordre rempli par SEQ_JOURNAL (aucune contrainte dessus).
CREATE TABLE JOURNAL_ALERTES (
    IdAlerte      NUMBER,
    DATE_ALERTE   DATE DEFAULT SYSDATE NOT NULL,
    Utilisateur   VARCHAR2(30) NOT NULL,
    TypeEvenement VARCHAR2(20) NOT NULL,
    Objet         VARCHAR2(100),
    Detail        VARCHAR2(255),
    CONSTRAINT CK_JOURNAL_TYPE CHECK (TypeEvenement IN ('INSERT', 'UPDATE', 'DELETE', 'CREATE', 'ALTER', 'DROP', 'LOGON', 'LOGOFF'))
);
