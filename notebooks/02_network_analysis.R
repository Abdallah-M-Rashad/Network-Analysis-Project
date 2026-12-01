# ==========================================
# Twitch Social Network - ENGB Network Analysis
# ==========================================
# Run from the repository root with:
#   Rscript notebooks/02_network_analysis.R
#
# Requires the igraph package. Data outputs are saved under:
#   data/twitch/ENGB/processed/network_analysis/
# Plots are saved under:
#   images/

if (!requireNamespace("igraph", quietly = TRUE)) {
  stop(
    "Package 'igraph' is required. Install it with install.packages('igraph').",
    call. = FALSE
  )
}

nodes_file <- file.path(
  "data", "twitch", "ENGB", "processed", "before_sna_cleaned.csv"
)

edges_file <- file.path(
  "data", "twitch", "ENGB", "musae_ENGB_edges.csv"
)

output_dir <- file.path(
  "data", "twitch", "ENGB", "processed", "network_analysis"
)

images_dir <- "images"

if (!file.exists(nodes_file)) {
  stop(
    paste("Cleaned node data was not found:", nodes_file),
    call. = FALSE
  )
}

if (!file.exists(edges_file)) {
  stop(
    paste("ENGB edge data was not found:", edges_file),
    call. = FALSE
  )
}

nodes_raw <- read.csv(
  nodes_file,
  stringsAsFactors = FALSE,
  colClasses = c(node_id = "character")
)

edges_raw <- read.csv(
  edges_file,
  stringsAsFactors = FALSE,
  colClasses = c(from = "character", to = "character")
)

if (!"node_id" %in% names(nodes_raw)) {
  stop("The cleaned dataset must contain a 'node_id' column.", call. = FALSE)
}

if (!all(c("from", "to") %in% names(edges_raw))) {
  stop("The edge dataset must contain 'from' and 'to' columns.", call. = FALSE)
}

node_ids <- nodes_raw$node_id

if (length(node_ids) == 0L || anyNA(node_ids) || anyDuplicated(node_ids)) {
  stop("Cleaned node IDs must be present and unique.", call. = FALSE)
}

edges <- data.frame(
  from = as.character(edges_raw$from),
  to = as.character(edges_raw$to),
  stringsAsFactors = FALSE
)

if (anyNA(edges$from) || anyNA(edges$to)) {
  stop("The edge list contains missing endpoint IDs.", call. = FALSE)
}

unknown_ids <- setdiff(unique(c(edges$from, edges$to)), node_ids)

if (length(unknown_ids) > 0L) {
  stop(
    paste(
      "Edge endpoints are missing from the cleaned node data:",
      paste(head(unknown_ids, 10), collapse = ", ")
    ),
    call. = FALSE
  )
}

# The ENGB edge file describes mutual friendships, so represent it as undirected.
# Drop self-loops and repeated undirected edges before creating a simple graph.
input_edge_count <- nrow(edges)
self_loop_count <- sum(edges$from == edges$to)
edges <- edges[edges$from != edges$to, , drop = FALSE]

edge_keys <- paste(
  pmin(edges$from, edges$to),
  pmax(edges$from, edges$to),
  sep = "\r"
)
duplicate_edge_count <- sum(duplicated(edge_keys))
edges <- edges[!duplicated(edge_keys), , drop = FALSE]

graph <- igraph::graph_from_data_frame(
  d = edges,
  directed = FALSE,
  vertices = data.frame(name = node_ids, stringsAsFactors = FALSE)
)

node_degree <- igraph::degree(graph, mode = "all", loops = FALSE)
components <- igraph::components(graph)
is_bipartite <- igraph::is_bipartite(graph)

adjacency_matrix <- igraph::as_adjacency_matrix(
  graph,
  attr = NULL,
  type = "both",
  names = TRUE,
  sparse = TRUE
)

adjacency_list <- split(
  c(edges$to, edges$from),
  factor(c(edges$from, edges$to), levels = node_ids)
)

