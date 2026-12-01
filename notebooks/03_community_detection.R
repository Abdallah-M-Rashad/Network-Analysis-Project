# ==========================================
# Twitch Social Network - ENGB Community Detection & Visualization
# Section 5: Community Detection & Network Visualization (Part A)
# ==========================================
# Run from the repository root with:
#   Rscript notebooks/03_community_detection.R
#
# Requires the igraph package. Data outputs are saved under:
#   data/twitch/ENGB/processed/network_analysis/
# Plots are saved under:
#   images/

cat("[1/5] Checking igraph package...\n")

if (!requireNamespace("igraph", quietly = TRUE)) {
  stop(
    "Package 'igraph' is required. Install it with install.packages('igraph').",
    call. = FALSE
  )
}

graph_file <- file.path(
  "data", "twitch", "ENGB", "processed", "network_analysis", "ENGB_graph.rds"
)

degrees_file <- file.path(
  "data", "twitch", "ENGB", "processed", "network_analysis", "ENGB_node_degrees.csv"
)

output_dir <- file.path(
  "data", "twitch", "ENGB", "processed", "network_analysis"
)

images_dir <- "images"

if (!file.exists(graph_file)) {
  stop(
    paste("ENGB graph file was not found:", graph_file),
    call. = FALSE
  )
}

dir.create(output_dir, recursive = TRUE, showWarnings = FALSE)
dir.create(images_dir, recursive = TRUE, showWarnings = FALSE)

cat("[2/5] Loading ENGB graph and node degrees...\n")

# Load the undirected ENGB graph prepared in Part A
graph <- readRDS(graph_file)
node_ids <- igraph::V(graph)$name
node_degree <- igraph::degree(graph, mode = "all", loops = FALSE)

if (length(node_ids) == 0L || anyNA(node_ids)) {
  stop("Graph vertices must have valid non-missing names.", call. = FALSE)
}

if (file.exists(degrees_file)) {
  deg_df <- read.csv(
    degrees_file,
    stringsAsFactors = FALSE,
    colClasses = c(node_id = "character", degree = "integer")
  )
  if ("node_id" %in% names(deg_df) && "degree" %in% names(deg_df)) {
    matched_deg <- deg_df$degree[match(node_ids, deg_df$node_id)]
    if (!anyNA(matched_deg)) {
      node_degree <- matched_deg
    }
  }
}

cat("[3/5] Running Louvain community detection and identifying key hubs...\n")

# Detect communities using Louvain (modularity-based)
set.seed(42)
comm <- igraph::cluster_louvain(graph)
membership_vec <- as.integer(igraph::membership(comm))
modularity_score <- igraph::modularity(comm)
num_communities <- length(unique(membership_vec))

# Identify key hubs based on node degree
top_n_hubs <- min(20L, length(node_ids))
hub_order <- order(node_degree, decreasing = TRUE)
hub_nodes <- node_ids[hub_order[seq_len(top_n_hubs)]]
is_hub <- node_ids %in% hub_nodes

cat("[4/5] Saving community mappings and summary tables...\n")

# Save node-to-community mapping table
communities_df <- data.frame(
  node_id = node_ids,
  community_id = membership_vec,
  degree = as.integer(node_degree),
  is_top_hub = is_hub,
  stringsAsFactors = FALSE
)

write.csv(
  communities_df,
  file.path(output_dir, "ENGB_communities.csv"),
  row.names = FALSE
)

# Save per-community node counts and modularity score
comm_sizes <- sort(table(membership_vec), decreasing = TRUE)
comm_summary_df <- data.frame(
  community_id = as.integer(names(comm_sizes)),
  node_count = as.integer(comm_sizes),
  modularity = modularity_score,
  stringsAsFactors = FALSE
)

write.csv(
  comm_summary_df,
  file.path(output_dir, "ENGB_community_summary.csv"),
  row.names = FALSE
)

cat("[5/5] Computing layout and generating visualizations...\n")

palette_colors <- grDevices::hcl.colors(
  n = max(num_communities, 1L),
  palette = "Dynamic"
)
node_colors <- grDevices::adjustcolor(
  palette_colors[membership_vec],
  alpha.f = 0.85
)

set.seed(42)
layout_coords <- igraph::layout_with_lgl(graph, maxiter = 100)

# Light edge color so connections are visible without slowing down rendering
edge_col_light <- grDevices::adjustcolor("#999999", alpha.f = 0.08)

# Plot 1: Communities overview
cat("Saving ENGB_communities.png...\n")
png(
  file.path(images_dir, "ENGB_communities.png"),
  width = 1400,
  height = 1050,
  res = 130
)
graphics::plot(
  graph,
  layout = layout_coords,
  vertex.size = 2.2,
  vertex.label = NA,
  vertex.color = node_colors,
  edge.color = edge_col_light,
  edge.width = 0.25,
  main = paste0(
    "Twitch ENGB Communities (Louvain) | Modularity = ",
    round(modularity_score, 4)
  )
)
grDevices::dev.off()

# Plot 2: Communities highlighting key hubs clearly
vertex_sizes <- ifelse(is_hub, 8.5, 1.8)
vertex_colors_hubs <- ifelse(is_hub, "#111111", node_colors)
vertex_labels <- ifelse(node_ids %in% head(hub_nodes, 8L), node_ids, NA)

cat("Saving ENGB_communities_hubs.png...\n")
png(
  file.path(images_dir, "ENGB_communities_hubs.png"),
  width = 1400,
  height = 1050,
  res = 130
)
graphics::plot(
  graph,
  layout = layout_coords,
  vertex.size = vertex_sizes,
  vertex.label = vertex_labels,
  vertex.label.cex = 1.0,
  vertex.label.font = 2,
  vertex.label.color = "red",
  vertex.color = vertex_colors_hubs,
  edge.color = edge_col_light,
  edge.width = 0.25,
  main = paste0(
    "Twitch ENGB Communities & Key Hubs (Top ",
    top_n_hubs,
    " by Degree)"
  )
)
grDevices::dev.off()

cat("Section 5 community detection complete.\n")
cat("Communities detected:", num_communities, "\n")
cat("Modularity score:", round(modularity_score, 4), "\n")
cat("Top hubs count:", top_n_hubs, "\n")
cat("Outputs saved to:", output_dir, "\n")