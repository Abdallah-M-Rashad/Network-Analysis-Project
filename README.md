# Social Networks Final Project

## Project Overview
This repository contains the code, analysis, and final report for the **Introduction to Social Networks Final Project**. The primary goal of this project is to apply Social Network Analysis (SNA) to a real-world dataset and utilize Machine Learning (ML) to measure how much network structure helps explain relationships. 

The core of the project revolves around a **"Before vs. After SNA"** comparison, demonstrating how adding network-derived features impacts ML model performance.

---

## Project Objectives

### Part A: Network Analysis (SNA)
Exploration and quantification of the social structure using network metrics.
* **Graph Representation:** Matrix, edge lists, and adjacency lists.
* **Basic Metrics:** Node degree, average degree, connectivity, and special graph properties.
* **Advanced Metrics:** Centrality measures (Degree, Betweenness, Closeness, PageRank) and Clustering Coefficients.
* **Community Detection:** Identifying communities using modularity-based algorithms.

### Part B: Machine Learning (Before vs. After SNA)
Evaluating the predictive power of network features.
* **Problem Definition:** [Link Prediction / Node Classification / Clustering] *(Choose one and specify here)*.
* **Feature Engineering:**
  * **Before SNA:** Non-network features (node attributes, raw counts) or simple baselines.
  * **After SNA:** Baseline features + Network features (centrality, community IDs, common neighbors, Jaccard similarity, Adamic-Adar, preferential attachment).
* **Modeling:** Comparing at least two ML models (e.g., Logistic Regression vs. Random Forest) and justifying the final choice.
* **Evaluation:** Ensuring a fair comparison using identical train/test splits (with data leakage prevention for link prediction) and evaluating via Accuracy, Precision, Recall, F1, and ROC-AUC.

---

## 📊 Dataset
* **Source:** [Stanford SNAP Dataset Repository](https://snap.stanford.edu/data/) *(or specify your exact dataset link here)*
* **Dataset Name:** `[Insert Dataset Name, e.g., Facebook Social Circles, Epinions, etc.]`
* **Description:** 
  * **Nodes:** `[Describe what a node represents, e.g., users, papers]`
  * **Edges:** `[Describe what an edge represents, e.g., friendships, citations]`
  * **Size:** `[Number of nodes]` nodes and `[Number of edges]` edges.

---

## 🛠️ Tools & Technologies
* **Programming Languages:** Python / R *(Keep what you used)*
* **Network Analysis:** `NetworkX`, `igraph`
* **Machine Learning:** `scikit-learn`, `caret`, `randomForest`
* **Data Manipulation:** `pandas`, `numpy`
* **Visualization:** `matplotlib`, `seaborn`, `Cytoscape` / `Grapistry` *(if used for Part A)*

---

## 📂 Repository Structure
```text
├── data/                   # Raw and processed dataset files
├── notebooks/              # Jupyter notebooks for Part A and Part B
│   ├── PartA_SNA.ipynb     # Network analysis and visualization
│   └── PartB_ML.ipynb      # Machine learning before/after SNA
├── src/                    # Modular Python/R scripts (if applicable)
├── images/                 # Generated plots, graphs, and screenshots
├── reports/                # Final PDF report and supplementary docs
│   └── Project Report_[Dataset Name].pdf
├── requirements.txt        # Python dependencies
└── README.md               # Project documentation
```

---

## 🚀 Installation & Usage

1. **Clone the repository:**
   ```bash
   git clone https://github.com/Youssef-amr-TheSoloDev/Network-Analysis-Project.git
   cd Network-Analysis-Project
   ```

2. **Install dependencies:**
   If using Python, install the required packages:
   ```bash
   pip install -r requirements.txt
   ```

3. **Run the Analysis:**
   * Open `notebooks/PartA_SNA.ipynb` to view the network analysis, centrality calculations, and community detection.
   * Open `notebooks/PartB_ML.ipynb` to see the feature engineering, model training, and the Before/After SNA performance comparison.

---

# ''to be fulled when project finish''

---

## Results & Insights

### Part A: Network Structure
* **Visualizations:** *(Link to images or add them below)*
  ![Network Graph](images/network_graph.png)
  ![Communities](images/community_detection.png)
* **Key Findings:** The network exhibits [small-world / scale-free] properties. The average clustering coefficient is `[X]`, indicating `[insight about cliques/communities]`.

### Part B: Machine Learning Performance
**Model Chosen:** `[e.g., Random Forest]` *(Justification: Handles non-linear relationships and class imbalance better than Logistic Regression).*

| Feature Set | Accuracy | Precision | Recall | F1-Score | ROC-AUC |
| :--- | :---: | :---: | :---: | :---: | :---: |
| **Before SNA** | 0.XX | 0.XX | 0.XX | 0.XX | 0.XX |
| **After SNA** | **0.XX** | **0.XX** | **0.XX** | **0.XX** | **0.XX** |

**Key Insights:**
* **Performance Jump:** Adding SNA features improved the F1-score by `[X]%`.
* **Feature Importance:** The most predictive network features were `[e.g., Common Neighbors, PageRank]`, suggesting that relationships in this network are primarily driven by `[e.g., triadic closure / popular hubs]`.
* *(Add more specific insights based on your B6 requirements here).*

---

## Final Report
The comprehensive project report, including detailed code explanations, step-by-step screenshots, and full mathematical justifications, can be found here:
**[Project Report_[Dataset Name].pdf](reports/Project%20Report_[Dataset Name].pdf)**

---

## Author
* **Name:** `Youssef Amr | the solo dev`
* **Group:** `001`