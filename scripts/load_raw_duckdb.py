"""Charge les CSV Olist dans le schéma RAW d'une base DuckDB, comme le fait COPY INTO dans Snowflake.

Utilisé par la CI et pour tester le projet en local, sans compte Snowflake.
"""

from pathlib import Path

import duckdb

ROOT = Path(__file__).resolve().parent.parent
CSV_DIR = ROOT / "DATA DBT"
DATABASE = ROOT / "OLIST.duckdb"


def main() -> None:
    with duckdb.connect(str(DATABASE)) as connection:
        connection.execute("CREATE SCHEMA IF NOT EXISTS RAW")
        for csv_file in sorted(CSV_DIR.glob("olist_*_dataset.csv")):
            table = csv_file.name.removesuffix("_dataset.csv")
            # Les dates restent en texte : c'est la couche staging qui les convertit.
            connection.execute(
                f"""
                CREATE OR REPLACE TABLE RAW.{table} AS
                SELECT * FROM read_csv(
                    ?, header = true,
                    auto_type_candidates = ['BIGINT', 'DOUBLE', 'VARCHAR'],
                    sample_size = -1
                )
                """,
                [str(csv_file)],
            )
            count = connection.execute(f"SELECT COUNT(*) FROM RAW.{table}").fetchone()[0]
            print(f"RAW.{table} : {count} lignes")


if __name__ == "__main__":
    main()
