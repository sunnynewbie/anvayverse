# Check scrapper path accessibility
from pathlib import Path

scrapper_path = Path(r"C:\Users\sunny\bhajan_scapper\scrapper\data\csv\works.csv")
try:
    if scrapper_path.exists():
        print(f"Scrapper works.csv exists, size: {scrapper_path.stat().st_size} bytes")
    else:
        print("Scrapper works.csv does not exist")
except Exception as e:
    print(f"Exception accessing scrapper: {e}")
