import kagglehub
from pathlib import Path
import shutil

# Download the latest Olist dataset
download_path = kagglehub.dataset_download(
    "olistbr/brazilian-ecommerce"
)

print("Dataset downloaded to:", download_path)

# Project destination
source = Path(download_path)
destination = Path("data/raw")

destination.mkdir(parents=True, exist_ok=True)

# Copy CSV files into our project
csv_files = list(source.glob("*.csv"))

for file in csv_files:
    shutil.copy2(file, destination / file.name)
    print("Copied:", file.name)

print("\nDOWNLOAD COMPLETED")
print("Total CSV files:", len(csv_files))
