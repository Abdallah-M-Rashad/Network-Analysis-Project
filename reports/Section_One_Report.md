# Section One Report — Data Preprocessing Pipeline

**Project:** Network-Analysis-Project  
**Repository:** `Youssef-amr-TheSoloDev/Network-Analysis-Project`  
**PR merged:** #11 — "Add data preprocessing pipeline and baseline outputs"  
**Author:** Fadynaaim15 (Fady Naaim)  
**Merge commit:** `5514da00` (fast-forwarded into `main`, based on `a338fe7f`)  
**Date merged:** 2026-11-30  
**Report scope:** Section 1 — Data Engineering & Preprocessing ("Before SNA")

> **Note:** The PR's `README.md` changes were intentionally excluded from the merge. This report serves as the consolidated technical record of all Section 1 changes and what the pipeline accomplishes, as the author described in the PR README.

---

## 1. Summary of Changes Merged (excluding README)

The PR adds a complete, validated R-based preprocessing pipeline for the Twitch Social Networks (SNAP) dataset. It produces clean "Before SNA" datasets and majority-class baseline outputs for four languages: **DE, ENGB, ES, PTBR**.

### New source files

| File | Purpose |
|------|---------|
| `src/twitch_preprocessing_pipeline.R` | Core reusable pipeline: load raw data → validate → clean → build binary feature matrix → merge with node attributes → compute majority-class baseline → save processed CSVs |
| `notebooks/run_cleaning_pipeline.R` | Runner script that sources the pipeline and executes it for a selected language (defaults to `"PTBR"`) |
| `notebooks/01_data_profiling.R` | Exploratory profiling notebook for ENGB: file existence, missing values, duplicate IDs, feature index ranges, target distributions |

### R environment & reproducibility

| File | Purpose |
|------|---------|
| `.Rprofile` | Activates `renv` on project startup |
| `.gitignore` | Standard R artifacts (`*.Rproj.user`, `.Rhistory`, `.RData`, `.Ruserdata`, `.positai`) |
| `Network-Analysis-Project.Rproj` | RStudio project file |
| `renv.lock` + `renv/` | Locked R package ecosystem; restore via `renv::restore()` |

### Data rename

| Change | Detail |
|--------|--------|
| `data/twitch/DE/musae_DE.json` → `musae_DE_features.json` | Renamed to match the convention used by other languages (`musae_<LANG>_features.json`) |

### Generated processed outputs (per language)

Written to `data/twitch/<LANG>/processed/` for DE, ENGB, ES, PTBR:

| File | Description |
|------|-------------|
| `before_sna_cleaned.csv` | Merged node-level dataset: `node_id` + binary feature columns + `days`, `views`, `partner`, `mature` |
| `before_sna_features.csv` | Binary feature matrix (JSON-derived features, one column per feature index) |
| `before_sna_target.csv` | Target labels (`mature`) aligned to node IDs |
| `baseline_summary.csv` | Train/test split sizes, majority class, baseline accuracy |
| `baseline_confusion_matrix.csv` | Confusion matrix for the majority-class baseline |

### Dependency management

| Change | Detail |
|--------|--------|
| `requirments.txt` → `requirements.txt` | Filename typo fixed; same six Python packages (networkx, scikit-learn, pandas, numpy, matplotlib, seaborn) |

## 2. Section 1: What the Pipeline Does

The pipeline (`src/twitch_preprocessing_pipeline.R`, function `run_pipeline(language)`) performs the following steps for a given Twitch language code:

### 2.1 Raw data loading
Reads three inputs from `data/twitch/<LANG>/`:
- `musae_<LANG>_features.json` — node feature indices (named list of integer vectors keyed by node ID)
- `musae_<LANG>_edges.csv` — mutual friendship edges (`from`, `to`)
- `musae_<LANG>_target.csv` — node attributes (`new_id`, `days`, `views`, `partner`, `mature`)

### 2.2 Defensive validation
Before producing any output, the pipeline checks:
- All three input files exist
- JSON is a valid named list; edges CSV has `from`/`to`; target CSV has required columns
- No missing values in target, edges, or features
- No duplicate node IDs in JSON or target
- Edge node IDs and target node IDs all exist in the JSON node set; JSON and target ID sets match exactly
- Boolean columns (`partner`, `mature`) contain only `"True"`/`"False"`
- Numeric columns (`days`, `views`) are numeric
- Feature indices are finite, non-negative integers

