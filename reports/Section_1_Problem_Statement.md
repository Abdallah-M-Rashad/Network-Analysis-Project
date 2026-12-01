# Section 1: Project Scope, Dataset & Problem Definition

## 1. Project Scope

This project applies Social Network Analysis (SNA) and Machine Learning (ML) to a real-world social network dataset. The core objective is to measure **how much network structure helps explain relationships** by running a **"Before vs. After SNA"** comparison:

* **Before SNA:** ML models trained on non-network node attributes only (baseline).
* **After SNA:** The same baseline attributes augmented with network-derived features (centrality, community membership, common neighbors, Jaccard similarity, Adamic-Adar, preferential attachment, etc.).

We compare at least two ML models, evaluate them fairly on identical train/test splits, and report Accuracy, Precision, Recall, F1, and ROC-AUC.

---

## 2. Dataset Selection

* **Source:** Stanford SNAP (Stanford Network Analysis Project) Dataset Repository
* **Dataset Name:** Twitch Social Networks
* **Dataset Link:** https://snap.stanford.edu/data/twitch-social-networks.html
* **Original Paper:** Rozemberczki, B., Allen, C., & Sarkar, R. (2019). "Multi-scale Attributed Node Embedding." arXiv:1909.13021 — https://github.com/benedekrozemberczki/MUSAE
* **Local Path:** `data/twitch/ENGB/`

### Dataset Description
The Twitch Social Networks are user–user networks of gamers who stream in a specific language. Nodes are users; edges are mutual friendships. Vertex features are derived from the games played & liked, location, and streaming habits. The networks were collected in May 2018.

The repository contains six language-specific networks:

| Language | Nodes | Edges |
| :--- | ---: | ---: |
| DE | 9,498 | 153,138 |
| EN (ENGB) | 7,126 | 35,324 |
| ES | 4,648 | 59,382 |
| FR | 6,549 | 112,666 |
| PT | 1,912 | 31,299 |
| RU | 4,385 | 37,304 |
| **Total** | **34,118** | **429,113** |

For this project we focus on the **ENGB (English)** network: **7,126 users** and **35,324 mutual friendships**.

### Data Files (per language)
| File | Contents |
| :--- | :--- |
| `musae_ENGB_edges.csv` | Edge list of mutual friendships (`from,to`) |
| `musae_ENGB_features.json` | Node features (lists of game / location / streaming-habit feature IDs) |
| `musae_ENGB_target.csv` | Node targets (`id, days, mature, views, partner, new_id`) |

---

## 3. ML Problem Definition (B1)

### Selected Task: **Node Classification (Binary)**

**Problem:** Predict whether a Twitch streamer uses explicit language.

**Input:**
* **Node attributes (non-network / baseline features):** games played & liked, location, and streaming habits (from `musae_ENGB_features.json`), plus raw counts such as days active, views, and partner status (from `musae_ENGB_target.csv`).
* **Network structure:** the mutual-friendship graph (from `musae_ENGB_edges.csv`), used to derive SNA features — degree, centrality (Degree/Betweenness/Closeness/PageRank), clustering coefficient, community ID, common neighbors, Jaccard similarity, Adamic-Adar, and preferential attachment.

**Output:**
* **Class label:** `mature` ∈ {True, False} — whether the streamer uses explicit language (encoded as 1/0).
* **(Optional) Predicted probability** of the positive (explicit-language) class.

**Task type:** Supervised binary node classification on a graph (each node is classified independently, but features may be informed by the node's position in the network).