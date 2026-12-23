-- 1. Combien de rapports garder, vérifier ou retirer ?
SELECT decision, count(*) AS rapports, sum(nb_vues) AS vues
FROM v_decision_rapport GROUP BY decision ORDER BY rapports DESC;

-- 2. Combien de rapports concentrent 80 % des vues ? (cumul par fenêtre)
WITH classement AS (
  SELECT rapport_id, nb_vues,
         row_number() OVER (ORDER BY nb_vues DESC, rapport_id) AS rang,
         sum(nb_vues) OVER (ORDER BY nb_vues DESC, rapport_id ROWS UNBOUNDED PRECEDING) * 1.0 / sum(nb_vues) OVER () AS cumul
  FROM v_usage_rapport)
SELECT min(rang) AS rapports_pour_80_pct, (SELECT count(*) FROM dim_rapport) AS total FROM classement WHERE cumul >= 0.8;

-- 3. Quelle direction utilise vraiment les rapports ? (LEFT JOIN pour compter aussi ceux qui n'ouvrent rien)
SELECT u.direction, count(DISTINCT u.utilisateur_id) AS effectif, count(DISTINCT f.utilisateur_id) AS lecteurs,
       round(count(f.vue_id) * 1.0 / count(DISTINCT u.utilisateur_id), 1) AS vues_par_personne
FROM dim_utilisateur u LEFT JOIN fait_vue f USING (utilisateur_id)
GROUP BY u.direction ORDER BY vues_par_personne DESC;

-- 4. Évolution mensuelle, comparée au mois précédent
WITH m AS (SELECT d.debut_mois, count(f.vue_id) AS vues FROM dim_date d LEFT JOIN fait_vue f ON f.date_vue = d.date_jour GROUP BY 1)
SELECT debut_mois, vues, round(100.0 * (vues - lag(vues) OVER w) / lag(vues) OVER w, 1) AS evolution_pct
FROM m WINDOW w AS (ORDER BY debut_mois) ORDER BY 1;

-- 5. Le rapport le plus consulté de chaque direction
WITH v AS (
  SELECT u.direction, r.nom_rapport, count(*) AS vues,
         row_number() OVER (PARTITION BY u.direction ORDER BY count(*) DESC) AS rang
  FROM fait_vue f JOIN dim_utilisateur u USING (utilisateur_id) JOIN dim_rapport r USING (rapport_id)
  GROUP BY u.direction, r.nom_rapport)
SELECT direction, nom_rapport, vues FROM v WHERE rang = 1 ORDER BY vues DESC;