Any failure stops execution with a clear error message.

### 2.3 Feature cleaning & binary matrix
- Duplicate feature indices within each node are removed (`unique()`)
- A global expected feature space (`0:3169`, derived from ENGB's 3,170 features) defines matrix columns `feature_0` … `feature_3169`
- Each node's features become a binary presence/absence row (1 if feature present, 0 otherwise)
- Validated: matrix contains only `0`/`1`; row sums match cleaned feature counts

### 2.4 Merged "Before SNA" dataset
- Target rows are reordered to match the original JSON node order
- `partner` and `mature` are converted from `"True"`/`"False"` strings to `1`/`0` integers
- Final columns: `node_id`, `feature_*` (3,170 binary columns), `days`, `views`, `partner`, `mature`
- Validated: no duplicate node IDs, no missing values, all nodes preserved, all feature values binary

### 2.5 Deliverables & round-trip validation
Three CSVs per language are written to `data/twitch/<LANG>/processed/`. Each saved file is re-read and validated for round-trip integrity (row counts, node ID alignment, binary target consistency).

### 2.6 Baseline evaluation ("Before SNA" reference)
- Stratified 80/20 train/test split by `mature` class, `set.seed(42)` for reproducibility
- Majority-class classifier: predicts the most frequent training class for all test samples
- Outputs: `baseline_summary.csv` (accuracy, sample counts) and `baseline_confusion_matrix.csv`
- Example results:
  - **DE:** 7,597 train / 1,901 test, majority class `True`, accuracy ≈ 60.4%
  - **PTBR:** 1,528 train / 384 test, majority class `False`, accuracy ≈ 65.4%

### 2.7 Multi-language execution
`run_all_languages()` iterates over `c("DE", "ENGB", "ES", "FR", "PTBR", "RU")`, wrapping each in `tryCatch` so one language's failure does not halt the others. Writes `data/twitch/all_languages_summary.csv` with per-language status and baseline accuracy.

> **Limitation:** FR and RU datasets exist in the repo but have no processed outputs in this PR and will fail silently under `run_all_languages()` due to the hardcoded feature space (see Section 4).



## 3. What the Author Tried to Communicate in the README

The PR's README expansion (excluded from the merge) attempted to document:
- The 9-step preprocessing workflow
- Available vs. tested languages (DE, ENGB, ES, FR, PTBR, RU available; ENGB, ES, PTBR tested)
- Generated output file specifications (columns, purpose of each CSV)
- R / `renv` installation and usage instructions
- Section 1 / Section 2 results placeholders

This report captures that same Section 1 technical content in a dedicated file so the repository `README.md` remains unchanged.

---

## 4. Known Limitations (Follow-Up Items)

| # | Issue | Impact |
|---|-------|--------|
| 1 | **File encoding** — all new files committed as UTF-16LE with BOM | `source()` and standard tooling may fail; convert to UTF-8 |
| 2 | **Hardcoded feature space** — `EXPECTED_FEATURE_IDS <- 0:3169` is ENGB-specific | DE/ES/PTBR may work only if indices fall in range; FR/RU will fail validation |
| 3 | **Runner mismatch** — `run_cleaning_pipeline.R` runs only PTBR; README references `run_all_languages()` | Inconsistency between script and documentation |
| 4 | **Committed generated data** — large processed CSVs tracked directly in Git | Repo bloat; noisy future diffs; consider Git LFS or `.gitignore` for `data/*/processed/` |
| 5 | **Implicit package install** — `install.packages("jsonlite")` inside `run_pipeline()` | Side-effect dependency installation; should rely on `renv::restore()` |
| 6 | **No CI / tests** — no GitHub Actions or unit tests | No automated gate against regressions |

---

## 5. Conclusion

PR #11 delivers a functional, validated "Before SNA" preprocessing pipeline for four Twitch languages (DE, ENGB, ES, PTBR) with majority-class baseline references. The merge includes all source code, R environment configuration (`renv`), and processed outputs. `README.md` was intentionally excluded; this report documents the Section 1 work instead.

Follow-up work should resolve the encoding, per-language feature space, runner/documentation alignment, and CI gaps before Section 2 (ML modeling: after-SNA feature comparison) begins.
