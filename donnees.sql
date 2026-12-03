-- =====================================================================
-- TABLE CLIENT (16 tuples : personnes physiques et morales)
-- =====================================================================
INSERT INTO CLIENT (IdClt, TypeClt, NomClt, PrenomClt, IdentifiantClt, TelClt, EmailClt)
VALUES (SEQ_CLIENT.NEXTVAL, 'PHYSIQUE', 'Ben Ali', 'Karim', '08451290', '+21622458910', 'karim.benali@gmail.com');

INSERT INTO CLIENT (IdClt, TypeClt, NomClt, PrenomClt, IdentifiantClt, TelClt, EmailClt)
VALUES (SEQ_CLIENT.NEXTVAL, 'PHYSIQUE', 'Trabelsi', 'Sonia', '09124578', '+21698741236', 'sonia.trabelsi@yahoo.fr');

INSERT INTO CLIENT (IdClt, TypeClt, NomClt, PrenomClt, IdentifiantClt, TelClt, EmailClt)
VALUES (SEQ_CLIENT.NEXTVAL, 'PHYSIQUE', 'Mansouri', 'Youssef', '07894512', '+21655123489', 'youssef.mansouri@outlook.com');

INSERT INTO CLIENT (IdClt, TypeClt, NomClt, PrenomClt, IdentifiantClt, TelClt, EmailClt)
VALUES (SEQ_CLIENT.NEXTVAL, 'PHYSIQUE', 'Gharbi', 'Amira', '11458963', '+21629365478', 'amira.gharbi@gnet.tn');

INSERT INTO CLIENT (IdClt, TypeClt, NomClt, PrenomClt, IdentifiantClt, TelClt, EmailClt)
VALUES (SEQ_CLIENT.NEXTVAL, 'PHYSIQUE', 'Jlassi', 'Mehdi', '06587412', '+21671458962', 'mehdi.jlassi@topnet.tn');

INSERT INTO CLIENT (IdClt, TypeClt, NomClt, PrenomClt, IdentifiantClt, TelClt, EmailClt)
VALUES (SEQ_CLIENT.NEXTVAL, 'PHYSIQUE', 'Chebbi', 'Nadia', '09874561', '+21694561230', 'nadia.chebbi@gmail.com');

INSERT INTO CLIENT (IdClt, TypeClt, NomClt, PrenomClt, IdentifiantClt, TelClt, EmailClt)
VALUES (SEQ_CLIENT.NEXTVAL, 'PHYSIQUE', 'Mbarki', 'Walid', '08123698', '+21652147896', 'walid.mbarki@hotmail.com');

INSERT INTO CLIENT (IdClt, TypeClt, NomClt, PrenomClt, IdentifiantClt, TelClt, EmailClt)
VALUES (SEQ_CLIENT.NEXTVAL, 'PHYSIQUE', 'Khelifi', 'Salma', '12045879', '+21624789654', 'salma.khelifi@gmail.com');

INSERT INTO CLIENT (IdClt, TypeClt, NomClt, PrenomClt, IdentifiantClt, TelClt, EmailClt)
VALUES (SEQ_CLIENT.NEXTVAL, 'PHYSIQUE', 'Moreau', 'Jean-Luc', 'PFR984512', '+21631458792', 'jl.moreau@orange.fr');

INSERT INTO CLIENT (IdClt, TypeClt, NomClt, PrenomClt, IdentifiantClt, TelClt, EmailClt)
VALUES (SEQ_CLIENT.NEXTVAL, 'PHYSIQUE', 'Rossi', 'Elena', 'PIT741258', '+21641258963', 'elena.rossi@libero.it');

INSERT INTO CLIENT (IdClt, TypeClt, NomClt, PrenomClt, IdentifiantClt, TelClt, EmailClt)
VALUES (SEQ_CLIENT.NEXTVAL, 'PHYSIQUE', 'Dridi', 'Hatem', '07412589', '97456123', 'hatem.dridi@tunisie-telecom.tn');

INSERT INTO CLIENT (IdClt, TypeClt, NomClt, PrenomClt, IdentifiantClt, TelClt, EmailClt)
VALUES (SEQ_CLIENT.NEXTVAL, 'PHYSIQUE', 'Ayari', 'Ines', '11895623', '21589632', 'ines.ayari@gmail.com');

INSERT INTO CLIENT (IdClt, TypeClt, NomClt, PrenomClt, IdentifiantClt, TelClt, EmailClt)
VALUES (SEQ_CLIENT.NEXTVAL, 'MORALE', 'Carthage Voyages & Tours', NULL, 'MF1245890A', '+21671894560', 'reservation@carthagevoyages.tn');

INSERT INTO CLIENT (IdClt, TypeClt, NomClt, PrenomClt, IdentifiantClt, TelClt, EmailClt)
VALUES (SEQ_CLIENT.NEXTVAL, 'MORALE', 'Societe Tunisienne d''Informatique', NULL, 'MF0987451B', '+21671236589', 'seminaires@sti-tunisie.com');

INSERT INTO CLIENT (IdClt, TypeClt, NomClt, PrenomClt, IdentifiantClt, TelClt, EmailClt)
VALUES (SEQ_CLIENT.NEXTVAL, 'MORALE', 'Mediterranee Consulting Group', NULL, 'MF1452369C', '+21670458912', 'contact@med-consulting.tn');

INSERT INTO CLIENT (IdClt, TypeClt, NomClt, PrenomClt, IdentifiantClt, TelClt, EmailClt)
VALUES (SEQ_CLIENT.NEXTVAL, 'MORALE', 'Agence Jasmin Evenements', NULL, 'MF1689452D', '+21673458961', 'events@jasmin-agence.tn');

COMMIT;

SELECT COUNT(*) AS NB_CLIENTS FROM CLIENT;



-- =====================================================================
-- TABLE EQUIPEMENT (15 tuples)
-- =====================================================================
SET DEFINE OFF;

INSERT INTO EQUIPEMENT (IdEquip, LibelleEquip) VALUES (SEQ_EQUIPEMENT.NEXTVAL, 'Climatisation reversible');
INSERT INTO EQUIPEMENT (IdEquip, LibelleEquip) VALUES (SEQ_EQUIPEMENT.NEXTVAL, 'Wi-Fi haut debit fibre');
INSERT INTO EQUIPEMENT (IdEquip, LibelleEquip) VALUES (SEQ_EQUIPEMENT.NEXTVAL, 'Television Smart TV 55 pouces');
INSERT INTO EQUIPEMENT (IdEquip, LibelleEquip) VALUES (SEQ_EQUIPEMENT.NEXTVAL, 'Coffre-fort electronique');
INSERT INTO EQUIPEMENT (IdEquip, LibelleEquip) VALUES (SEQ_EQUIPEMENT.NEXTVAL, 'Mini-bar garni');
INSERT INTO EQUIPEMENT (IdEquip, LibelleEquip) VALUES (SEQ_EQUIPEMENT.NEXTVAL, 'Balcon prive amenage');
INSERT INTO EQUIPEMENT (IdEquip, LibelleEquip) VALUES (SEQ_EQUIPEMENT.NEXTVAL, 'Jacuzzi privatif');
INSERT INTO EQUIPEMENT (IdEquip, LibelleEquip) VALUES (SEQ_EQUIPEMENT.NEXTVAL, 'Machine a cafe Nespresso');
INSERT INTO EQUIPEMENT (IdEquip, LibelleEquip) VALUES (SEQ_EQUIPEMENT.NEXTVAL, 'Seche-cheveux professionnel');
INSERT INTO EQUIPEMENT (IdEquip, LibelleEquip) VALUES (SEQ_EQUIPEMENT.NEXTVAL, 'Telephone ligne directe');
INSERT INTO EQUIPEMENT (IdEquip, LibelleEquip) VALUES (SEQ_EQUIPEMENT.NEXTVAL, 'Bureau de travail ergonomique');
INSERT INTO EQUIPEMENT (IdEquip, LibelleEquip) VALUES (SEQ_EQUIPEMENT.NEXTVAL, 'Peignoirs et chaussons de bain');
INSERT INTO EQUIPEMENT (IdEquip, LibelleEquip) VALUES (SEQ_EQUIPEMENT.NEXTVAL, 'Kitchenette equipee');
INSERT INTO EQUIPEMENT (IdEquip, LibelleEquip) VALUES (SEQ_EQUIPEMENT.NEXTVAL, 'Systeme domotique eclairage');
INSERT INTO EQUIPEMENT (IdEquip, LibelleEquip) VALUES (SEQ_EQUIPEMENT.NEXTVAL, 'Acces direct terrasse panoramique');

COMMIT;

SELECT COUNT(*) AS NB_EQUIPEMENTS FROM EQUIPEMENT;


-- =====================================================================
-- TABLE CHAMBRE (16 tuples : types, vues et statuts varies)
-- =====================================================================
INSERT INTO CHAMBRE (NumChambre, TypeChambre, Capacite, PositionMer, PRIX_NUIT, STATUT)
VALUES ('CH-101', 'Single Standard', 1, 'SANS_VUE', 110.00, 'DISPONIBLE');

