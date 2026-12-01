# Section 3 Report — ENGB Network Analysis

## What I did

I used the cleaned ENGB Twitch user data and friendship edge list to build an undirected network: each user is a node, and each mutual friendship is a link. I checked the IDs, removed any self-links or repeated links if present, and calculated each user's number of connections.

I also checked whether the network was connected, whether it could be split into two groups with links only between groups, and whether its links had directions or weights. I saved the network data and summary tables under `data/twitch/ENGB/processed/network_analysis/`, and saved the two plots in `images/`.

## Results

- The network contains **7,126 users** and **35,324 friendship links**.
- It is **undirected** and **unweighted**: friendships have no direction or strength in this analysis.
- All users are part of one connected network.
- Users have an average of about **9.9 friends**. The lowest degree is **1** and the highest is **720**.
- No self-links or repeated undirected links needed to be removed.
- The network is not bipartite, meaning it cannot be divided into two groups where every friendship runs only between the groups.

## Images

- [Network overview](../images/ENGB_network_overview.png)
- [Friend-count distribution](../images/ENGB_degree_distribution.png)

The overview shows the network's overall shape. The distribution plot shows how many users have different numbers of friends. These results describe the ENGB network structure and can be used as a foundation for later analysis.
