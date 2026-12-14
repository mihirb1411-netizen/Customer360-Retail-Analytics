# Data folder

Nothing in `raw/` or `processed/` is committed (see `.gitignore`).

- `raw/`: the original Online Retail II file. Notebook `01_Data_Acquisition.ipynb` downloads it from the UCI repository (https://doi.org/10.24432/C5CG6D, CC BY 4.0) and records a manifest with file hashes.
- `processed/`: cleaned Parquet tables and the SQLite database, created by notebooks 02 to 07.
- `exports/`: small CSV and JSON files for BI tools and the dashboard, created by notebooks 03 to 07. See `docs/data_dictionary.md`.
