# ============================================================
# Twitch ENGB: reusable advanced centrality and structure metrics
# Section 4 (Part A) -- R/igraph only
# ============================================================

metric_summary <- function(x) {
  x <- as.numeric(x)
  stats <- stats::quantile(
    x,
    probs = c(0, 0.25, 0.5, 0.75, 0.95, 0.99, 1),
    names = FALSE,
    type = 7
  )

  data.frame(
    count = length(x),
    mean = mean(x),
    sd = stats::sd(x),
    minimum = stats[1],
    q1 = stats[2],
    median = stats[3],
    q3 = stats[4],
    p95 = stats[5],
    p99 = stats[6],
    maximum = stats[7],
    stringsAsFactors = FALSE
  )
}

calculate_centrality_metrics <- function(graph) {
  if (!inherits(graph, "igraph")) {
    stop("graph must be an igraph object.", call. = FALSE)
  }
  if (igraph::is_directed(graph)) {
    stop("Section 4 expects an undirected mutual-friendship graph.", call. = FALSE)
  }
  if (igraph::vcount(graph) == 0L || anyNA(igraph::V(graph)$name)) {
    stop("Graph vertices must have non-missing names.", call. = FALSE)
  }

  node_ids <- igraph::V(graph)$name
  degree_raw <- igraph::degree(graph, mode = "all", loops = FALSE)
  degree_centrality <- degree_raw / max(igraph::vcount(graph) - 1L, 1L)
  betweenness_centrality <- igraph::betweenness(
    graph, directed = FALSE, normalized = TRUE, weights = NA
  )
  closeness_centrality <- igraph::closeness(
    graph, mode = "all", normalized = TRUE, weights = NA
  )
  pagerank_centrality <- igraph::page_rank(
    graph, directed = FALSE, damping = 0.85, weights = NA
  )$vector
  clustering_coefficient <- igraph::transitivity(
    graph, type = "localundirected", isolates = "zero"
  )

  # Explicitly protect CSV output from NA values on isolated vertices.
  closeness_centrality[is.na(closeness_centrality)] <- 0
  clustering_coefficient[is.na(clustering_coefficient)] <- 0

  data.frame(
    node_id = node_ids,
    degree = as.integer(degree_raw),
    degree_centrality = as.numeric(degree_centrality),
    betweenness_centrality = as.numeric(betweenness_centrality),
    closeness_centrality = as.numeric(closeness_centrality),
    pagerank = as.numeric(pagerank_centrality),
    clustering_coefficient = as.numeric(clustering_coefficient),
    stringsAsFactors = FALSE,
    row.names = NULL
  )
}

calculate_structure_summary <- function(graph, metrics) {
  components <- igraph::components(graph)
  largest_component <- igraph::induced_subgraph(
    graph,
    vids = which(components$membership == which.max(components$csize))
  )
  average_path_length <- if (igraph::vcount(largest_component) > 1L) {
    igraph::mean_distance(
      largest_component, directed = FALSE, unconnected = FALSE, weights = NA
    )
  } else {
    0
  }
  network_diameter <- if (igraph::vcount(largest_component) > 1L) {
    igraph::diameter(
      largest_component, directed = FALSE, unconnected = FALSE, weights = NA
    )
  } else {
    0
  }

  data.frame(
    metric = c(
      "nodes", "edges", "density", "connected_components",
      "largest_component_nodes", "largest_component_share",
      "average_degree", "average_local_clustering_coefficient",
      "global_clustering_coefficient", "average_path_length_largest_component",
      "diameter_largest_component", "degree_centralization",
      "betweenness_centralization"
    ),
    value = c(
      igraph::vcount(graph),
      igraph::ecount(graph),
      igraph::edge_density(graph, loops = FALSE),
      components$no,
      max(components$csize),
      max(components$csize) / igraph::vcount(graph),
      mean(metrics$degree),
      mean(metrics$clustering_coefficient),
      igraph::transitivity(graph, type = "global"),
      average_path_length,
      network_diameter,
      igraph::centr_degree(graph, mode = "all", normalized = TRUE)$centralization,
      igraph::centr_betw(graph, directed = FALSE, normalized = TRUE)$centralization
    ),
    stringsAsFactors = FALSE
  )
}

calculate_metric_summaries <- function(metrics) {
  metric_names <- c(
    "degree", "degree_centrality", "betweenness_centrality",
    "closeness_centrality", "pagerank", "clustering_coefficient"
  )
  summaries <- lapply(metric_names, function(metric_name) {
    summary <- metric_summary(metrics[[metric_name]])
    summary$metric <- metric_name
    summary[, c("metric", setdiff(names(summary), "metric"))]
  })
  do.call(rbind, summaries)
}