INSERT INTO CHAMBRE (NumChambre, TypeChambre, Capacite, PositionMer, PRIX_NUIT, STATUT)
VALUES ('CH-102', 'Single Vue Mer', 1, 'VUE_MER', 145.00, 'DISPONIBLE');

INSERT INTO CHAMBRE (NumChambre, TypeChambre, Capacite, PositionMer, PRIX_NUIT, STATUT)
VALUES ('CH-103', 'Double Confort', 2, 'SANS_VUE', 180.00, 'DISPONIBLE');

INSERT INTO CHAMBRE (NumChambre, TypeChambre, Capacite, PositionMer, PRIX_NUIT, STATUT)
VALUES ('CH-104', 'Double Vue Mer', 2, 'VUE_MER', 220.00, 'DISPONIBLE');

INSERT INTO CHAMBRE (NumChambre, TypeChambre, Capacite, PositionMer, PRIX_NUIT, STATUT)
VALUES ('CH-105', 'Double Standard', 2, 'SANS_VUE', 175.00, 'MAINTENANCE');

INSERT INTO CHAMBRE (NumChambre, TypeChambre, Capacite, PositionMer, PRIX_NUIT, STATUT)
VALUES ('CH-201', 'Double Face Mer', 2, 'FACE_MER', 260.00, 'DISPONIBLE');

INSERT INTO CHAMBRE (NumChambre, TypeChambre, Capacite, PositionMer, PRIX_NUIT, STATUT)
VALUES ('CH-202', 'Triple Confort', 3, 'SANS_VUE', 250.00, 'DISPONIBLE');

INSERT INTO CHAMBRE (NumChambre, TypeChambre, Capacite, PositionMer, PRIX_NUIT, STATUT)
VALUES ('CH-203', 'Triple Vue Mer', 3, 'VUE_MER', 310.00, 'DISPONIBLE');

INSERT INTO CHAMBRE (NumChambre, TypeChambre, Capacite, PositionMer, PRIX_NUIT, STATUT)
VALUES ('CH-204', 'Triple Face Mer', 3, 'FACE_MER', 350.00, 'DISPONIBLE');

INSERT INTO CHAMBRE (NumChambre, TypeChambre, Capacite, PositionMer, PRIX_NUIT, STATUT)
VALUES ('CH-205', 'Familiale Jardin', 4, 'SANS_VUE', 340.00, 'DISPONIBLE');

INSERT INTO CHAMBRE (NumChambre, TypeChambre, Capacite, PositionMer, PRIX_NUIT, STATUT)
VALUES ('CH-301', 'Familiale Vue Mer', 4, 'VUE_MER', 410.00, 'DISPONIBLE');

INSERT INTO CHAMBRE (NumChambre, TypeChambre, Capacite, PositionMer, PRIX_NUIT, STATUT)
VALUES ('CH-302', 'Suite Junior Vue Mer', 2, 'VUE_MER', 480.00, 'DISPONIBLE');

INSERT INTO CHAMBRE (NumChambre, TypeChambre, Capacite, PositionMer, PRIX_NUIT, STATUT)
VALUES ('CH-303', 'Suite Junior Face Mer', 2, 'FACE_MER', 540.00, 'DISPONIBLE');

INSERT INTO CHAMBRE (NumChambre, TypeChambre, Capacite, PositionMer, PRIX_NUIT, STATUT)
VALUES ('CH-304', 'Suite Executive', 3, 'FACE_MER', 620.00, 'MAINTENANCE');

INSERT INTO CHAMBRE (NumChambre, TypeChambre, Capacite, PositionMer, PRIX_NUIT, STATUT)
VALUES ('CH-401', 'Suite Ambassadeur', 4, 'FACE_MER', 750.00, 'DISPONIBLE');

INSERT INTO CHAMBRE (NumChambre, TypeChambre, Capacite, PositionMer, PRIX_NUIT, STATUT)
VALUES ('CH-402', 'Suite Presidentielle', 4, 'FACE_MER', 980.00, 'DISPONIBLE');

COMMIT;

SELECT COUNT(*) AS NB_CHAMBRES FROM CHAMBRE;



-- =====================================================================
-- TABLE CHAMBRE_EQUIPEMENT (46 tuples : >= 1 equipement par chambre)
-- =====================================================================
-- CH-101 : 1 seul equipement (ideal pour tester le refus de retrait du dernier equipement)
INSERT INTO CHAMBRE_EQUIPEMENT (NumChambre, IdEquip) VALUES ('CH-101', 1);

-- CH-102 : 2 equipements (ideal pour tester un retrait autorise)
INSERT INTO CHAMBRE_EQUIPEMENT (NumChambre, IdEquip) VALUES ('CH-102', 1);
INSERT INTO CHAMBRE_EQUIPEMENT (NumChambre, IdEquip) VALUES ('CH-102', 2);

-- CH-103 & CH-104
INSERT INTO CHAMBRE_EQUIPEMENT (NumChambre, IdEquip) VALUES ('CH-103', 1);
INSERT INTO CHAMBRE_EQUIPEMENT (NumChambre, IdEquip) VALUES ('CH-103', 2);
INSERT INTO CHAMBRE_EQUIPEMENT (NumChambre, IdEquip) VALUES ('CH-103', 9);
INSERT INTO CHAMBRE_EQUIPEMENT (NumChambre, IdEquip) VALUES ('CH-104', 1);
INSERT INTO CHAMBRE_EQUIPEMENT (NumChambre, IdEquip) VALUES ('CH-104', 2);
INSERT INTO CHAMBRE_EQUIPEMENT (NumChambre, IdEquip) VALUES ('CH-104', 6);

-- CH-105 (Maintenance)
INSERT INTO CHAMBRE_EQUIPEMENT (NumChambre, IdEquip) VALUES ('CH-105', 1);
INSERT INTO CHAMBRE_EQUIPEMENT (NumChambre, IdEquip) VALUES ('CH-105', 2);

-- CH-201 a CH-205
INSERT INTO CHAMBRE_EQUIPEMENT (NumChambre, IdEquip) VALUES ('CH-201', 1);
INSERT INTO CHAMBRE_EQUIPEMENT (NumChambre, IdEquip) VALUES ('CH-201', 2);
INSERT INTO CHAMBRE_EQUIPEMENT (NumChambre, IdEquip) VALUES ('CH-201', 3);
INSERT INTO CHAMBRE_EQUIPEMENT (NumChambre, IdEquip) VALUES ('CH-201', 6);

INSERT INTO CHAMBRE_EQUIPEMENT (NumChambre, IdEquip) VALUES ('CH-202', 1);
INSERT INTO CHAMBRE_EQUIPEMENT (NumChambre, IdEquip) VALUES ('CH-202', 2);
INSERT INTO CHAMBRE_EQUIPEMENT (NumChambre, IdEquip) VALUES ('CH-202', 10);

INSERT INTO CHAMBRE_EQUIPEMENT (NumChambre, IdEquip) VALUES ('CH-203', 1);
INSERT INTO CHAMBRE_EQUIPEMENT (NumChambre, IdEquip) VALUES ('CH-203', 2);
INSERT INTO CHAMBRE_EQUIPEMENT (NumChambre, IdEquip) VALUES ('CH-203', 4);
INSERT INTO CHAMBRE_EQUIPEMENT (NumChambre, IdEquip) VALUES ('CH-203', 6);

INSERT INTO CHAMBRE_EQUIPEMENT (NumChambre, IdEquip) VALUES ('CH-204', 1);
INSERT INTO CHAMBRE_EQUIPEMENT (NumChambre, IdEquip) VALUES ('CH-204', 2);
INSERT INTO CHAMBRE_EQUIPEMENT (NumChambre, IdEquip) VALUES ('CH-204', 5);
INSERT INTO CHAMBRE_EQUIPEMENT (NumChambre, IdEquip) VALUES ('CH-204', 6);

INSERT INTO CHAMBRE_EQUIPEMENT (NumChambre, IdEquip) VALUES ('CH-205', 1);
INSERT INTO CHAMBRE_EQUIPEMENT (NumChambre, IdEquip) VALUES ('CH-205', 2);
INSERT INTO CHAMBRE_EQUIPEMENT (NumChambre, IdEquip) VALUES ('CH-205', 13);

-- CH-301 a CH-304
INSERT INTO CHAMBRE_EQUIPEMENT (NumChambre, IdEquip) VALUES ('CH-301', 1);
INSERT INTO CHAMBRE_EQUIPEMENT (NumChambre, IdEquip) VALUES ('CH-301', 2);
INSERT INTO CHAMBRE_EQUIPEMENT (NumChambre, IdEquip) VALUES ('CH-301', 3);
INSERT INTO CHAMBRE_EQUIPEMENT (NumChambre, IdEquip) VALUES ('CH-301', 13);

INSERT INTO CHAMBRE_EQUIPEMENT (NumChambre, IdEquip) VALUES ('CH-302', 1);
INSERT INTO CHAMBRE_EQUIPEMENT (NumChambre, IdEquip) VALUES ('CH-302', 2);
INSERT INTO CHAMBRE_EQUIPEMENT (NumChambre, IdEquip) VALUES ('CH-302', 5);
INSERT INTO CHAMBRE_EQUIPEMENT (NumChambre, IdEquip) VALUES ('CH-302', 8);