adjacency_list_output <- data.frame(
  node_id = node_ids,
  neighbors = vapply(
    adjacency_list,
    paste,
    collapse = ";",
    FUN.VALUE = character(1)
  ),
  stringsAsFactors = FALSE
)

node_degree_output <- data.frame(
  node_id = names(node_degree),
  degree = as.integer(node_degree),
  stringsAsFactors = FALSE
)

average_degree <- mean(node_degree)
largest_component_size <- max(components$csize)
is_connected <- length(components$csize) == 1L
is_directed <- igraph::is_directed(graph)
is_weighted <- "weight" %in% igraph::edge_attr_names(graph)

network_summary <- data.frame(
  metric = c(
    "nodes",
    "edges",
    "directed",
    "weighted",
    "bipartite",
    "connected",
    "connected_components",
    "largest_component_nodes",
    "average_degree",
    "minimum_degree",
    "maximum_degree",
    "self_loops_removed",
    "duplicate_undirected_edges_removed"
  ),
  value = c(
    igraph::vcount(graph),
    igraph::ecount(graph),
    is_directed,
    is_weighted,
    is_bipartite,
    is_connected,
    length(components$csize),
    largest_component_size,
    average_degree,
    min(node_degree),
    max(node_degree),
    self_loop_count,
    duplicate_edge_count
  ),
  stringsAsFactors = FALSE
)

dir.create(output_dir, recursive = TRUE, showWarnings = FALSE)
dir.create(images_dir, recursive = TRUE, showWarnings = FALSE)

write.csv(
  edges,
  file.path(output_dir, "ENGB_edge_list.csv"),
  row.names = FALSE
)

write.csv(
  adjacency_list_output,
  file.path(output_dir, "ENGB_adjacency_list.csv"),
  row.names = FALSE
)

# Keep the 7,126 x 7,126 matrix sparse; its dimnames preserve the node order.
saveRDS(
  adjacency_matrix,
  file.path(output_dir, "ENGB_adjacency_matrix.rds")
)

write.csv(
  node_degree_output,
  file.path(output_dir, "ENGB_node_degrees.csv"),
  row.names = FALSE
)

write.csv(
  network_summary,
  file.path(output_dir, "ENGB_network_summary.csv"),
  row.names = FALSE
)

saveRDS(
  graph,
  file.path(output_dir, "ENGB_graph.rds")
)

png(
  file.path(images_dir, "ENGB_network_overview.png"),
  width = 1800,
  height = 1400,
  res = 180
)
graphics::plot(
  graph,
  layout = igraph::layout_with_lgl(graph),
  vertex.size = 1.5,
  vertex.label = NA,
  vertex.color = grDevices::adjustcolor("#2C7FB8", alpha.f = 0.75),
  edge.color = grDevices::adjustcolor("#777777", alpha.f = 0.12),
  edge.width = 0.35,
  main = "Twitch ENGB Mutual-Friendship Network"
)
grDevices::dev.off()

png(
  file.path(images_dir, "ENGB_degree_distribution.png"),
  width = 1400,
  height = 1000,
  res = 160
)
graphics::hist(
  node_degree,
  breaks = 40,
  col = "#2C7FB8",
  border = "white",
  main = "Twitch ENGB Node-Degree Distribution",
  xlab = "Node degree",
  ylab = "Number of nodes"
)
grDevices::dev.off()

cat("Network analysis complete.\n")
cat("Nodes:", igraph::vcount(graph), "\n")
cat("Edges:", igraph::ecount(graph), "\n")
cat("Average degree:", round(average_degree, 3), "\n")
cat("Connected:", is_connected, "\n")
cat("Connected components:", length(components$csize), "\n")
cat("Bipartite:", is_bipartite, "\n")
cat("Directed:", is_directed, "\n")
cat("Weighted:", is_weighted, "\n")
cat("Input edges:", input_edge_count, "\n")
cat("Outputs:", output_dir, "\n")
