# Quels rapports sont vraiment consultés ?

Une entreprise publie 120 rapports sans savoir lesquels servent. Ce projet va de la donnée brute à une décision : garder, vérifier ou retirer. **Toutes les données sont fictives**, générées par `generer_donnees.py`.

**Tableau de bord en ligne :** https://daguima2296.github.io/projets/usage-rapports.html

## Ce que montrent les données
- 38 rapports sur 120 concentrent 80 % des vues.
- 18 rapports n'ont jamais été ouverts en 2025.
- 15 autres n'ont plus été consultés depuis au moins trois mois.

## Le modèle
Un schéma en étoile : `fait_vue` au centre, avec `dim_rapport`, `dim_utilisateur` et `dim_date`.
- `sql/01_schema.sql` : tables
- `sql/02_vues.sql` : usage par rapport et règle de décision
- `sql/03_analyses.sql` : CTE, cumuls et fonctions de fenêtrage
- `powerbi/mesures.dax` : mesures proposées pour une version Power BI, non testées dans l'outil

## Lancer le projet
```
pip install -r requirements.txt
python generer_donnees.py
python lancer.py
```
