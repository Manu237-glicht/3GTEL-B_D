USE dum;
INSERT INTO TAUX_TVA VALUES ('TVA_STD','TVA normale 19,25 %',19.25,'2026-01-01');
INSERT INTO UTILISATEUR (login,nom_utilisateur,hash_mot_de_passe,role,actif) VALUES
 ('admin','Admin DUM','x','ADMIN',TRUE),('jcompta','Comptable DUM','x','COMPTABLE',TRUE),('kcom','Commercial DUM','x','COMMERCIAL',TRUE);
INSERT INTO CLIENT (type_client,nom_client,niu_client,telephone,email,archive) VALUES
 ('ENTREPRISE','Kamer BTP SARL','M012345678901A','699000001','contact@kamerbtp.cm',FALSE),
 ('PARTICULIER','Mbarga Paul',NULL,'677000002','pmbarga@mail.cm',FALSE),
 ('ADMINISTRATION','Commune fictive de Nkolfam','M098765432109B','222000003','commune@nkolfam.cm',FALSE),
 ('ENTREPRISE','Nyanga Tech SA','M055555555555C','655000004',NULL,FALSE);
INSERT INTO ADRESSE (nature_adresse,rue,quartier,ville,boite_postale,Code_client) VALUES
 ('FACTURATION','Rue 1.234','Akwa','Douala','BP 100',1),('EXECUTION',NULL,'Bonabéri','Douala',NULL,1),
 ('FACTURATION',NULL,'Bastos','Yaoundé',NULL,2),
 ('FACTURATION','Av. Kennedy','Odza','Yaoundé','BP 4',3),
 ('FACTURATION',NULL,'Odza','Yaoundé',NULL,4);
INSERT INTO UNITE VALUES ('U','u'),('H','h'),('J','j');
INSERT INTO FAMILLE VALUES ('MAT','Matériel informatique'),('SRV','Prestations de service'),('FOR','Formation');
INSERT INTO ARTICLE VALUES
 ('ART-001','Ordinateur portable HP','BIEN',350000,'U','MAT'),
 ('ART-002','Routeur Wi-Fi','BIEN',45000,'U','MAT'),
 ('ART-003','Installation réseau','SERVICE',25000,'H','SRV'),
 ('ART-004','Formation bureautique','SERVICE',15000,'J','FOR');
-- Documents : 1-4 devis, 5-9 factures, 10 avoir
INSERT INTO DOCUMENT (numero,type_document,date_creation,date_emission,statut,taux_remise,montant_remise,exonere,motif_exoneration,code_taux,Id_adresse,Id_adresse_1,Code_client,Id_utilisateur) VALUES
 ('DEV-2026-0001','DEVIS','2026-09-01','2026-09-02','ACCEPTE',NULL,NULL,FALSE,NULL,'TVA_STD',2,1,1,3),
 ('DEV-2026-0002','DEVIS','2026-09-10','2026-09-10','ENVOYE',5.00,NULL,FALSE,NULL,'TVA_STD',NULL,3,2,3),
 ('DEV-2026-0003','DEVIS','2026-10-01','2026-10-01','REFUSE',NULL,NULL,FALSE,NULL,'TVA_STD',NULL,1,1,3),
 ('DEV-2026-0004','DEVIS','2026-10-15','2026-10-15','ACCEPTE',NULL,NULL,TRUE,'Marché public exonéré','TVA_STD',NULL,4,3,3),
 ('FAC-2026-0001','FACTURE','2026-09-05','2026-09-05','PAYEE',NULL,NULL,FALSE,NULL,'TVA_STD',2,1,1,2),
 ('FAC-2026-0002','FACTURE','2026-10-20','2026-10-20','PARTIELLEMENT PAYEE',NULL,NULL,TRUE,'Marché public exonéré','TVA_STD',NULL,4,3,2),
 ('FAC-2026-0003','FACTURE','2026-11-03','2026-11-03','EMISE',NULL,20000,FALSE,NULL,'TVA_STD',NULL,5,4,2),
 ('FAC-2026-0004','FACTURE','2026-11-20','2026-11-20','EMISE',NULL,NULL,FALSE,NULL,'TVA_STD',NULL,1,1,2),
 ('BROUILLON-01','FACTURE','2026-12-01',NULL,'BROUILLON',NULL,NULL,FALSE,NULL,'TVA_STD',NULL,3,2,2),
 ('AVO-2026-0001','AVOIR','2026-11-25','2026-11-25','EMISE',NULL,NULL,FALSE,NULL,'TVA_STD',NULL,1,1,2);
INSERT INTO DEVIS VALUES (1,30),(2,30),(3,15),(4,45);
INSERT INTO FACTURE VALUES (5,'2026-10-05',1),(6,'2026-11-19',4),(7,'2026-12-03',NULL),(8,'2026-12-20',NULL),(9,'2026-12-31',NULL);
INSERT INTO AVOIR VALUES (10,'Retour d''un routeur défectueux',8);
INSERT INTO SECTION VALUES
 (1,1,'Matériel'),(1,2,'Installation'),(2,1,'Matériel'),(3,1,'Formation'),(4,1,'Formation agents'),
 (5,1,'Matériel'),(5,2,'Installation'),(6,1,'Formation agents'),(7,1,'Matériel'),(8,1,'Réseau'),(9,1,'Matériel'),(10,1,'Avoir');
INSERT INTO LIGNE (Id_document,num_section,num_ligne,libelle_ligne,quantite,nb_jours,nb_personnes,pu_applique_ht,ref_article) VALUES
 (1,1,1,'Ordinateur portable HP',2,NULL,NULL,350000,'ART-001'),
 (1,2,1,'Installation réseau',8,NULL,NULL,25000,'ART-003'),
 (2,1,1,'Ordinateur portable HP',1,NULL,NULL,350000,'ART-001'),
 (3,1,1,'Formation bureautique',NULL,3,10,15000,'ART-004'),
 (4,1,1,'Formation bureautique',NULL,5,12,14000,'ART-004'),
 (5,1,1,'Ordinateur portable HP',2,NULL,NULL,350000,'ART-001'),
 (5,2,1,'Installation réseau',8,NULL,NULL,25000,'ART-003'),
 (6,1,1,'Formation bureautique',NULL,5,12,14000,'ART-004'),
 (7,1,1,'Ordinateur portable HP',3,NULL,NULL,340000,'ART-001'),
 (8,1,1,'Routeur Wi-Fi',4,NULL,NULL,45000,'ART-002'),
 (8,1,2,'Installation réseau',4,NULL,NULL,25000,'ART-003'),
 (9,1,1,'Routeur Wi-Fi',1,NULL,NULL,45000,'ART-002'),
 (10,1,1,'Routeur Wi-Fi (retour)',1,NULL,NULL,45000,'ART-002');
INSERT INTO REGLEMENT VALUES
 ('REG-0001',500000,'virement_bancaire','VIR-778',5),
 ('REG-0002',573250,'mobile_money','OM-55621',5),
 ('REG-0003',400000,'cash',NULL,6),
 ('REG-0004',300000,'mobile_money','MOMO-9081',7);
