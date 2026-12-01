# Section 5: Community Detection & Network Visualization (Part A)

## Community Detection Summary
- **Algorithm:** Louvain modularity-based community detection (`igraph::cluster_louvain`) on the Twitch ENGB undirected network.
- **Communities Detected:** 16
- **Modularity Score:** 0.4498
- **Top Hubs Highlighted:** Top 20 nodes by degree
- **Deliverable Files:**
  - `data/twitch/ENGB/processed/network_analysis/ENGB_communities.csv`
  - `data/twitch/ENGB/processed/network_analysis/ENGB_community_summary.csv`

## Visual Assets & Descriptions
- **`images/ENGB_communities.png`**: Network overview showing detected Louvain communities color-coded by `community_id`.
- **`images/ENGB_communities_hubs.png`**: Community network highlighting key hub nodes by node size and degree rank alongside community color coding.