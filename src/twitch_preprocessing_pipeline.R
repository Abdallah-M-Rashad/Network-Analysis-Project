
# ============================================================
# Twitch Social Networks
# Reusable Data Preprocessing Pipeline
# Supports: DE, ENGB, ES, FR, PTBR, RU
# ============================================================


# ------------------------------------------------------------
# 1. Global Configuration
# ------------------------------------------------------------

TWITCH_LANGUAGES <- c(
  "DE", "ENGB", "ES", "FR", "PTBR", "RU"
)

# Keep the same feature space used in the original ENGB work.
EXPECTED_FEATURE_IDS <- 0:3169


# ------------------------------------------------------------
# 2. Main Pipeline Function
# ------------------------------------------------------------

run_pipeline <- function(language) {
  
  # ==========================================================
  # STEP 1: Validate Language and Define Paths
  # ==========================================================
  
  if (!language %in% TWITCH_LANGUAGES) {
    stop(
      paste(
        "Unsupported language:", language,
        "\nAvailable languages:",
        paste(TWITCH_LANGUAGES, collapse = ", ")
      )
    )
  }
  
  cat("\n============================================\n")
  cat("Starting Pipeline for:", language, "\n")
  cat("============================================\n")
  
  data_dir <- file.path("data", "twitch", language)
  
  # Features JSON file
  features_file <- file.path(
    data_dir,
    paste0("musae_", language, "_features.json")
  )
  
  # Edges CSV file
  edges_file <- file.path(
    data_dir,
    paste0("musae_", language, "_edges.csv")
  )
  
  # Target CSV file
  target_file <- file.path(
    data_dir,
    paste0("musae_", language, "_target.csv")
  )
  
  # ==========================================================
  # STEP 2: Check Files
  # ==========================================================
  
  required_files <- c(
    features_file,
    edges_file,
    target_file
  )
  
  if (!all(file.exists(required_files))) {
    stop(
      paste(
        "Missing input files for", language,
        "\nCheck:", data_dir
      )
    )
  }
  
  # ==========================================================
  # STEP 3: Load Required Package
  # ==========================================================
  
  if (!requireNamespace("jsonlite", quietly = TRUE)) {
    install.packages("jsonlite")
  }
  
  # ==========================================================
  # STEP 4: Load Raw Dataset
  # ==========================================================
  
  features_raw <- jsonlite::fromJSON(
    features_file,
    simplifyVector = FALSE
  )
  
  edges_raw <- read.csv(
    edges_file,
    stringsAsFactors = FALSE
  )
  
  target_raw <- read.csv(
    target_file,
    stringsAsFactors = FALSE
  )
  
  if (!is.list(features_raw) || is.null(names(features_raw))) {
    stop("Invalid JSON features structure.")
  }
  
  if (!all(c("from", "to") %in% colnames(edges_raw))) {
    stop("Edges file must contain 'from' and 'to' columns.")
  }
  
  required_target_columns <- c(
    "new_id", "days", "views", "partner", "mature"
  )
  
  if (!all(required_target_columns %in% colnames(target_raw))) {
    stop("Target file is missing required columns.")
  }
  
  cat("\nRaw Data Loaded Successfully\n")
  
  cat("JSON Nodes:", length(features_raw), "\n")
  cat("Edges:", nrow(edges_raw), "\n")
  cat("Target Rows:", nrow(target_raw), "\n")
  
  
  # ==========================================================
  # STEP 5: Data Quality Checks
  # ==========================================================
  
  json_ids <- names(features_raw)
  
  target_ids <- as.character(target_raw$new_id)
  
  edge_ids <- unique(c(
    as.character(edges_raw$from),
    as.character(edges_raw$to)
  ))
  
  # Check duplicate IDs
  
  if (anyDuplicated(json_ids) > 0) {
    stop("Duplicate node IDs found in JSON.")
  }
  
  if (anyDuplicated(target_ids) > 0) {
    stop("Duplicate new_id values found in target.")
  }
  
  # Check missing values
  
  target_missing <- sum(is.na(target_raw))
  edges_missing <- sum(is.na(edges_raw))
  
  feature_missing <- sum(
    vapply(
      features_raw,
      function(x) any(is.na(x)),
      logical(1)
    )
  )
  
  cat("\nMissing Values:\n")
  cat("Target:", target_missing, "\n")
  cat("Edges:", edges_missing, "\n")
  cat("JSON nodes containing missing values:",
      feature_missing, "\n")
  
  # Do not silently remove or impute unknown missing values.
  # Stop so that a suitable strategy can be selected.
  
  if (target_missing > 0 ||
      edges_missing > 0 ||
      feature_missing > 0) {
    stop(
      paste(
        "Missing values detected in", language,
        "- review them before preprocessing."
      )
    )
  }
  
  # Check ID consistency
  
  target_missing_ids <- sum(!target_ids %in% json_ids)
  edge_missing_ids <- sum(!edge_ids %in% json_ids)
  
  cat("\nID Consistency:\n")
  cat("Target IDs missing from JSON:",
      target_missing_ids, "\n")
  cat("Edge IDs missing from JSON:",
      edge_missing_ids, "\n")
  
  if (target_missing_ids > 0 || edge_missing_ids > 0) {
    stop("ID inconsistency detected.")
  }
  
  if (!setequal(json_ids, target_ids)) {
    stop("JSON and target do not contain the same node IDs.")
  }
  
  
  # ==========================================================
  # STEP 6: Target and Attribute Profiling
  # ==========================================================
  
  cat("\nTarget Distribution:\n")
  print(table(target_raw$mature))
  
  cat("\nPartner Distribution:\n")
  print(table(target_raw$partner))
  
  cat("\nNumeric Attributes Summary:\n")
  print(summary(target_raw[c("days", "views")]))
  
  # Validate boolean-like columns
  
  valid_boolean_values <- c("True", "False")
  
  mature_values <- unique(as.character(target_raw$mature))
  partner_values <- unique(as.character(target_raw$partner))
  
  if (!all(mature_values %in% valid_boolean_values)) {
    stop("Unexpected values found in mature column.")
  }
  
  if (!all(partner_values %in% valid_boolean_values)) {
    stop("Unexpected values found in partner column.")
  }
  
  # Validate numeric columns
  
  if (!is.numeric(target_raw$days) ||
      !is.numeric(target_raw$views)) {
    stop("days and views must be numeric.")
  }
  
  
  # ==========================================================
  # STEP 7: Feature Profiling
  # ==========================================================
  
  feature_counts <- lengths(features_raw)
  
  all_features <- unlist(
    features_raw,
    use.names = FALSE
  )
  
  if (length(all_features) == 0) {
    stop("No feature indices found.")
  }
  
  all_features_numeric <- suppressWarnings(
    as.numeric(all_features)
  )
  
  if (any(is.na(all_features_numeric)) ||
      any(!is.finite(all_features_numeric)) ||
      any(all_features_numeric != floor(all_features_numeric))) {
    stop("Invalid feature indices found.")
  }
  
  if (any(all_features_numeric < 0)) {
    stop("Negative feature indices found.")
  }
  
  cat("\nFeature Profiling:\n")
  cat("Total feature occurrences:",
      length(all_features_numeric), "\n")
  cat("Observed unique features:",
      length(unique(all_features_numeric)), "\n")
  cat("Minimum feature index:",
      min(all_features_numeric), "\n")
  cat("Maximum feature index:",
      max(all_features_numeric), "\n")
  
  cat("\nFeatures per Node:\n")
  print(summary(feature_counts))
  
  
  # ==========================================================
  # STEP 8: Investigate and Remove Duplicate Features
  # ==========================================================
  
  duplicate_nodes <- names(features_raw)[
    vapply(
      features_raw,
      function(x) anyDuplicated(x) > 0,
      logical(1)
    )
  ]
  
  total_duplicate_occurrences <- sum(
    lengths(features_raw) -
      lengths(lapply(features_raw, unique))
  )
  
  cat("\nDuplicate Feature Check:\n")
  cat("Affected nodes:", length(duplicate_nodes), "\n")
  cat("Duplicate occurrences:",
      total_duplicate_occurrences, "\n")
  
  # Remove duplicate indices within each node.
  # The feature matrix represents binary presence/absence.
  
  features_clean <- lapply(features_raw, unique)
  
  
  # ==========================================================
  # STEP 9: Feature Space Validation
  # ==========================================================
  
  unique_features <- sort(unique(
    as.numeric(unlist(features_clean, use.names = FALSE))
  ))
  
  missing_features <- setdiff(
    EXPECTED_FEATURE_IDS,
    unique_features
  )
  
  unexpected_features <- setdiff(
    unique_features,
    EXPECTED_FEATURE_IDS
  )
  
  cat("\nFeature Space Validation:\n")
  cat("Expected feature columns:",
      length(EXPECTED_FEATURE_IDS), "\n")
  cat("Observed feature columns:",
      length(unique_features), "\n")
  cat("Unused feature indices:",
      length(missing_features), "\n")
  cat("Unexpected feature indices:",
      length(unexpected_features), "\n")
  cat("Cleaned feature occurrences:",
      sum(lengths(features_clean)), "\n")
  
  if (length(unexpected_features) > 0) {
    stop(
      paste(
        "Feature indices outside expected range found in",
        language
      )
    )
  }
  
  
  # ==========================================================
  # STEP 10: Prepare Before SNA Attributes
  # ==========================================================
  
  before_sna_raw <- target_raw[, c(
    "new_id",
    "days",
    "views",
    "partner",
    "mature"
  )]
  
  before_sna_raw$new_id <- as.character(
    before_sna_raw$new_id
  )
  
  before_sna_raw$partner <- ifelse(
    before_sna_raw$partner == "True",
    1,
    0
  )
  
  before_sna_raw$mature <- ifelse(
    before_sna_raw$mature == "True",
    1,
    0
  )
  
  
  # ==========================================================
  # STEP 11: Build Binary Feature Matrix
  # ==========================================================
  
  feature_matrix <- matrix(
    0,
    nrow = length(features_clean),
    ncol = length(EXPECTED_FEATURE_IDS)
  )
  
  rownames(feature_matrix) <- names(features_clean)
  
  colnames(feature_matrix) <- paste0(
    "feature_",
    EXPECTED_FEATURE_IDS
  )
  
  for (i in seq_along(features_clean)) {
    
    feature_indices <- as.integer(
      unlist(features_clean[[i]], use.names = FALSE)
    )
    
    feature_matrix[i, feature_indices + 1] <- 1
  }
  
  feature_matrix <- as.data.frame(
    feature_matrix,
    check.names = FALSE
  )
  
  
  # ==========================================================
  # STEP 12: Feature Matrix Validation
  # ==========================================================
  
  unique_values <- unique(
    unlist(feature_matrix, use.names = FALSE)
  )
  
  active_features <- rowSums(feature_matrix)
  
  expected_counts <- lengths(features_clean)
  
  if (!all(unique_values %in% c(0, 1))) {
    stop("Feature matrix contains non-binary values.")
  }
  
  if (!all(active_features == expected_counts)) {
    stop("Feature counts do not match after matrix creation.")
  }
  
  cat("\nFeature Matrix:\n")
  cat("Dimensions:", nrow(feature_matrix),
      "x", ncol(feature_matrix), "\n")
  cat("Binary values validated: TRUE\n")
  cat("Feature counts match: TRUE\n")
  
  
  # ==========================================================
  # STEP 13: Merge Features and Target Attributes
  # ==========================================================
  
  # Match target rows to JSON node order.
  # This preserves the original JSON node order.
  
  target_order <- match(
    rownames(feature_matrix),
    before_sna_raw$new_id
  )
  
  if (any(is.na(target_order))) {
    stop("Some JSON nodes could not be matched to target.")
  }
  
  target_aligned <- before_sna_raw[
    target_order,
    ,
    drop = FALSE
  ]
  
  before_sna_dataset <- data.frame(
    node_id = rownames(feature_matrix),
    feature_matrix,
    days = target_aligned$days,
    views = target_aligned$views,
    partner = target_aligned$partner,
    mature = target_aligned$mature,
    check.names = FALSE
  )
  
  
  # ==========================================================
  # STEP 14: Merged Dataset Validation
  # ==========================================================
  
  feature_columns <- paste0(
    "feature_",
    EXPECTED_FEATURE_IDS
  )
  
  if (anyDuplicated(before_sna_dataset$node_id) > 0) {
    stop("Duplicate node IDs found after merging.")
  }
  
  if (any(is.na(before_sna_dataset))) {
    stop("Missing values found after merging.")
  }
  
  if (nrow(before_sna_dataset) != length(features_clean)) {
    stop("Not all nodes were preserved.")
  }
  
  if (!all(
    as.matrix(before_sna_dataset[, feature_columns]) %in% c(0, 1)
  )) {
    stop("Merged feature values are not binary.")
  }
  
  cat("\nMerged Dataset:\n")
  cat("Rows:", nrow(before_sna_dataset), "\n")
  cat("Columns:", ncol(before_sna_dataset), "\n")
  cat("Missing values:", sum(is.na(before_sna_dataset)), "\n")
  cat("All nodes preserved: TRUE\n")
  
  
  # ==========================================================
  # STEP 15: Separate X and Y
  # ==========================================================
  
  before_sna_features <- before_sna_dataset[, c(
    feature_columns,
    "days",
    "views",
    "partner"
  )]
  
  before_sna_target <- factor(
    before_sna_dataset$mature,
    levels = c(0, 1),
    labels = c("False", "True")
  )
  
  before_sna_ids <- before_sna_dataset$node_id
  
  if (anyNA(before_sna_target)) {
    stop("Invalid target values found.")
  }
  
  if (!all(vapply(
    before_sna_features,
    is.numeric,
    logical(1)
  ))) {
    stop("Not all input features are numeric.")
  }
  
  if (nrow(before_sna_features) != length(before_sna_target)) {
    stop("X and Y dimensions are not aligned.")
  }
  
  cat("\nBefore SNA X Dimensions:",
      nrow(before_sna_features),
      "x",
      ncol(before_sna_features), "\n")
  
  cat("Before SNA Y Length:",
      length(before_sna_target), "\n")
  
  
  # ==========================================================
  # STEP 16: Save Deliverables
  # ==========================================================
  
  processed_dir <- file.path(
    data_dir,
    "processed"
  )
  
  dir.create(
    processed_dir,
    recursive = TRUE,
    showWarnings = FALSE
  )
  
  write.csv(
    before_sna_dataset,
    file.path(processed_dir, "before_sna_cleaned.csv"),
    row.names = FALSE
  )
  
  write.csv(
    before_sna_features,
    file.path(processed_dir, "before_sna_features.csv"),
    row.names = FALSE
  )
  
  target_output <- data.frame(
    node_id = before_sna_ids,
    mature = before_sna_target
  )
  
  write.csv(
    target_output,
    file.path(processed_dir, "before_sna_target.csv"),
    row.names = FALSE
  )
  
  
  # ==========================================================
  # STEP 17: Validate Saved Files
  # ==========================================================
  
  saved_cleaned <- read.csv(
    file.path(processed_dir, "before_sna_cleaned.csv")
  )
  
  saved_features <- read.csv(
    file.path(processed_dir, "before_sna_features.csv")
  )
  
  saved_target <- read.csv(
    file.path(processed_dir, "before_sna_target.csv"),
    stringsAsFactors = FALSE
  )
  
  if (nrow(saved_cleaned) != nrow(before_sna_dataset)) {
    stop("Saved cleaned dataset row count mismatch.")
  }
  
  if (nrow(saved_features) != nrow(before_sna_features)) {
    stop("Saved feature matrix row count mismatch.")
  }
  
  if (!identical(
    as.character(saved_cleaned$node_id),
    as.character(saved_target$node_id)
  )) {
    stop("Saved target IDs are not aligned.")
  }
  
  saved_target_binary <- ifelse(
    saved_target$mature == "True",
    1,
    0
  )
  
  if (!identical(
    as.integer(saved_cleaned$mature),
    as.integer(saved_target_binary)
  )) {
    stop("Saved target values do not match cleaned dataset.")
  }
  
  cat("\nSaved Files Validation: PASSED\n")
  
  
  # ==========================================================
  # STEP 18: Majority Class Baseline
  # ==========================================================
  
  set.seed(42)
  
  labels <- as.character(before_sna_target)
  
  train_indices <- unlist(
    lapply(unique(labels), function(class_name) {
      
      class_indices <- which(labels == class_name)
      
      sample(
        class_indices,
        size = floor(0.8 * length(class_indices))
      )
    }),
    use.names = FALSE
  )
  
  test_indices <- setdiff(
    seq_along(labels),
    train_indices
  )
  
  y_train <- before_sna_target[train_indices]
  y_test <- before_sna_target[test_indices]
  
  majority_class <- names(
    which.max(table(y_train))
  )
  
  baseline_predictions <- factor(
    rep(majority_class, length(y_test)),
    levels = levels(before_sna_target)
  )
  
  baseline_accuracy <- mean(
    baseline_predictions == y_test
  )
  
  baseline_confusion <- table(
    Actual = y_test,
    Predicted = baseline_predictions
  )
  
  cat("\nMajority Class Baseline:\n")
  cat("Training samples:", length(y_train), "\n")
  cat("Testing samples:", length(y_test), "\n")
  cat("Majority class:", majority_class, "\n")
  cat(
    "Baseline Accuracy:",
    round(baseline_accuracy * 100, 2),
    "%\n"
  )
  
  print(baseline_confusion)
  
  
  # ==========================================================
  # STEP 19: Save Baseline Results
  # ==========================================================
  
  baseline_summary <- data.frame(
    language = language,
    training_samples = length(y_train),
    testing_samples = length(y_test),
    majority_class = majority_class,
    accuracy = baseline_accuracy
  )
  
  write.csv(
    baseline_summary,
    file.path(processed_dir, "baseline_summary.csv"),
    row.names = FALSE
  )
  
  write.csv(
    as.data.frame.matrix(baseline_confusion),
    file.path(processed_dir, "baseline_confusion_matrix.csv")
  )
  
  
  # ==========================================================
  # STEP 20: Final Summary
  # ==========================================================
  
  cat("\n============================================\n")
  cat("Pipeline Completed Successfully:", language, "\n")
  cat("Output Directory:", processed_dir, "\n")
  cat("Baseline Accuracy:",
      round(baseline_accuracy * 100, 2), "%\n")
  cat("============================================\n")
  
  # Return useful objects for further analysis
  
  invisible(list(
    language = language,
    cleaned = before_sna_dataset,
    features = before_sna_features,
    target = before_sna_target,
    ids = before_sna_ids,
    baseline_accuracy = baseline_accuracy,
    baseline_confusion = baseline_confusion,
    output_directory = processed_dir
  ))
}


