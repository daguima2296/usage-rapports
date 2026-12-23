"""Crée la base DuckDB, contrôle les données, puis affiche les analyses."""
from pathlib import Path
import duckdb

con = duckdb.connect("usage.duckdb")
for f in ("01_schema.sql", "02_vues.sql"):
    con.execute(Path("sql", f).read_text(encoding="utf-8"))

orphelines = con.execute("SELECT count(*) FROM fait_vue f ANTI JOIN dim_rapport r USING (rapport_id)").fetchone()[0]
vues, somme = con.execute("SELECT (SELECT count(*) FROM fait_vue), (SELECT sum(nb_vues) FROM v_usage_rapport)").fetchone()
assert orphelines == 0 and vues == somme, "Contrôle des données en échec"

for requete in con.extract_statements(Path("sql/03_analyses.sql").read_text(encoding="utf-8")):
    print(con.execute(requete).df().to_string(index=False), "\n")
