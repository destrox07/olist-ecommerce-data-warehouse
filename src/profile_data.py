import pandas as pd
from pathlib import Path

DATA_DIR = Path("data/raw")

def profile_dataset():
    csv_files = list(DATA_DIR.glob("*.csv"))

    print("=" * 60)
    print("OLIST DATASET PROFILING")
    print("=" * 60)

    for file in csv_files:
        print(f"\nDATASET: {file.name}")

        df = pd.read_csv(file)

        print("Rows:", len(df))
        print("Columns:", len(df.columns))
        print("Column names:", list(df.columns))

        print("\nMissing values:")
        print(df.isnull().sum())

        print("\nDuplicate rows:", df.duplicated().sum())

        print("\nData types:")
        print(df.dtypes)

        print("-" * 60)

if __name__ == "__main__":
    profile_dataset()
