-- =====================================================================
--  Projet BDD - DIGITAL UNIVERSAL MARKET (DUM) - Groupe 07, 3GTEL
--  Fichier : 05_requetes_metier.sql        Tâche : EBD-13
--  Auteur  : BELINGA AKONO Fred M.
--  Objet   : requêtes répondant aux besoins réels de DUM
--            (devis d'un client, factures impayées, total par document,
--             chiffre d'affaires par période, règlements reçus).
--  Pré-requis : tables d'Ulrich + vue v_totaux_document
--  Colonnes de la vue utilisées : id_document, numero, type_document,
--  statut, code_client, date_emission, total_ht_brut, montant_remise,
--  total_ht, total_tva, total_ttc.
--  Les paramètres se règlent avec les variables SET @... ci-dessous.
-- =====================================================================

SET @code_client = 1;              -- client étudié (requêtes 1 et 8)
SET @date_debut  = '2026-09-01';   -- début de période (requêtes 4, 5, 6)
SET @date_fin    = '2026-12-31';   -- fin de période
SET @date_ref    = '2026-12-04';   -- date du jour pour les retards (ou CURDATE())


-- ---------------------------------------------------------------------
-- R1. Besoin : consulter tous les devis d'un client avec leur montant,
--     leur statut et leur date de fin de validité.
--     (jointures DOCUMENT - DEVIS - CLIENT + vue des totaux)
-- ---------------------------------------------------------------------
SELECT  c.nom_client,
        d.numero,
        DATE(d.date_emission)                                   AS date_emission,
        dv.duree_validite_jours,
        DATE_ADD(DATE(d.date_emission),
                 INTERVAL dv.duree_validite_jours DAY)          AS valable_jusquau,
        d.statut,
        v.total_ht,
        v.total_ttc
FROM    DOCUMENT d
JOIN    DEVIS  dv ON dv.Id_document = d.Id_document
JOIN    CLIENT c  ON c.Code_client  = d.Code_client
JOIN    v_totaux_document v ON v.id_document = d.Id_document
WHERE   d.Code_client = @code_client
ORDER BY d.date_emission DESC;


-- ---------------------------------------------------------------------
-- R2. Besoin : lister les factures impayées (totalement ou en partie),
--     avec le reste à payer et le nombre de jours de retard.
--     Reste à payer = TTC - somme des règlements reçus (RG-18).
--     Les brouillons et les factures annulées par avoir sont exclus.
-- ---------------------------------------------------------------------
SELECT  d.numero,
        c.nom_client,
        DATE(d.date_emission)                       AS date_emission,
        f.date_echeance,
        v.total_ttc,
        COALESCE(SUM(r.montant), 0)                 AS deja_regle,
        v.total_ttc - COALESCE(SUM(r.montant), 0)   AS reste_a_payer,
        GREATEST(DATEDIFF(@date_ref, f.date_echeance), 0) AS jours_de_retard
FROM    FACTURE f
JOIN    DOCUMENT d ON d.Id_document = f.Id_document_1
JOIN    CLIENT   c ON c.Code_client = d.Code_client
JOIN    v_totaux_document v ON v.id_document = d.Id_document
LEFT JOIN REGLEMENT r ON r.Id_document = f.Id_document_1
WHERE   d.statut IN ('EMISE', 'PARTIELLEMENT PAYEE')
GROUP BY d.Id_document, d.numero, c.nom_client, d.date_emission,
         f.date_echeance, v.total_ttc
HAVING  reste_a_payer > 0
ORDER BY jours_de_retard DESC, reste_a_payer DESC;


-- ---------------------------------------------------------------------
-- R3. Besoin : afficher le détail des totaux de chaque document
--     (HT brut, remise, HT net, TVA, TTC) et son nombre de lignes.
-- ---------------------------------------------------------------------
SELECT  v.numero,
        v.type_document,
        v.statut,
        COUNT(l.num_ligne)   AS nb_lignes,
        v.total_ht_brut,
        v.montant_remise,
        v.total_ht,
        v.total_tva,
        v.total_ttc
FROM    v_totaux_document v
LEFT JOIN LIGNE l ON l.Id_document = v.id_document
GROUP BY v.id_document, v.numero, v.type_document, v.statut,
         v.total_ht_brut, v.montant_remise, v.total_ht, v.total_tva, v.total_ttc
ORDER BY v.type_document, v.numero;


-- ---------------------------------------------------------------------
-- R4. Besoin : chiffre d'affaires par mois sur une période.
--     CA = factures émises - avoirs émis (un avoir diminue le CA).
--     Les brouillons ne comptent pas (pas encore émis).
-- ---------------------------------------------------------------------
SELECT  DATE_FORMAT(v.date_emission, '%Y-%m')                         AS mois,
        SUM(CASE WHEN v.type_document = 'FACTURE' THEN v.total_ht ELSE 0 END) AS facture_ht,
        SUM(CASE WHEN v.type_document = 'AVOIR'   THEN v.total_ht ELSE 0 END) AS avoirs_ht,
        SUM(CASE WHEN v.type_document = 'FACTURE' THEN v.total_ht
                 ELSE -v.total_ht END)                                 AS ca_net_ht,
        SUM(CASE WHEN v.type_document = 'FACTURE' THEN v.total_ttc
                 ELSE -v.total_ttc END)                                AS ca_net_ttc
FROM    v_totaux_document v
WHERE   v.type_document IN ('FACTURE', 'AVOIR')
  AND   v.statut <> 'BROUILLON'
  AND   v.date_emission >= @date_debut
  AND   v.date_emission <  DATE_ADD(@date_fin, INTERVAL 1 DAY)
GROUP BY DATE_FORMAT(v.date_emission, '%Y-%m')
ORDER BY mois;


-- ---------------------------------------------------------------------
-- R5. Besoin : chiffre d'affaires total de la période par client
--     (classement des meilleurs clients).
-- ---------------------------------------------------------------------
SELECT  c.nom_client,
        c.type_client,
        COUNT(CASE WHEN v.type_document = 'FACTURE' THEN 1 END) AS nb_factures,
        SUM(CASE WHEN v.type_document = 'FACTURE' THEN v.total_ht
                 ELSE -v.total_ht END)                         AS ca_net_ht
FROM    v_totaux_document v
JOIN    CLIENT c ON c.Code_client = v.code_client
WHERE   v.type_document IN ('FACTURE', 'AVOIR')
  AND   v.statut <> 'BROUILLON'
  AND   v.date_emission >= @date_debut
  AND   v.date_emission <  DATE_ADD(@date_fin, INTERVAL 1 DAY)
GROUP BY c.Code_client, c.nom_client, c.type_client
ORDER BY ca_net_ht DESC;


-- ---------------------------------------------------------------------
-- R6. Besoin : chiffre d'affaires HT par famille d'articles
--     (ce qui se vend le mieux). Calcul sur les lignes, avant remise
--     globale du document.
-- ---------------------------------------------------------------------
SELECT  fa.libelle_famille,
        SUM(CASE WHEN d.type_document = 'FACTURE' THEN 1 ELSE -1 END
            * COALESCE(l.quantite, l.nb_jours * l.nb_personnes)
            * l.pu_applique_ht)                                AS ca_lignes_ht
FROM    LIGNE l
JOIN    DOCUMENT d  ON d.Id_document   = l.Id_document
JOIN    ARTICLE  a  ON a.ref_article   = l.ref_article
JOIN    FAMILLE  fa ON fa.code_famille = a.code_famille
WHERE   d.type_document IN ('FACTURE', 'AVOIR')
  AND   d.statut <> 'BROUILLON'
  AND   d.date_emission >= @date_debut
  AND   d.date_emission <  DATE_ADD(@date_fin, INTERVAL 1 DAY)
GROUP BY fa.code_famille, fa.libelle_famille
ORDER BY ca_lignes_ht DESC;


-- ---------------------------------------------------------------------
-- R7. Besoin : règlements reçus, par mode de paiement
--     (cash, mobile money, virement bancaire).
--     NB : la table REGLEMENT n'a pas encore de date_reglement
--     (prévue au MLD de référence) ; voir R7 bis.
-- ---------------------------------------------------------------------
SELECT  r.mode_paiement,
        COUNT(*)        AS nb_reglements,
        SUM(r.montant)  AS total_encaisse
FROM    REGLEMENT r
GROUP BY r.mode_paiement
ORDER BY total_encaisse DESC;

-- R7 bis. Détail des règlements reçus, avec la facture et le client.
SELECT  r.num_reglement,
        d.numero        AS facture,
        c.nom_client,
        r.mode_paiement,
        r.reference_paiement,
        r.montant
FROM    REGLEMENT r
JOIN    DOCUMENT d ON d.Id_document = r.Id_document
JOIN    CLIENT   c ON c.Code_client = d.Code_client
ORDER BY d.numero, r.num_reglement;
-- Quand date_reglement sera ajoutée, filtrer la période avec :
--   WHERE r.date_reglement BETWEEN @date_debut AND @date_fin


-- ---------------------------------------------------------------------
-- R8. Besoin : situation (relevé) d'un client :
--     total facturé, avoirs reçus, total réglé, solde dû.
--     Solde = factures émises - avoirs - règlements.
-- ---------------------------------------------------------------------
SELECT  c.nom_client,
        COALESCE(SUM(CASE WHEN v.type_document = 'FACTURE' THEN v.total_ttc END), 0) AS total_facture_ttc,
        COALESCE(SUM(CASE WHEN v.type_document = 'AVOIR'   THEN v.total_ttc END), 0) AS total_avoirs_ttc,
        COALESCE(SUM(rg.regle), 0)                                                   AS total_regle,
        COALESCE(SUM(CASE WHEN v.type_document = 'FACTURE' THEN v.total_ttc
                          ELSE -v.total_ttc END), 0)
        - COALESCE(SUM(rg.regle), 0)                                                 AS solde_du
FROM    CLIENT c
LEFT JOIN v_totaux_document v
       ON v.code_client = c.Code_client
      AND v.type_document IN ('FACTURE', 'AVOIR')
      AND v.statut <> 'BROUILLON'
LEFT JOIN (SELECT Id_document, SUM(montant) AS regle
           FROM REGLEMENT GROUP BY Id_document) rg
       ON rg.Id_document = v.id_document
WHERE   c.Code_client = @code_client
GROUP BY c.Code_client, c.nom_client;


-- ---------------------------------------------------------------------
-- R9. Besoin : taux de transformation des devis en factures
--     (devis acceptés devenus une facture, via FACTURE.Id_document).
-- ---------------------------------------------------------------------
SELECT  COUNT(*)                                      AS nb_devis,
        COUNT(f.Id_document_1)                        AS nb_devis_factures,
        ROUND(100 * COUNT(f.Id_document_1) / COUNT(*), 1) AS taux_transformation_pct
FROM    DEVIS dv
JOIN    DOCUMENT d ON d.Id_document = dv.Id_document
LEFT JOIN FACTURE f ON f.Id_document = dv.Id_document
WHERE   d.statut <> 'BROUILLON';

-- ------------------------------------------------------------------------
EXPLAIN SELECT * FROM client WHERE nom LIKE 'nom_utilisateur' AND telephone = 'num_telephone';
EXPLAIN SELECT * FROM facture WHERE statut = 'EMISE' ORDER BY date_emission DESC;
EXPLAIN SELECT * FROM article WHERE code_famille = 'code_famille' AND designation LIKE 'designation';