"""Génère des données fictives de consultation de rapports (2025). Aucune donnée réelle."""
from pathlib import Path
import numpy as np
import pandas as pd

rng = np.random.default_rng(42)
SORTIE = Path(__file__).parent / "donnees"
SORTIE.mkdir(exist_ok=True)

directions = {"Commerce": 180, "Finance": 90, "Risques": 60, "Marketing": 50, "RH": 40, "Informatique": 80}
utilisateurs = pd.DataFrame(
    [(d, p) for d, n in directions.items() for p in rng.choice(["Collaborateur", "Manager", "Directeur"], n, p=[.8, .17, .03])],
    columns=["direction", "profil"])
utilisateurs.insert(0, "utilisateur_id", range(1, len(utilisateurs) + 1))

themes = ["Ventes", "Budget", "Risque crédit", "Campagnes", "Effectifs", "Incidents"]
n_rapports = 120
rapports = pd.DataFrame({
    "rapport_id": range(1, n_rapports + 1),
    "theme": rng.choice(themes, n_rapports, p=[.3, .2, .15, .15, .1, .1]),
    "date_publication": pd.Timestamp("2023-01-01") + pd.to_timedelta(rng.integers(0, 730, n_rapports), "D"),
    "nb_pages": rng.integers(2, 11, n_rapports)})
rapports.insert(1, "nom_rapport", [f"{t} {i:03d}" for i, t in zip(rapports.rapport_id, rapports.theme)])

# Popularité très inégale, 18 rapports jamais ouverts, 15 abandonnés en cours d'année
poids = rng.lognormal(0, 1.3, n_rapports)
jamais = rng.choice(n_rapports, 18, replace=False)
poids[jamais] = 0
abandonnes = rng.choice(np.setdiff1d(np.arange(n_rapports), jamais), 15, replace=False)
affinite = dict(zip(directions, themes))

jours = pd.bdate_range("2025-01-01", "2025-12-31")
n = 60_000
j = rng.choice(len(jours), n)
r = rng.choice(n_rapports, n, p=poids / poids.sum())
u = rng.choice(len(utilisateurs), n)
# Une direction ouvre surtout les rapports de son thème
garde = (utilisateurs.direction.map(affinite).to_numpy()[u] == rapports.theme.to_numpy()[r]) | (rng.random(n) < .25)
garde &= ~(np.isin(r, abandonnes) & (j > len(jours) * .45))
j, r, u = j[garde], r[garde], u[garde]
page = np.minimum(rng.geometric(.45, len(r)), rapports.nb_pages.to_numpy()[r])
vues = pd.DataFrame({"vue_id": range(1, len(r) + 1), "date_vue": jours[j], "utilisateur_id": u + 1,
                     "rapport_id": r + 1, "page_max": page, "duree_sec": rng.lognormal(3.6, .9, len(r)).round().astype(int)})

for nom, t in {"utilisateurs": utilisateurs, "rapports": rapports, "vues": vues}.items():
    t.to_csv(SORTIE / f"{nom}.csv", index=False)
    print(nom, len(t))
