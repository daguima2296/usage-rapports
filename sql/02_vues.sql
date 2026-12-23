-- LEFT JOIN depuis les rapports : sinon ceux qui n'ont jamais été ouverts disparaissent du résultat
CREATE OR REPLACE VIEW v_usage_rapport AS
SELECT r.rapport_id, r.nom_rapport, r.theme, r.date_publication, r.nb_pages,
       count(f.vue_id)                         AS nb_vues,
       count(DISTINCT f.utilisateur_id)        AS nb_lecteurs,
       max(f.date_vue)                         AS derniere_vue,
       avg(f.page_max * 1.0 / r.nb_pages)      AS profondeur_lecture
FROM dim_rapport r
LEFT JOIN fait_vue f USING (rapport_id)
GROUP BY ALL;

-- Une règle simple et lisible, à valider avec le métier
CREATE OR REPLACE VIEW v_decision_rapport AS
SELECT *,
       CASE WHEN nb_vues = 0                                          THEN 'Retirer'
            WHEN derniere_vue < DATE '2025-12-31' - INTERVAL 90 DAY   THEN 'À vérifier : plus consulté'
            WHEN nb_lecteurs < 5                                      THEN 'À vérifier : très peu de lecteurs'
            ELSE 'Garder' END AS decision
FROM v_usage_rapport;