INSERT INTO CHAMBRE_EQUIPEMENT (NumChambre, IdEquip) VALUES ('CH-303', 1);
INSERT INTO CHAMBRE_EQUIPEMENT (NumChambre, IdEquip) VALUES ('CH-303', 2);
INSERT INTO CHAMBRE_EQUIPEMENT (NumChambre, IdEquip) VALUES ('CH-303', 7);
INSERT INTO CHAMBRE_EQUIPEMENT (NumChambre, IdEquip) VALUES ('CH-303', 12);

INSERT INTO CHAMBRE_EQUIPEMENT (NumChambre, IdEquip) VALUES ('CH-304', 1);
INSERT INTO CHAMBRE_EQUIPEMENT (NumChambre, IdEquip) VALUES ('CH-304', 4);
INSERT INTO CHAMBRE_EQUIPEMENT (NumChambre, IdEquip) VALUES ('CH-304', 11);

-- CH-401 & CH-402 (Suites haut de gamme)
INSERT INTO CHAMBRE_EQUIPEMENT (NumChambre, IdEquip) VALUES ('CH-401', 1);
INSERT INTO CHAMBRE_EQUIPEMENT (NumChambre, IdEquip) VALUES ('CH-401', 2);
INSERT INTO CHAMBRE_EQUIPEMENT (NumChambre, IdEquip) VALUES ('CH-401', 7);
INSERT INTO CHAMBRE_EQUIPEMENT (NumChambre, IdEquip) VALUES ('CH-401', 8);
INSERT INTO CHAMBRE_EQUIPEMENT (NumChambre, IdEquip) VALUES ('CH-401', 14);

INSERT INTO CHAMBRE_EQUIPEMENT (NumChambre, IdEquip) VALUES ('CH-402', 1);
INSERT INTO CHAMBRE_EQUIPEMENT (NumChambre, IdEquip) VALUES ('CH-402', 2);
INSERT INTO CHAMBRE_EQUIPEMENT (NumChambre, IdEquip) VALUES ('CH-402', 3);
INSERT INTO CHAMBRE_EQUIPEMENT (NumChambre, IdEquip) VALUES ('CH-402', 7);
INSERT INTO CHAMBRE_EQUIPEMENT (NumChambre, IdEquip) VALUES ('CH-402', 12);
INSERT INTO CHAMBRE_EQUIPEMENT (NumChambre, IdEquip) VALUES ('CH-402', 15);

COMMIT;

SELECT COUNT(*) AS NB_CHAMBRE_EQUIP FROM CHAMBRE_EQUIPEMENT;




-- =====================================================================
-- TABLE EMPLOYE (9 tuples : tous les postes et statuts ACTIF / INACTIF)
-- =====================================================================
INSERT INTO EMPLOYE (IdEmploye, NomEmp, PrenomEmp, POSTE, TelEmp, EmailEmp, STATUT)
VALUES (SEQ_EMPLOYE.NEXTVAL, 'Ben Salah', 'Tarek', 'ADMINISTRATEUR', '+21620147852', 'tarek.bensalah@hotel-azur.tn', 'ACTIF');

INSERT INTO EMPLOYE (IdEmploye, NomEmp, PrenomEmp, POSTE, TelEmp, EmailEmp, STATUT)
VALUES (SEQ_EMPLOYE.NEXTVAL, 'Maalej', 'Henda', 'CHEF_PERSONNEL', '+21698254136', 'henda.maalej@hotel-azur.tn', 'ACTIF');

INSERT INTO EMPLOYE (IdEmploye, NomEmp, PrenomEmp, POSTE, TelEmp, EmailEmp, STATUT)
VALUES (SEQ_EMPLOYE.NEXTVAL, 'Zouari', 'Sami', 'RECEPTIONNISTE', '+21654789632', 'sami.zouari@hotel-azur.tn', 'ACTIF');

INSERT INTO EMPLOYE (IdEmploye, NomEmp, PrenomEmp, POSTE, TelEmp, EmailEmp, STATUT)
VALUES (SEQ_EMPLOYE.NEXTVAL, 'Chaabane', 'Leila', 'RECEPTIONNISTE', '+21628963147', 'leila.chaabane@hotel-azur.tn', 'ACTIF');

INSERT INTO EMPLOYE (IdEmploye, NomEmp, PrenomEmp, POSTE, TelEmp, EmailEmp, STATUT)
VALUES (SEQ_EMPLOYE.NEXTVAL, 'Haddad', 'Amina', 'FEMME_DE_CHAMBRE', '+21695123478', 'amina.haddad@hotel-azur.tn', 'ACTIF');

INSERT INTO EMPLOYE (IdEmploye, NomEmp, PrenomEmp, POSTE, TelEmp, EmailEmp, STATUT)
VALUES (SEQ_EMPLOYE.NEXTVAL, 'Karray', 'Sonia', 'FEMME_DE_CHAMBRE', '+21651478963', 'sonia.karray@hotel-azur.tn', 'ACTIF');

INSERT INTO EMPLOYE (IdEmploye, NomEmp, PrenomEmp, POSTE, TelEmp, EmailEmp, STATUT)
VALUES (SEQ_EMPLOYE.NEXTVAL, 'Ferjani', 'Meriem', 'FEMME_DE_CHAMBRE', '+21623654987', 'meriem.ferjani@hotel-azur.tn', 'ACTIF');

INSERT INTO EMPLOYE (IdEmploye, NomEmp, PrenomEmp, POSTE, TelEmp, EmailEmp, STATUT)
VALUES (SEQ_EMPLOYE.NEXTVAL, 'Tlili', 'Rim', 'FEMME_DE_CHAMBRE', '+21692456781', 'rim.tlili@hotel-azur.tn', 'ACTIF');

INSERT INTO EMPLOYE (IdEmploye, NomEmp, PrenomEmp, POSTE, TelEmp, EmailEmp, STATUT)
VALUES (SEQ_EMPLOYE.NEXTVAL, 'Bouazizi', 'Fatma', 'FEMME_DE_CHAMBRE', '+21658741963', 'fatma.bouazizi@hotel-azur.tn', 'INACTIF');

COMMIT;

SELECT IdEmploye, NomEmp, PrenomEmp, POSTE, STATUT FROM EMPLOYE ORDER BY IdEmploye;



-- =====================================================================
-- TABLE UTILISATEUR (15 tuples : comptes relies aux employes et roles)
-- =====================================================================
INSERT INTO UTILISATEUR (IdUtilisateur, IdEmploye, Login, MOT_DE_PASSE, ROLE)
VALUES (SEQ_UTILISATEUR.NEXTVAL, 1, 'ADMIN_TAREK', 'Adm@2026#Tk', 'ADMINISTRATEUR');

INSERT INTO UTILISATEUR (IdUtilisateur, IdEmploye, Login, MOT_DE_PASSE, ROLE)
VALUES (SEQ_UTILISATEUR.NEXTVAL, 2, 'CHEF_HENDA', 'Chf@2026#Hd', 'CHEF_PERSONNEL');

INSERT INTO UTILISATEUR (IdUtilisateur, IdEmploye, Login, MOT_DE_PASSE, ROLE)
VALUES (SEQ_UTILISATEUR.NEXTVAL, 3, 'RECEP_SAMI', 'Rec@2026#Sm', 'RECEPTIONNISTE');

INSERT INTO UTILISATEUR (IdUtilisateur, IdEmploye, Login, MOT_DE_PASSE, ROLE)
VALUES (SEQ_UTILISATEUR.NEXTVAL, 4, 'RECEP_LEILA', 'Rec@2026#Ll', 'RECEPTIONNISTE');

INSERT INTO UTILISATEUR (IdUtilisateur, IdEmploye, Login, MOT_DE_PASSE, ROLE)
VALUES (SEQ_UTILISATEUR.NEXTVAL, 5, 'FDC_AMINA', 'Fdc@2026#Am', 'FEMME_DE_CHAMBRE');

INSERT INTO UTILISATEUR (IdUtilisateur, IdEmploye, Login, MOT_DE_PASSE, ROLE)
VALUES (SEQ_UTILISATEUR.NEXTVAL, 6, 'FDC_SONIA', 'Fdc@2026#Sn', 'FEMME_DE_CHAMBRE');

INSERT INTO UTILISATEUR (IdUtilisateur, IdEmploye, Login, MOT_DE_PASSE, ROLE)
VALUES (SEQ_UTILISATEUR.NEXTVAL, 7, 'FDC_MERIEM', 'Fdc@2026#Mr', 'FEMME_DE_CHAMBRE');

INSERT INTO UTILISATEUR (IdUtilisateur, IdEmploye, Login, MOT_DE_PASSE, ROLE)
VALUES (SEQ_UTILISATEUR.NEXTVAL, 8, 'FDC_RIM', 'Fdc@2026#Rm', 'FEMME_DE_CHAMBRE');

INSERT INTO UTILISATEUR (IdUtilisateur, IdEmploye, Login, MOT_DE_PASSE, ROLE)
VALUES (SEQ_UTILISATEUR.NEXTVAL, 9, 'FDC_FATMA', 'Fdc@2026#Ft', 'FEMME_DE_CHAMBRE');

