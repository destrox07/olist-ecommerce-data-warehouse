
import pandas as pd
from pathlib import Path
from sqlalchemy import inspect
from src.database import get_engine

DATA_DIR = Path("data/raw")


def ingest_data():

    engine = get_engine()

    csv_files = list(DATA_DIR.glob("*.csv"))

    print("STARTING RAW DATA INGESTION")
    print("CSV files found:", len(csv_files))

    inspector = inspect(engine)

    try:
        for file in csv_files:

            table_name = (
                file.stem
                .replace("olist_", "")
                .replace("_dataset", "")
            )

            # Check whether the table already exists
            if inspector.has_table(table_name, schema="raw"):
                print(f"\nSKIPPING: {table_name} already exists")
                continue

            print(f"\nLoading: {file.name}")

            df = pd.read_csv(file)

            df.to_sql(
                name=table_name,
                con=engine,
                schema="raw",
                if_exists="fail",
                index=False,
                chunksize=1000
            )

            print("Rows loaded:", len(df))
            print("Table:", f"raw.{table_name}")

        print("\nRAW DATA INGESTION COMPLETED")

    finally:
        engine.dispose()


if __name__ == "__main__":
    ingest_data()