# ------------------------------------------------------------
# 3. Run All Languages
# ------------------------------------------------------------


run_all_languages <- function(
    languages = TWITCH_LANGUAGES
) {
  
  results <- setNames(
    vector("list", length(languages)),
    languages
  )
  
  for (language in languages) {
    
    results[[language]] <- tryCatch({
      
      output <- run_pipeline(language)
      
      list(
        baseline_accuracy = output$baseline_accuracy,
        output_directory = output$output_directory
      )
      
    }, error = function(e) {
      
      cat(
        "\nPipeline failed for",
        language,
        ":\n",
        conditionMessage(e),
        "\n"
      )
      
      NULL
    })
  }
  
  summary_table <- data.frame(
    language = languages,
    
    status = vapply(
      languages,
      function(x) {
        if (is.null(results[[x]])) {
          "Failed"
        } else {
          "Success"
        }
      },
      character(1)
    ),
    
    baseline_accuracy = vapply(
      languages,
      function(x) {
        if (is.null(results[[x]])) {
          NA_real_
        } else {
          results[[x]]$baseline_accuracy
        }
      },
      numeric(1)
    )
  )
  
  cat("\n========== EXECUTION SUMMARY ==========\n")
  print(summary_table)
  
  write.csv(
    summary_table,
    file.path(
      "data", "twitch",
      "all_languages_summary.csv"
    ),
    row.names = FALSE
  )
  
  invisible(list(
    results = results,
    summary = summary_table
  ))
}