INSERT INTO UTILISATEUR (IdUtilisateur, IdEmploye, Login, MOT_DE_PASSE, ROLE)
VALUES (SEQ_UTILISATEUR.NEXTVAL, 1, 'ADMIN_BACKUP', 'Adm@2026#Bk', 'ADMINISTRATEUR');

INSERT INTO UTILISATEUR (IdUtilisateur, IdEmploye, Login, MOT_DE_PASSE, ROLE)
VALUES (SEQ_UTILISATEUR.NEXTVAL, 2, 'CHEF_ADJOINT', 'Chf@2026#Aj', 'CHEF_PERSONNEL');

INSERT INTO UTILISATEUR (IdUtilisateur, IdEmploye, Login, MOT_DE_PASSE, ROLE)
VALUES (SEQ_UTILISATEUR.NEXTVAL, 3, 'RECEP_SOIR', 'Rec@2026#Sr', 'RECEPTIONNISTE');

INSERT INTO UTILISATEUR (IdUtilisateur, IdEmploye, Login, MOT_DE_PASSE, ROLE)
VALUES (SEQ_UTILISATEUR.NEXTVAL, 4, 'RECEP_WEEKEND', 'Rec@2026#Wk', 'RECEPTIONNISTE');

INSERT INTO UTILISATEUR (IdUtilisateur, IdEmploye, Login, MOT_DE_PASSE, ROLE)
VALUES (SEQ_UTILISATEUR.NEXTVAL, 5, 'FDC_ETAGE1', 'Fdc@2026#E1', 'FEMME_DE_CHAMBRE');

INSERT INTO UTILISATEUR (IdUtilisateur, IdEmploye, Login, MOT_DE_PASSE, ROLE)
VALUES (SEQ_UTILISATEUR.NEXTVAL, 6, 'FDC_ETAGE2', 'Fdc@2026#E2', 'FEMME_DE_CHAMBRE');

COMMIT;

SELECT COUNT(*) AS NB_UTILISATEURS FROM UTILISATEUR;





-- =====================================================================
-- COMPLEMENT EMPLOYE & UTILISATEUR (6 tuples pour atteindre 15 comptes)
-- =====================================================================
INSERT INTO EMPLOYE (IdEmploye, NomEmp, PrenomEmp, POSTE, TelEmp, EmailEmp, STATUT)
VALUES (SEQ_EMPLOYE.NEXTVAL, 'Masmoudi', 'Nizar', 'RECEPTIONNISTE', '+21621478596', 'nizar.masmoudi@hotel-azur.tn', 'ACTIF');

INSERT INTO EMPLOYE (IdEmploye, NomEmp, PrenomEmp, POSTE, TelEmp, EmailEmp, STATUT)
VALUES (SEQ_EMPLOYE.NEXTVAL, 'Gueddich', 'Rania', 'RECEPTIONNISTE', '+21697854123', 'rania.gueddich@hotel-azur.tn', 'ACTIF');

INSERT INTO EMPLOYE (IdEmploye, NomEmp, PrenomEmp, POSTE, TelEmp, EmailEmp, STATUT)
VALUES (SEQ_EMPLOYE.NEXTVAL, 'Sfar', 'Monia', 'FEMME_DE_CHAMBRE', '+21653698741', 'monia.sfar@hotel-azur.tn', 'ACTIF');

INSERT INTO EMPLOYE (IdEmploye, NomEmp, PrenomEmp, POSTE, TelEmp, EmailEmp, STATUT)
VALUES (SEQ_EMPLOYE.NEXTVAL, 'Baccouche', 'Olfa', 'FEMME_DE_CHAMBRE', '+21626987412', 'olfa.baccouche@hotel-azur.tn', 'ACTIF');

INSERT INTO EMPLOYE (IdEmploye, NomEmp, PrenomEmp, POSTE, TelEmp, EmailEmp, STATUT)
VALUES (SEQ_EMPLOYE.NEXTVAL, 'Abid', 'Samira', 'FEMME_DE_CHAMBRE', '+21693147852', 'samira.abid@hotel-azur.tn', 'ACTIF');

INSERT INTO EMPLOYE (IdEmploye, NomEmp, PrenomEmp, POSTE, TelEmp, EmailEmp, STATUT)
VALUES (SEQ_EMPLOYE.NEXTVAL, 'Rekik', 'Hajer', 'FEMME_DE_CHAMBRE', '+21650123987', 'hajer.rekik@hotel-azur.tn', 'ACTIF');

INSERT INTO UTILISATEUR (IdUtilisateur, IdEmploye, Login, MOT_DE_PASSE, ROLE)
VALUES (SEQ_UTILISATEUR.NEXTVAL, 10, 'RECEP_NIZAR', 'Rec@2026#Nz', 'RECEPTIONNISTE');

INSERT INTO UTILISATEUR (IdUtilisateur, IdEmploye, Login, MOT_DE_PASSE, ROLE)
VALUES (SEQ_UTILISATEUR.NEXTVAL, 11, 'RECEP_RANIA', 'Rec@2026#Rn', 'RECEPTIONNISTE');

INSERT INTO UTILISATEUR (IdUtilisateur, IdEmploye, Login, MOT_DE_PASSE, ROLE)
VALUES (SEQ_UTILISATEUR.NEXTVAL, 12, 'FDC_MONIA', 'Fdc@2026#Mn', 'FEMME_DE_CHAMBRE');

INSERT INTO UTILISATEUR (IdUtilisateur, IdEmploye, Login, MOT_DE_PASSE, ROLE)
VALUES (SEQ_UTILISATEUR.NEXTVAL, 13, 'FDC_OLFA', 'Fdc@2026#Ol', 'FEMME_DE_CHAMBRE');

INSERT INTO UTILISATEUR (IdUtilisateur, IdEmploye, Login, MOT_DE_PASSE, ROLE)
VALUES (SEQ_UTILISATEUR.NEXTVAL, 14, 'FDC_SAMIRA', 'Fdc@2026#Sm', 'FEMME_DE_CHAMBRE');

INSERT INTO UTILISATEUR (IdUtilisateur, IdEmploye, Login, MOT_DE_PASSE, ROLE)
VALUES (SEQ_UTILISATEUR.NEXTVAL, 15, 'FDC_HAJER', 'Fdc@2026#Hj', 'FEMME_DE_CHAMBRE');

COMMIT;

SELECT COUNT(*) AS NB_UTILISATEURS FROM UTILISATEUR;

DESC RESERVATION;




-- =====================================================================
-- TABLE RESERVATION (16 tuples : historique, en cours, a venir, annulees)
-- =====================================================================
-- 1 a 5 : Reservations passees TERMINEE (payees)
INSERT INTO RESERVATION (NumReserv, IdClt, NumChambre, NbrPersonne, DATE_ARRIVEE, DATE_DEPART, DATE_RESERVATION, DATE_PAIEMENT, STATUT, MONTANT_TOTAL, MONTANT_RESERV)
VALUES (SEQ_RESERVATION.NEXTVAL, 1, 'CH-101', 1, TRUNC(SYSDATE) - 30, TRUNC(SYSDATE) - 27, TRUNC(SYSDATE) - 40, TRUNC(SYSDATE) - 38, 'TERMINEE', 330.00, 330.00);

INSERT INTO RESERVATION (NumReserv, IdClt, NumChambre, NbrPersonne, DATE_ARRIVEE, DATE_DEPART, DATE_RESERVATION, DATE_PAIEMENT, STATUT, MONTANT_TOTAL, MONTANT_RESERV)
VALUES (SEQ_RESERVATION.NEXTVAL, 2, 'CH-104', 2, TRUNC(SYSDATE) - 25, TRUNC(SYSDATE) - 21, TRUNC(SYSDATE) - 35, TRUNC(SYSDATE) - 34, 'TERMINEE', 880.00, 880.00);

INSERT INTO RESERVATION (NumReserv, IdClt, NumChambre, NbrPersonne, DATE_ARRIVEE, DATE_DEPART, DATE_RESERVATION, DATE_PAIEMENT, STATUT, MONTANT_TOTAL, MONTANT_RESERV)
VALUES (SEQ_RESERVATION.NEXTVAL, 3, 'CH-203', 3, TRUNC(SYSDATE) - 20, TRUNC(SYSDATE) - 16, TRUNC(SYSDATE) - 28, TRUNC(SYSDATE) - 27, 'TERMINEE', 1240.00, 1240.00);

INSERT INTO RESERVATION (NumReserv, IdClt, NumChambre, NbrPersonne, DATE_ARRIVEE, DATE_DEPART, DATE_RESERVATION, DATE_PAIEMENT, STATUT, MONTANT_TOTAL, MONTANT_RESERV)
VALUES (SEQ_RESERVATION.NEXTVAL, 13, 'CH-302', 2, TRUNC(SYSDATE) - 15, TRUNC(SYSDATE) - 12, TRUNC(SYSDATE) - 25, TRUNC(SYSDATE) - 23, 'TERMINEE', 1440.00, 1440.00);

