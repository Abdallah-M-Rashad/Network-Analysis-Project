# ==========================================
# Twitch ENGB: Advanced Centrality & Structural Metrics
# Section 4 (Part A) -- R/igraph only
# ==========================================
# Run from the repository root with:
#   Rscript notebooks/04_advanced_centrality_metrics.R

if (!requireNamespace("igraph", quietly = TRUE)) {
  stop(
    "Package 'igraph' is required. Install it with install.packages('igraph').",
    call. = FALSE
  )
}

source(file.path("src", "centrality_metrics.R"))

graph_file <- file.path(
  "data", "twitch", "ENGB", "processed", "network_analysis", "ENGB_graph.rds"
)
output_dir <- file.path(
  "data", "twitch", "ENGB", "processed", "network_analysis"
)
images_dir <- "images"

if (!file.exists(graph_file)) {
  stop(
    paste("Run notebooks/02_network_analysis.R first; graph not found:", graph_file),
    call. = FALSE
  )
}

dir.create(output_dir, recursive = TRUE, showWarnings = FALSE)
dir.create(images_dir, recursive = TRUE, showWarnings = FALSE)

cat("[1/4] Loading Section 3 graph...\n")
graph <- readRDS(graph_file)

cat("[2/4] Calculating node-level centrality and clustering metrics...\n")
metrics <- calculate_centrality_metrics(graph)

cat("[3/4] Calculating network-level structural summaries...\n")
structure_summary <- calculate_structure_summary(graph, metrics)
metric_summaries <- calculate_metric_summaries(metrics)

write.csv(
  metrics,
  file.path(output_dir, "ENGB_advanced_node_metrics.csv"),
  row.names = FALSE
)
write.csv(
  structure_summary,
  file.path(output_dir, "ENGB_advanced_structure_summary.csv"),
  row.names = FALSE
)
write.csv(
  metric_summaries,
  file.path(output_dir, "ENGB_advanced_metric_summaries.csv"),
  row.names = FALSE
)

cat("[4/4] Saving centrality distribution plots...\n")
plot_specs <- list(
  list("degree_centrality", "Degree centrality", "ENGB_degree_centrality_distribution.png"),
  list("betweenness_centrality", "Betweenness centrality", "ENGB_betweenness_distribution.png"),
  list("closeness_centrality", "Closeness centrality", "ENGB_closeness_distribution.png"),
  list("pagerank", "PageRank", "ENGB_pagerank_distribution.png"),
  list("clustering_coefficient", "Local clustering coefficient", "ENGB_clustering_coefficient_distribution.png")
)

for (spec in plot_specs) {
  values <- metrics[[spec[[1]]]]
  png(file.path(images_dir, spec[[3]]), width = 1400, height = 1000, res = 160)
  graphics::hist(
    values,
    breaks = 50,
    col = "#2C7FB8",
    border = "white",
    main = paste("Twitch ENGB", spec[[2]], "Distribution"),
    xlab = spec[[2]],
    ylab = "Number of nodes"
  )
  grDevices::dev.off()
}

cat("Advanced centrality analysis complete.\n")
cat("Nodes:", igraph::vcount(graph), "| Edges:", igraph::ecount(graph), "\n")
cat("Outputs:", output_dir, "\n")
