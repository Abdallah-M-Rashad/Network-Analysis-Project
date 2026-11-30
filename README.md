# Social Networks Final Project

## Project Overview

This repository contains the code, analysis, and documentation for the **Introduction to Social Networks Final Project**.

The primary goal is to apply Social Network Analysis (SNA) to the Twitch Social Networks dataset and use Machine Learning (ML) to evaluate how network structure contributes to predicting node attributes.

The project focuses on a **Before vs. After SNA** comparison, investigating whether adding network-derived features improves machine learning performance.

---

## Project Objectives

### Part A: Network Analysis (SNA)

Explore and quantify the social structure of the Twitch network using graph analysis techniques.

- **Graph Representation:** Adjacency matrices, edge lists, and adjacency lists.
- **Basic Metrics:** Node degree, average degree, connectivity, and graph properties.
- **Advanced Metrics:** Degree, Betweenness, Closeness, PageRank, and clustering coefficients.
- **Community Detection:** Identify communities using modularity-based algorithms.

### Part B: Machine Learning (Before vs. After SNA)

Evaluate the predictive value of network-derived features.

- **Problem Definition:** Binary node classification — predict whether a Twitch streamer uses explicit language (`mature` target).
- **Feature Engineering:**
  - **Before SNA:** Non-network node attributes and JSON-based features.
  - **After SNA:** Before SNA features combined with network-derived features such as centrality, community membership, and neighborhood-based metrics.
- **Modeling:** Compare at least two machine learning models, such as Logistic Regression and Random Forest.
- **Evaluation:** Use a consistent train/test split and evaluate models using Accuracy, Precision, Recall, F1-score, and ROC-AUC.

---

## Dataset

