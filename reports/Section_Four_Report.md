# Section 4 Report — Advanced Centrality & Structural Metrics

## Scope and method

This section builds on the ENGB mutual-friendship graph created in Section 3. It uses **R** and **igraph** only. The graph is undirected and unweighted, so a friendship contributes equally to both endpoints and paths are evaluated without edge weights.

Run the analysis from the repository root:

```sh
Rscript notebooks/04_advanced_centrality_metrics.R
```

The script calculates one record per node with these measures:

- `degree`: number of mutual-friendship links; `degree_centrality` scales this value by `n - 1`.
- `betweenness_centrality`: normalized share of shortest paths that pass through the node.
- `closeness_centrality`: normalized inverse distance to other nodes.
- `pagerank`: importance derived recursively from a node's neighbours (damping = 0.85).
- `clustering_coefficient`: local transitivity, the fraction of possible neighbour-to-neighbour links that exist. Isolated and degree-one nodes are recorded as zero.

## Outputs

After a successful execution, the analysis writes:

- `data/twitch/ENGB/processed/network_analysis/ENGB_advanced_node_metrics.csv` — all node-level metrics.
- `data/twitch/ENGB/processed/network_analysis/ENGB_advanced_metric_summaries.csv` — count, mean, standard deviation, quartiles, 95th/99th percentiles, and extrema for every measure.
- `data/twitch/ENGB/processed/network_analysis/ENGB_advanced_structure_summary.csv` — network density, components, average degree, clustering, path length, diameter, and degree/betweenness centralization.
- Five PNG distribution plots in `images/`, one each for degree, betweenness, closeness, PageRank, and local clustering.

## Structural interpretation

Section 3 established that the network has 7,126 nodes, 35,324 edges, and one connected component. This script quantifies whether that connected structure is concentrated around a small number of highly connected brokers, whether users tend to form tightly knit friendship triangles, and how short routes are between users. The output summary is the authoritative source for the final numerical findings, so the report remains reproducible if the input graph changes.

Expected visual evidence for the final report consists of the five generated distribution plots. Heavy right tails in degree, betweenness, or PageRank identify a hub-and-broker structure; higher clustering alongside short average paths supports a small-world interpretation.