INSERT INTO RESERVATION (NumReserv, IdClt, NumChambre, NbrPersonne, DATE_ARRIVEE, DATE_DEPART, DATE_RESERVATION, DATE_PAIEMENT, STATUT, MONTANT_TOTAL, MONTANT_RESERV)
VALUES (SEQ_RESERVATION.NEXTVAL, 4, 'CH-401', 4, TRUNC(SYSDATE) - 10, TRUNC(SYSDATE) - 7, TRUNC(SYSDATE) - 18, TRUNC(SYSDATE) - 17, 'TERMINEE', 2250.00, 2250.00);

-- 6 a 8 : Reservations EN_COURS (client actuellement a l'hotel)
INSERT INTO RESERVATION (NumReserv, IdClt, NumChambre, NbrPersonne, DATE_ARRIVEE, DATE_DEPART, DATE_RESERVATION, DATE_PAIEMENT, STATUT, MONTANT_TOTAL, MONTANT_RESERV)
VALUES (SEQ_RESERVATION.NEXTVAL, 5, 'CH-201', 2, TRUNC(SYSDATE) - 2, TRUNC(SYSDATE) + 2, TRUNC(SYSDATE) - 10, TRUNC(SYSDATE) - 8, 'EN_COURS', 1040.00, 1040.00);

INSERT INTO RESERVATION (NumReserv, IdClt, NumChambre, NbrPersonne, DATE_ARRIVEE, DATE_DEPART, DATE_RESERVATION, DATE_PAIEMENT, STATUT, MONTANT_TOTAL, MONTANT_RESERV)
VALUES (SEQ_RESERVATION.NEXTVAL, 6, 'CH-301', 4, TRUNC(SYSDATE) - 1, TRUNC(SYSDATE) + 3, TRUNC(SYSDATE) - 12, TRUNC(SYSDATE) - 11, 'EN_COURS', 1640.00, 1640.00);

INSERT INTO RESERVATION (NumReserv, IdClt, NumChambre, NbrPersonne, DATE_ARRIVEE, DATE_DEPART, DATE_RESERVATION, DATE_PAIEMENT, STATUT, MONTANT_TOTAL, MONTANT_RESERV)
VALUES (SEQ_RESERVATION.NEXTVAL, 14, 'CH-303', 2, TRUNC(SYSDATE) - 1, TRUNC(SYSDATE) + 1, TRUNC(SYSDATE) - 7, TRUNC(SYSDATE) - 6, 'EN_COURS', 1080.00, 1080.00);

-- 9 a 11 : Reservations CONFIRMEE a venir (payees)
INSERT INTO RESERVATION (NumReserv, IdClt, NumChambre, NbrPersonne, DATE_ARRIVEE, DATE_DEPART, DATE_RESERVATION, DATE_PAIEMENT, STATUT, MONTANT_TOTAL, MONTANT_RESERV)
VALUES (SEQ_RESERVATION.NEXTVAL, 7, 'CH-102', 1, TRUNC(SYSDATE) + 5, TRUNC(SYSDATE) + 8, TRUNC(SYSDATE) - 3, TRUNC(SYSDATE) - 2, 'CONFIRMEE', 435.00, 435.00);

INSERT INTO RESERVATION (NumReserv, IdClt, NumChambre, NbrPersonne, DATE_ARRIVEE, DATE_DEPART, DATE_RESERVATION, DATE_PAIEMENT, STATUT, MONTANT_TOTAL, MONTANT_RESERV)
VALUES (SEQ_RESERVATION.NEXTVAL, 8, 'CH-204', 3, TRUNC(SYSDATE) + 7, TRUNC(SYSDATE) + 11, TRUNC(SYSDATE) - 4, TRUNC(SYSDATE) - 3, 'CONFIRMEE', 1400.00, 1400.00);

INSERT INTO RESERVATION (NumReserv, IdClt, NumChambre, NbrPersonne, DATE_ARRIVEE, DATE_DEPART, DATE_RESERVATION, DATE_PAIEMENT, STATUT, MONTANT_TOTAL, MONTANT_RESERV)
VALUES (SEQ_RESERVATION.NEXTVAL, 15, 'CH-402', 4, TRUNC(SYSDATE) + 10, TRUNC(SYSDATE) + 14, TRUNC(SYSDATE) - 5, TRUNC(SYSDATE) - 4, 'CONFIRMEE', 3920.00, 3920.00);

-- 12 a 14 : Reservations EN_ATTENTE (non encore payees : DATE_PAIEMENT = NULL)
INSERT INTO RESERVATION (NumReserv, IdClt, NumChambre, NbrPersonne, DATE_ARRIVEE, DATE_DEPART, DATE_RESERVATION, DATE_PAIEMENT, STATUT, MONTANT_TOTAL, MONTANT_RESERV)
VALUES (SEQ_RESERVATION.NEXTVAL, 9, 'CH-103', 2, TRUNC(SYSDATE) + 1, TRUNC(SYSDATE) + 4, TRUNC(SYSDATE) - 1, NULL, 'EN_ATTENTE', 540.00, 540.00);

INSERT INTO RESERVATION (NumReserv, IdClt, NumChambre, NbrPersonne, DATE_ARRIVEE, DATE_DEPART, DATE_RESERVATION, DATE_PAIEMENT, STATUT, MONTANT_TOTAL, MONTANT_RESERV)
VALUES (SEQ_RESERVATION.NEXTVAL, 10, 'CH-202', 3, TRUNC(SYSDATE) + 3, TRUNC(SYSDATE) + 6, TRUNC(SYSDATE) - 1, NULL, 'EN_ATTENTE', 750.00, 750.00);

INSERT INTO RESERVATION (NumReserv, IdClt, NumChambre, NbrPersonne, DATE_ARRIVEE, DATE_DEPART, DATE_RESERVATION, DATE_PAIEMENT, STATUT, MONTANT_TOTAL, MONTANT_RESERV)
VALUES (SEQ_RESERVATION.NEXTVAL, 11, 'CH-205', 4, TRUNC(SYSDATE) + 15, TRUNC(SYSDATE) + 18, TRUNC(SYSDATE), NULL, 'EN_ATTENTE', 1020.00, 1020.00);

-- 15 et 16 : Reservations ANNULEE
INSERT INTO RESERVATION (NumReserv, IdClt, NumChambre, NbrPersonne, DATE_ARRIVEE, DATE_DEPART, DATE_RESERVATION, DATE_PAIEMENT, STATUT, MONTANT_TOTAL, MONTANT_RESERV)
VALUES (SEQ_RESERVATION.NEXTVAL, 12, 'CH-101', 1, TRUNC(SYSDATE) + 6, TRUNC(SYSDATE) + 9, TRUNC(SYSDATE) - 6, NULL, 'ANNULEE', 330.00, 330.00);

INSERT INTO RESERVATION (NumReserv, IdClt, NumChambre, NbrPersonne, DATE_ARRIVEE, DATE_DEPART, DATE_RESERVATION, DATE_PAIEMENT, STATUT, MONTANT_TOTAL, MONTANT_RESERV)
VALUES (SEQ_RESERVATION.NEXTVAL, 1, 'CH-104', 2, TRUNC(SYSDATE) - 5, TRUNC(SYSDATE) - 2, TRUNC(SYSDATE) - 14, TRUNC(SYSDATE) - 13, 'ANNULEE', 660.00, 660.00);

COMMIT;

SELECT COUNT(*) AS NB_RESERVATIONS FROM RESERVATION;

DESC NETTOYAGE;


















-- =====================================================================
-- COMPLEMENT RESERVATION (3 tuples en statut CONFIRMEE -> total 16)
-- =====================================================================
INSERT INTO RESERVATION (NumReserv, IdClt, NumChambre, NbrPersonne, DATE_ARRIVEE, DATE_DEPART, DATE_RESERVATION, DATE_PAIEMENT, STATUT, MONTANT_TOTAL, MONTANT_RESERV)
VALUES (SEQ_RESERVATION.NEXTVAL, 5, 'CH-201', 2, TRUNC(SYSDATE) - 2, TRUNC(SYSDATE) + 2, TRUNC(SYSDATE) - 10, TRUNC(SYSDATE) - 8, 'CONFIRMEE', 1040.00, 1040.00);

INSERT INTO RESERVATION (NumReserv, IdClt, NumChambre, NbrPersonne, DATE_ARRIVEE, DATE_DEPART, DATE_RESERVATION, DATE_PAIEMENT, STATUT, MONTANT_TOTAL, MONTANT_RESERV)
VALUES (SEQ_RESERVATION.NEXTVAL, 6, 'CH-301', 4, TRUNC(SYSDATE) - 1, TRUNC(SYSDATE) + 3, TRUNC(SYSDATE) - 12, TRUNC(SYSDATE) - 11, 'CONFIRMEE', 1640.00, 1640.00);

INSERT INTO RESERVATION (NumReserv, IdClt, NumChambre, NbrPersonne, DATE_ARRIVEE, DATE_DEPART, DATE_RESERVATION, DATE_PAIEMENT, STATUT, MONTANT_TOTAL, MONTANT_RESERV)
VALUES (SEQ_RESERVATION.NEXTVAL, 14, 'CH-303', 2, TRUNC(SYSDATE) - 1, TRUNC(SYSDATE) + 1, TRUNC(SYSDATE) - 7, TRUNC(SYSDATE) - 6, 'CONFIRMEE', 1080.00, 1080.00);

COMMIT;

SELECT COUNT(*) AS NB_RESERVATIONS FROM RESERVATION;

-- =====================================================================
-- TABLE NETTOYAGE (16 tuples : TERMINER, ENCOURS, PROGRAMMER, ANNULE)
-- =====================================================================
-- 1 a 5 : Nettoyages passes TERMINER
INSERT INTO NETTOYAGE (NumChambre, DATE_NETTOYAGE, IdEmploye, DemiJournee, NOMBRE_NETTOYAGES, Observation, ETATNET)
VALUES ('CH-101', TRUNC(SYSDATE) - 27, 5, 'MATIN', 1, 'Nettoyage complet apres depart client', 'TERMINER');

INSERT INTO NETTOYAGE (NumChambre, DATE_NETTOYAGE, IdEmploye, DemiJournee, NOMBRE_NETTOYAGES, Observation, ETATNET)
VALUES ('CH-104', TRUNC(SYSDATE) - 21, 6, 'APRES_MIDI', 1, 'Changement literie et desinfection salle de bain', 'TERMINER');

INSERT INTO NETTOYAGE (NumChambre, DATE_NETTOYAGE, IdEmploye, DemiJournee, NOMBRE_NETTOYAGES, Observation, ETATNET)
VALUES ('CH-203', TRUNC(SYSDATE) - 16, 7, 'MATIN', 1, 'Remise en etat suite sejour familial', 'TERMINER');

INSERT INTO NETTOYAGE (NumChambre, DATE_NETTOYAGE, IdEmploye, DemiJournee, NOMBRE_NETTOYAGES, Observation, ETATNET)
VALUES ('CH-302', TRUNC(SYSDATE) - 12, 8, 'APRES_MIDI', 1, 'Nettoyage approfondi Suite Junior', 'TERMINER');

INSERT INTO NETTOYAGE (NumChambre, DATE_NETTOYAGE, IdEmploye, DemiJournee, NOMBRE_NETTOYAGES, Observation, ETATNET)
VALUES ('CH-401', TRUNC(SYSDATE) - 7, 12, 'MATIN', 1, 'Entretien complet Suite Ambassadeur', 'TERMINER');

-- 6 a 10 : 5 chambres affectees a l'employee 5 (Haddad Amina) aujourd'hui MATIN (teste le plafond max de 5)
INSERT INTO NETTOYAGE (NumChambre, DATE_NETTOYAGE, IdEmploye, DemiJournee, NOMBRE_NETTOYAGES, Observation, ETATNET)
VALUES ('CH-101', TRUNC(SYSDATE), 5, 'MATIN', 1, 'Controle poussiere et aeration', 'TERMINER');

INSERT INTO NETTOYAGE (NumChambre, DATE_NETTOYAGE, IdEmploye, DemiJournee, NOMBRE_NETTOYAGES, Observation, ETATNET)
VALUES ('CH-102', TRUNC(SYSDATE), 5, 'MATIN', 1, 'Preparation arrivee client', 'TERMINER');

INSERT INTO NETTOYAGE (NumChambre, DATE_NETTOYAGE, IdEmploye, DemiJournee, NOMBRE_NETTOYAGES, Observation, ETATNET)
VALUES ('CH-103', TRUNC(SYSDATE), 5, 'MATIN', 1, 'Nettoyage standard du matin', 'ENCOURS');

INSERT INTO NETTOYAGE (NumChambre, DATE_NETTOYAGE, IdEmploye, DemiJournee, NOMBRE_NETTOYAGES, Observation, ETATNET)
VALUES ('CH-104', TRUNC(SYSDATE), 5, 'MATIN', 1, 'Nettoyage quotidien', 'PROGRAMMER');

INSERT INTO NETTOYAGE (NumChambre, DATE_NETTOYAGE, IdEmploye, DemiJournee, NOMBRE_NETTOYAGES, Observation, ETATNET)
VALUES ('CH-201', TRUNC(SYSDATE), 5, 'MATIN', 1, 'Recouche chambre occupee', 'PROGRAMMER');

-- 11 a 16 : Autres nettoyages du jour, de demain et annule
INSERT INTO NETTOYAGE (NumChambre, DATE_NETTOYAGE, IdEmploye, DemiJournee, NOMBRE_NETTOYAGES, Observation, ETATNET)
VALUES ('CH-202', TRUNC(SYSDATE), 6, 'APRES_MIDI', 1, 'Preparation chambre Triple', 'PROGRAMMER');

INSERT INTO NETTOYAGE (NumChambre, DATE_NETTOYAGE, IdEmploye, DemiJournee, NOMBRE_NETTOYAGES, Observation, ETATNET)
VALUES ('CH-204', TRUNC(SYSDATE), 7, 'MATIN', 1, 'Nettoyage balcon face mer', 'ENCOURS');

INSERT INTO NETTOYAGE (NumChambre, DATE_NETTOYAGE, IdEmploye, DemiJournee, NOMBRE_NETTOYAGES, Observation, ETATNET)
VALUES ('CH-301', TRUNC(SYSDATE), 8, 'APRES_MIDI', 2, 'Double intervention suite depart prolonge', 'PROGRAMMER');

INSERT INTO NETTOYAGE (NumChambre, DATE_NETTOYAGE, IdEmploye, DemiJournee, NOMBRE_NETTOYAGES, Observation, ETATNET)
VALUES ('CH-303', TRUNC(SYSDATE) + 1, 13, 'MATIN', 1, 'Nettoyage depart prevu demain', 'PROGRAMMER');

INSERT INTO NETTOYAGE (NumChambre, DATE_NETTOYAGE, IdEmploye, DemiJournee, NOMBRE_NETTOYAGES, Observation, ETATNET)
VALUES ('CH-401', TRUNC(SYSDATE) + 1, 14, 'APRES_MIDI', 1, 'Entretien Suite Ambassadeur', 'PROGRAMMER');

INSERT INTO NETTOYAGE (NumChambre, DATE_NETTOYAGE, IdEmploye, DemiJournee, NOMBRE_NETTOYAGES, Observation, ETATNET)
VALUES ('CH-402', TRUNC(SYSDATE) + 2, 15, 'MATIN', 1, 'Annule suite prolongation sejour client', 'ANNULE');

COMMIT;

SELECT COUNT(*) AS NB_NETTOYAGES FROM NETTOYAGE;

DESC JOURNAL_ALERTES;
DESC MOUVEMENTS_RESERVATION;
DESC NOTIFICATION;




























































-- =====================================================================
-- TABLE MOUVEMENTS_RESERVATION (15 tuples : MODIF_DATES & ANNULATION)
-- =====================================================================
INSERT INTO MOUVEMENTS_RESERVATION (IdMouv, DATE_MOUV, NumReserv, IdClt, MONTANT_RESERV, DATE_DEB, DATE_FIN, TypeMouv)
VALUES (SEQ_MOUVEMENT.NEXTVAL, TRUNC(SYSDATE) - 39, 1, 1, 330.00, TRUNC(SYSDATE) - 30, TRUNC(SYSDATE) - 27, 'MODIF_DATES');

INSERT INTO MOUVEMENTS_RESERVATION (IdMouv, DATE_MOUV, NumReserv, IdClt, MONTANT_RESERV, DATE_DEB, DATE_FIN, TypeMouv)
VALUES (SEQ_MOUVEMENT.NEXTVAL, TRUNC(SYSDATE) - 33, 2, 2, 880.00, TRUNC(SYSDATE) - 25, TRUNC(SYSDATE) - 21, 'MODIF_DATES');

INSERT INTO MOUVEMENTS_RESERVATION (IdMouv, DATE_MOUV, NumReserv, IdClt, MONTANT_RESERV, DATE_DEB, DATE_FIN, TypeMouv)
VALUES (SEQ_MOUVEMENT.NEXTVAL, TRUNC(SYSDATE) - 26, 3, 3, 1240.00, TRUNC(SYSDATE) - 20, TRUNC(SYSDATE) - 16, 'MODIF_DATES');

INSERT INTO MOUVEMENTS_RESERVATION (IdMouv, DATE_MOUV, NumReserv, IdClt, MONTANT_RESERV, DATE_DEB, DATE_FIN, TypeMouv)
VALUES (SEQ_MOUVEMENT.NEXTVAL, TRUNC(SYSDATE) - 22, 4, 13, 1440.00, TRUNC(SYSDATE) - 15, TRUNC(SYSDATE) - 12, 'MODIF_DATES');

INSERT INTO MOUVEMENTS_RESERVATION (IdMouv, DATE_MOUV, NumReserv, IdClt, MONTANT_RESERV, DATE_DEB, DATE_FIN, TypeMouv)
VALUES (SEQ_MOUVEMENT.NEXTVAL, TRUNC(SYSDATE) - 16, 5, 4, 2250.00, TRUNC(SYSDATE) - 10, TRUNC(SYSDATE) - 7, 'MODIF_DATES');

INSERT INTO MOUVEMENTS_RESERVATION (IdMouv, DATE_MOUV, NumReserv, IdClt, MONTANT_RESERV, DATE_DEB, DATE_FIN, TypeMouv)
VALUES (SEQ_MOUVEMENT.NEXTVAL, TRUNC(SYSDATE) - 2, 9, 7, 435.00, TRUNC(SYSDATE) + 5, TRUNC(SYSDATE) + 8, 'MODIF_DATES');

INSERT INTO MOUVEMENTS_RESERVATION (IdMouv, DATE_MOUV, NumReserv, IdClt, MONTANT_RESERV, DATE_DEB, DATE_FIN, TypeMouv)
VALUES (SEQ_MOUVEMENT.NEXTVAL, TRUNC(SYSDATE) - 3, 10, 8, 1400.00, TRUNC(SYSDATE) + 7, TRUNC(SYSDATE) + 11, 'MODIF_DATES');

INSERT INTO MOUVEMENTS_RESERVATION (IdMouv, DATE_MOUV, NumReserv, IdClt, MONTANT_RESERV, DATE_DEB, DATE_FIN, TypeMouv)
VALUES (SEQ_MOUVEMENT.NEXTVAL, TRUNC(SYSDATE) - 4, 11, 15, 3920.00, TRUNC(SYSDATE) + 10, TRUNC(SYSDATE) + 14, 'MODIF_DATES');

INSERT INTO MOUVEMENTS_RESERVATION (IdMouv, DATE_MOUV, NumReserv, IdClt, MONTANT_RESERV, DATE_DEB, DATE_FIN, TypeMouv)
VALUES (SEQ_MOUVEMENT.NEXTVAL, TRUNC(SYSDATE) - 1, 12, 9, 540.00, TRUNC(SYSDATE) + 1, TRUNC(SYSDATE) + 4, 'MODIF_DATES');

INSERT INTO MOUVEMENTS_RESERVATION (IdMouv, DATE_MOUV, NumReserv, IdClt, MONTANT_RESERV, DATE_DEB, DATE_FIN, TypeMouv)
VALUES (SEQ_MOUVEMENT.NEXTVAL, TRUNC(SYSDATE) - 1, 13, 10, 750.00, TRUNC(SYSDATE) + 3, TRUNC(SYSDATE) + 6, 'MODIF_DATES');

INSERT INTO MOUVEMENTS_RESERVATION (IdMouv, DATE_MOUV, NumReserv, IdClt, MONTANT_RESERV, DATE_DEB, DATE_FIN, TypeMouv)
VALUES (SEQ_MOUVEMENT.NEXTVAL, TRUNC(SYSDATE) - 5, 15, 12, 330.00, TRUNC(SYSDATE) + 6, TRUNC(SYSDATE) + 9, 'ANNULATION');

INSERT INTO MOUVEMENTS_RESERVATION (IdMouv, DATE_MOUV, NumReserv, IdClt, MONTANT_RESERV, DATE_DEB, DATE_FIN, TypeMouv)
VALUES (SEQ_MOUVEMENT.NEXTVAL, TRUNC(SYSDATE) - 12, 16, 1, 660.00, TRUNC(SYSDATE) - 5, TRUNC(SYSDATE) - 2, 'ANNULATION');

INSERT INTO MOUVEMENTS_RESERVATION (IdMouv, DATE_MOUV, NumReserv, IdClt, MONTANT_RESERV, DATE_DEB, DATE_FIN, TypeMouv)
VALUES (SEQ_MOUVEMENT.NEXTVAL, TRUNC(SYSDATE) - 9, 17, 5, 1040.00, TRUNC(SYSDATE) - 2, TRUNC(SYSDATE) + 2, 'MODIF_DATES');

INSERT INTO MOUVEMENTS_RESERVATION (IdMouv, DATE_MOUV, NumReserv, IdClt, MONTANT_RESERV, DATE_DEB, DATE_FIN, TypeMouv)
VALUES (SEQ_MOUVEMENT.NEXTVAL, TRUNC(SYSDATE) - 11, 18, 6, 1640.00, TRUNC(SYSDATE) - 1, TRUNC(SYSDATE) + 3, 'MODIF_DATES');

INSERT INTO MOUVEMENTS_RESERVATION (IdMouv, DATE_MOUV, NumReserv, IdClt, MONTANT_RESERV, DATE_DEB, DATE_FIN, TypeMouv)
VALUES (SEQ_MOUVEMENT.NEXTVAL, TRUNC(SYSDATE) - 6, 19, 14, 1080.00, TRUNC(SYSDATE) - 1, TRUNC(SYSDATE) + 1, 'MODIF_DATES');

-- =====================================================================
-- TABLE NOTIFICATION (15 tuples : CONFIRMATION, RAPPEL, ANNULATION)
-- =====================================================================
INSERT INTO NOTIFICATION (IdNotif, NumReserv, IdClt, TypeNotif, Message, DateEnvoi)
VALUES (SEQ_NOTIFICATION.NEXTVAL, 1, 1, 'CONFIRMATION', 'Votre reservation #1 pour la chambre CH-101 est confirmee.', TRUNC(SYSDATE) - 38);

INSERT INTO NOTIFICATION (IdNotif, NumReserv, IdClt, TypeNotif, Message, DateEnvoi)
VALUES (SEQ_NOTIFICATION.NEXTVAL, 2, 2, 'CONFIRMATION', 'Votre reservation #2 pour la chambre CH-104 est confirmee.', TRUNC(SYSDATE) - 34);

INSERT INTO NOTIFICATION (IdNotif, NumReserv, IdClt, TypeNotif, Message, DateEnvoi)
VALUES (SEQ_NOTIFICATION.NEXTVAL, 3, 3, 'CONFIRMATION', 'Votre reservation #3 pour la chambre CH-203 est confirmee.', TRUNC(SYSDATE) - 27);

INSERT INTO NOTIFICATION (IdNotif, NumReserv, IdClt, TypeNotif, Message, DateEnvoi)
VALUES (SEQ_NOTIFICATION.NEXTVAL, 4, 13, 'CONFIRMATION', 'Votre reservation #4 pour la Suite Junior CH-302 est confirmee.', TRUNC(SYSDATE) - 23);

INSERT INTO NOTIFICATION (IdNotif, NumReserv, IdClt, TypeNotif, Message, DateEnvoi)
VALUES (SEQ_NOTIFICATION.NEXTVAL, 5, 4, 'CONFIRMATION', 'Votre reservation #5 pour la Suite Ambassadeur CH-401 est confirmee.', TRUNC(SYSDATE) - 17);

INSERT INTO NOTIFICATION (IdNotif, NumReserv, IdClt, TypeNotif, Message, DateEnvoi)
VALUES (SEQ_NOTIFICATION.NEXTVAL, 9, 7, 'CONFIRMATION', 'Votre reservation #9 pour la chambre CH-102 est confirmee.', TRUNC(SYSDATE) - 2);

INSERT INTO NOTIFICATION (IdNotif, NumReserv, IdClt, TypeNotif, Message, DateEnvoi)
VALUES (SEQ_NOTIFICATION.NEXTVAL, 10, 8, 'CONFIRMATION', 'Votre reservation #10 pour la chambre CH-204 est confirmee.', TRUNC(SYSDATE) - 3);

INSERT INTO NOTIFICATION (IdNotif, NumReserv, IdClt, TypeNotif, Message, DateEnvoi)
VALUES (SEQ_NOTIFICATION.NEXTVAL, 11, 15, 'CONFIRMATION', 'Votre reservation #11 pour la Suite Presidentielle CH-402 est confirmee.', TRUNC(SYSDATE) - 4);

INSERT INTO NOTIFICATION (IdNotif, NumReserv, IdClt, TypeNotif, Message, DateEnvoi)
VALUES (SEQ_NOTIFICATION.NEXTVAL, 12, 9, 'RAPPEL', 'Rappel : votre reservation #12 (CH-103) est en attente de reglement.', TRUNC(SYSDATE));

INSERT INTO NOTIFICATION (IdNotif, NumReserv, IdClt, TypeNotif, Message, DateEnvoi)
VALUES (SEQ_NOTIFICATION.NEXTVAL, 13, 10, 'RAPPEL', 'Rappel : merci de finaliser le paiement de la reservation #13 (CH-202).', TRUNC(SYSDATE));

INSERT INTO NOTIFICATION (IdNotif, NumReserv, IdClt, TypeNotif, Message, DateEnvoi)
VALUES (SEQ_NOTIFICATION.NEXTVAL, 14, 11, 'RAPPEL', 'Rappel : reservation #14 (CH-205) en attente de confirmation.', TRUNC(SYSDATE));

INSERT INTO NOTIFICATION (IdNotif, NumReserv, IdClt, TypeNotif, Message, DateEnvoi)
VALUES (SEQ_NOTIFICATION.NEXTVAL, 15, 12, 'ANNULATION', 'Votre reservation #15 pour la chambre CH-101 a bien ete annulee.', TRUNC(SYSDATE) - 5);

INSERT INTO NOTIFICATION (IdNotif, NumReserv, IdClt, TypeNotif, Message, DateEnvoi)
VALUES (SEQ_NOTIFICATION.NEXTVAL, 16, 1, 'ANNULATION', 'Votre reservation #16 pour la chambre CH-104 a ete annulee.', TRUNC(SYSDATE) - 12);

INSERT INTO NOTIFICATION (IdNotif, NumReserv, IdClt, TypeNotif, Message, DateEnvoi)
VALUES (SEQ_NOTIFICATION.NEXTVAL, 17, 5, 'CONFIRMATION', 'Bienvenue ! Votre sejour #17 en chambre CH-201 est confirme.', TRUNC(SYSDATE) - 8);

INSERT INTO NOTIFICATION (IdNotif, NumReserv, IdClt, TypeNotif, Message, DateEnvoi)
VALUES (SEQ_NOTIFICATION.NEXTVAL, 18, 6, 'CONFIRMATION', 'Bienvenue ! Votre sejour #18 en Suite Familiale CH-301 est confirme.', TRUNC(SYSDATE) - 11);

-- =====================================================================
-- TABLE JOURNAL_ALERTES (15 tuples : audit DDL / DML / LOGON)
-- =====================================================================
INSERT INTO JOURNAL_ALERTES (IdAlerte, DATE_ALERTE, UTILISATEUR, TypeEvenement, Objet, Detail)
VALUES (SEQ_JOURNAL.NEXTVAL, SYSDATE - 10, 'ADMIN_TAREK', 'CREATE', 'SCHEMA HOTEL', 'Creation initiale des tables, index et sequences du systeme');

INSERT INTO JOURNAL_ALERTES (IdAlerte, DATE_ALERTE, UTILISATEUR, TypeEvenement, Objet, Detail)
VALUES (SEQ_JOURNAL.NEXTVAL, SYSDATE - 9, 'ADMIN_TAREK', 'LOGON', 'SESSION ORACLE', 'Connexion administrateur depuis poste direction');

INSERT INTO JOURNAL_ALERTES (IdAlerte, DATE_ALERTE, UTILISATEUR, TypeEvenement, Objet, Detail)
VALUES (SEQ_JOURNAL.NEXTVAL, SYSDATE - 8, 'RECEP_SAMI', 'INSERT', 'RESERVATION', 'Creation reservation #17 chambre CH-201');

INSERT INTO JOURNAL_ALERTES (IdAlerte, DATE_ALERTE, UTILISATEUR, TypeEvenement, Objet, Detail)
VALUES (SEQ_JOURNAL.NEXTVAL, SYSDATE - 7, 'RECEP_LEILA', 'UPDATE', 'RESERVATION', 'Validation paiement reservation #18 Suite CH-301');

INSERT INTO JOURNAL_ALERTES (IdAlerte, DATE_ALERTE, UTILISATEUR, TypeEvenement, Objet, Detail)
VALUES (SEQ_JOURNAL.NEXTVAL, SYSDATE - 6, 'CHEF_HENDA', 'INSERT', 'NETTOYAGE', 'Planification equipe etage matin');

INSERT INTO JOURNAL_ALERTES (IdAlerte, DATE_ALERTE, UTILISATEUR, TypeEvenement, Objet, Detail)
VALUES (SEQ_JOURNAL.NEXTVAL, SYSDATE - 5, 'RECEP_SAMI', 'DELETE', 'RESERVATION', 'Annulation reservation #15 suite demande client');

INSERT INTO JOURNAL_ALERTES (IdAlerte, DATE_ALERTE, UTILISATEUR, TypeEvenement, Objet, Detail)
VALUES (SEQ_JOURNAL.NEXTVAL, SYSDATE - 4, 'ADMIN_TAREK', 'ALTER', 'CHAMBRE', 'Mise en maintenance preventive chambre CH-105');

INSERT INTO JOURNAL_ALERTES (IdAlerte, DATE_ALERTE, UTILISATEUR, TypeEvenement, Objet, Detail)
VALUES (SEQ_JOURNAL.NEXTVAL, SYSDATE - 3, 'FDC_AMINA', 'UPDATE', 'NETTOYAGE', 'Cloture nettoyage chambre CH-101');

INSERT INTO JOURNAL_ALERTES (IdAlerte, DATE_ALERTE, UTILISATEUR, TypeEvenement, Objet, Detail)
VALUES (SEQ_JOURNAL.NEXTVAL, SYSDATE - 2, 'RECEP_NIZAR', 'INSERT', 'CLIENT', 'Enregistrement nouveau client VIP');

INSERT INTO JOURNAL_ALERTES (IdAlerte, DATE_ALERTE, UTILISATEUR, TypeEvenement, Objet, Detail)
VALUES (SEQ_JOURNAL.NEXTVAL, SYSDATE - 2, 'RECEP_RANIA', 'UPDATE', 'RESERVATION', 'Modification dates reservation #9');

INSERT INTO JOURNAL_ALERTES (IdAlerte, DATE_ALERTE, UTILISATEUR, TypeEvenement, Objet, Detail)
VALUES (SEQ_JOURNAL.NEXTVAL, SYSDATE - 1, 'CHEF_HENDA', 'UPDATE', 'EMPLOYE', 'Mise a jour statut employe #9 en INACTIF');

INSERT INTO JOURNAL_ALERTES (IdAlerte, DATE_ALERTE, UTILISATEUR, TypeEvenement, Objet, Detail)
VALUES (SEQ_JOURNAL.NEXTVAL, SYSDATE - 1, 'ADMIN_TAREK', 'LOGON', 'SESSION ORACLE', 'Audit hebdomadaire des journaux de securite');

INSERT INTO JOURNAL_ALERTES (IdAlerte, DATE_ALERTE, UTILISATEUR, TypeEvenement, Objet, Detail)
VALUES (SEQ_JOURNAL.NEXTVAL, SYSDATE, 'RECEP_SAMI', 'LOGON', 'APPLICATION JAVAFX', 'Ouverture poste accueil matin');

INSERT INTO JOURNAL_ALERTES (IdAlerte, DATE_ALERTE, UTILISATEUR, TypeEvenement, Objet, Detail)
VALUES (SEQ_JOURNAL.NEXTVAL, SYSDATE, 'FDC_SONIA', 'UPDATE', 'NETTOYAGE', 'Prise en charge nettoyage chambre CH-202');

INSERT INTO JOURNAL_ALERTES (IdAlerte, DATE_ALERTE, UTILISATEUR, TypeEvenement, Objet, Detail)
VALUES (SEQ_JOURNAL.NEXTVAL, SYSDATE, 'ADMIN_TAREK', 'UPDATE', 'EQUIPEMENT', 'Controle inventaire equipements suites');

COMMIT;

-- =====================================================================
-- CONTROLE GLOBAL DES 11 TABLES (VOLUMETRIE COMPLETE)
-- =====================================================================
SELECT 'CLIENT' AS TABLE_NAME, COUNT(*) AS NB_LIGNES FROM CLIENT
UNION ALL SELECT 'EQUIPEMENT', COUNT(*) FROM EQUIPEMENT
UNION ALL SELECT 'CHAMBRE', COUNT(*) FROM CHAMBRE
UNION ALL SELECT 'CHAMBRE_EQUIPEMENT', COUNT(*) FROM CHAMBRE_EQUIPEMENT
UNION ALL SELECT 'EMPLOYE', COUNT(*) FROM EMPLOYE
UNION ALL SELECT 'UTILISATEUR', COUNT(*) FROM UTILISATEUR
UNION ALL SELECT 'RESERVATION', COUNT(*) FROM RESERVATION
UNION ALL SELECT 'NETTOYAGE', COUNT(*) FROM NETTOYAGE
UNION ALL SELECT 'MOUVEMENTS_RESERVATION', COUNT(*) FROM MOUVEMENTS_RESERVATION
UNION ALL SELECT 'NOTIFICATION', COUNT(*) FROM NOTIFICATION
UNION ALL SELECT 'JOURNAL_ALERTES', COUNT(*) FROM JOURNAL_ALERTES;












SELECT table_name, constraint_name, search_condition
FROM user_constraints
WHERE constraint_type = 'C'
  AND table_name IN ('JOURNAL_ALERTES', 'MOUVEMENTS_RESERVATION', 'NOTIFICATION')
ORDER BY table_name, constraint_name;

SELECT sequence_name FROM user_sequences ORDER BY sequence_name;

SELECT NumReserv, IdClt, DATE_ARRIVEE, DATE_DEPART, STATUT, MONTANT_RESERV
FROM RESERVATION
ORDER BY NumReserv;









SELECT object_name, object_type, status
FROM user_objects
WHERE object_type IN ('TRIGGER', 'PROCEDURE', 'FUNCTION', 'PACKAGE', 'JOB')
ORDER BY object_type, object_name;

DESC CHAMBRE;
DESC CLIENT;
DESC EMPLOYE;



SELECT constraint_name, search_condition
FROM user_constraints
WHERE constraint_type = 'C'
  AND table_name = 'CHAMBRE';

SELECT job_name, state FROM user_scheduler_jobs;



SELECT object_name, object_type, status
FROM user_objects
WHERE object_type IN ('VIEW', 'PACKAGE', 'PACKAGE BODY', 'TRIGGER', 'PROCEDURE', 'FUNCTION')
ORDER BY object_type, object_name;