- **Source:** [Stanford SNAP – Twitch Social Networks](https://snap.stanford.edu/data/twitch-social-networks.html)
- **Dataset Name:** Twitch Social Networks.
- **Description:** A collection of Twitch streamer social networks.

The project includes six language-specific datasets:

- DE
- ENGB
- ES
- FR
- PTBR
- RU

Each language dataset contains node information, friendship connections, and node features.

The original dataset collection contains approximately **34,118 nodes** and **429,113 mutual friendships** across its language-specific networks. Individual dataset sizes may vary.

---

## Tools & Technologies

- **Network Analysis (Part A):** R, `igraph`.
- **Machine Learning (Part B):** Python, `scikit-learn`, `NetworkX` (or other approved alternatives).
- **Data Engineering & Preprocessing:** R, `jsonlite`, and base R utilities.
- **Data Manipulation:** Python (`pandas`, `numpy`) or R.
- **Visualization:** R plotting libraries, Python (`matplotlib`, `seaborn`).
- **R Environment Management:** `renv`.

---

## Data Engineering – Preprocessing & Before SNA

### Objective

Prepare clean, consistent datasets for the Before SNA baseline and establish a reusable preprocessing workflow for the Twitch language datasets.

### Available Languages

The repository contains six language-specific datasets:

- DE
- ENGB
- ES
- FR
- PTBR
- RU

### Tested Languages

The preprocessing pipeline has currently been executed and tested on:

- ENGB
- ES
- PTBR

The remaining datasets are available in the repository but have not yet been processed through the pipeline.

### Preprocessing Workflow

The preprocessing pipeline performs the following operations:

1. Load the raw node attributes, edge lists, and JSON feature files.
2. Inspect missing values and duplicate records.
3. Validate node ID consistency across the input files.
4. Detect and remove duplicated feature indices within each node.
5. Convert sparse JSON features into a binary feature matrix.
6. Combine JSON-based features with available node attributes.
7. Separate input features from the target variable.
8. Validate the generated datasets and their dimensions.
9. Generate a majority-class baseline for reference.

### Before SNA Feature Set

The Before SNA feature matrix contains non-network information only.

It includes:

- JSON-based node features represented as binary columns.
- Available node attributes, such as `days`, `views`, and `partner`.
- The target variable `mature` is stored separately from the input feature matrix.

**Important:** Network-derived features, such as degree, centrality, and community membership, are excluded from the Before SNA feature set.

### Generated Outputs

For each processed language, the pipeline generates the following files inside its `processed/` directory:

| File | Description |
|---|---|
| `before_sna_cleaned.csv` | Cleaned dataset containing node attributes, JSON features, and target information. |
| `before_sna_features.csv` | Input feature matrix without network-derived features or target labels. |
| `before_sna_target.csv` | Target labels (`mature`) associated with their node IDs. |
| `baseline_summary.csv` | Summary of the majority-class baseline evaluation. |
| `baseline_confusion_matrix.csv` | Confusion matrix for the baseline predictions. |

The generated outputs are currently available for ENGB, ES, and PTBR.

### Baseline Evaluation

A majority-class classifier is used as a simple reference baseline before applying machine learning models.

The baseline predicts the most frequent target class for every test sample. Its purpose is to provide a reference point for evaluating the performance of subsequent models.

### Implementation Files

- `notebooks/01_data_profiling.R` — Initial dataset exploration and profiling.
- `notebooks/run_cleaning_pipeline.R` — Pipeline execution script.
- `src/twitch_preprocessing_pipeline.R` — Reusable preprocessing functions and multi-language pipeline implementation.

---

## Repository Structure

```text
Network-Analysis-Project/
│
├── data/
│   └── twitch/
│       ├── DE/
│       ├── ENGB/
│       │   └── processed/
│       ├── ES/
│       │   └── processed/
│       ├── FR/
│       ├── PTBR/
│       │   └── processed/
│       └── RU/
│
├── notebooks/
│   ├── 01_data_profiling.R
│   └── run_cleaning_pipeline.R
│
├── src/
│   └── twitch_preprocessing_pipeline.R
│
├── reports/
│   └── Section_1_Problem_Statement.md
│
├── renv/
├── .gitignore
├── .Rprofile
├── renv.lock
├── requirements.txt
├── Network-Analysis-Project.Rproj
├── README.md
└── LICENSE
```

*Note: The structure above reflects the current repository organization. Additional analysis scripts, notebooks, visualizations, and reports may be added as the project develops.*

---

## Installation & Usage

### 1. Clone the Repository

```bash
git clone https://github.com/Youssef-amr-TheSoloDev/Network-Analysis-Project.git

cd Network-Analysis-Project
```

### 2. Install Python Dependencies

If you are working on the Python machine learning part, install the required packages using:

```bash
pip install -r requirements.txt
```

### 3. Restore R Dependencies

The R environment is managed using `renv`.

After opening the project in RStudio, restore the required R packages using:

```r
install.packages("renv")
renv::restore()
```

### 4. Run the Data Preprocessing Pipeline

Open the project in RStudio and set the working directory to the project root.

Run the pipeline execution script:

```r
source("notebooks/run_cleaning_pipeline.R")
```

The script loads the reusable functions from:

```text
src/twitch_preprocessing_pipeline.R
```

The selected language can be changed in the runner script to process a specific dataset.

To process all supported languages, use the `run_all_languages()` function provided by the preprocessing pipeline.

### 5. Run the Remaining Analysis

- **Part A:** Execute the R scripts for network construction, network metrics, and community detection.
- **Part B:** Execute the machine learning workflow to perform feature engineering, model training, and Before/After SNA comparison.

---

## Results & Insights

*This section will be updated after completing the network analysis and machine learning experiments.*

### Part A: Network Structure

- **Visualizations:** Network graphs and community detection results.
- **Key Findings:** To be added after completing the network analysis.

### Part B: Machine Learning Performance

**Models Evaluated:** To be completed.

| Feature Set | Accuracy | Precision | Recall | F1-Score | ROC-AUC |
|---|---:|---:|---:|---:|---:|
| Before SNA | TBD | TBD | TBD | TBD | TBD |
| After SNA | TBD | TBD | TBD | TBD | TBD |

**Key Insights:**

- Performance improvement: To be evaluated.
- Most important features: To be identified.
- Contribution of network structure: To be discussed based on experimental results.

---

## Final Report

The comprehensive project report, including methodology, implementation details, mathematical justifications, visualizations, and experimental results, will be available in the `reports/` directory as the project progresses.

---

## Authors

- **Name:** Youssef Amr
- **Group:** 001

*Additional team contributions and responsibilities will be documented as the project progresses.*