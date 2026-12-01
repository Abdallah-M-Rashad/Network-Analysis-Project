# ==========================================
# Twitch Social Network - Data Profiling
# Network: ENGB
# ==========================================

# 1. Define data paths

data_path <- "data/twitch/ENGB"

features_file <- file.path(
  data_path,
  "musae_ENGB_features.json"
)

edges_file <- file.path(
  data_path,
  "musae_ENGB_edges.csv"
)

target_file <- file.path(
  data_path,
  "musae_ENGB_target.csv"
)

# 2. Check whether files exist

file.exists(features_file)
file.exists(edges_file)
file.exists(target_file)

# 3. Load required package

if (!requireNamespace("jsonlite", quietly = TRUE)) {
  install.packages("jsonlite")
}

library(jsonlite)

# 4. Load the dataset

features_raw <- fromJSON(features_file)

edges_raw <- read.csv(edges_file)

target_raw <- read.csv(target_file)

# 5. Display basic information

class(features_raw)
class(edges_raw)
class(target_raw)

dim(edges_raw)
dim(target_raw)

head(edges_raw)
head(target_raw)

# ==========================================
# 6. Data Quality Checks
# ==========================================

# A. Check missing values

colSums(is.na(target_raw))
colSums(is.na(edges_raw))


# B. Check duplicate IDs

sum(duplicated(target_raw$new_id))
sum(duplicated(target_raw$id))

sum(duplicated(edges_raw))


# C. Inspect data types

str(target_raw)

# D. Inspect JSON structure

length(features_raw)

head(names(features_raw))

head(lengths(features_raw))


# E. Check ID consistency

json_ids <- names(features_raw)

target_ids <- as.character(target_raw$new_id)

edge_ids <- unique(c(
  as.character(edges_raw$from),
  as.character(edges_raw$to)
))

cat("JSON Nodes:", length(json_ids), "\n")

cat("Target Nodes:", length(target_ids), "\n")

cat("Edge Nodes:", length(edge_ids), "\n")

cat(
  "Target IDs missing from JSON:",
  sum(!target_ids %in% json_ids),
  "\n"
)

cat(
  "Edge IDs missing from JSON:",
  sum(!edge_ids %in% json_ids),
  "\n"
)

# ==========================================
# 7. Feature and Target Profiling
# ==========================================

# A. Target distribution

table(target_raw$mature)
prop.table(table(target_raw$mature)) * 100


# B. Partner distribution

table(target_raw$partner)


# C. Numeric attributes summary

summary(target_raw[c("days", "views")])


# D. Number of features per node

feature_counts <- lengths(features_raw)

summary(feature_counts)


# E. Feature index range

all_features <- unlist(features_raw, use.names = FALSE)

cat("Total feature occurrences:", length(all_features), "\n")

cat("Unique feature indices:", length(unique(all_features)), "\n")

cat("Minimum feature index:", min(all_features), "\n")

cat("Maximum feature index:", max(all_features), "\n")


# F. Check duplicated features inside each node

duplicated_features <- sum(
  vapply(
    features_raw,
    function(x) anyDuplicated(x) > 0,
    logical(1)
  )
)

cat("Nodes with duplicated features:", duplicated_features, "\n")


# ==========================================
# 8. Investigate Feature Duplicates
# ==========================================

# A. Find nodes containing duplicated features

duplicate_nodes <- names(features_raw)[
  vapply(
    features_raw,
    function(x) anyDuplicated(x) > 0,
    logical(1)
  )
]

cat("Number of affected nodes:", length(duplicate_nodes), "\n")


# B. Inspect first duplicated nodes

for (node_id in head(duplicate_nodes, 5)) {
  
  node_features <- features_raw[[node_id]]
  
  cat("\nNode ID:", node_id, "\n")
  
  cat("Original feature count:", length(node_features), "\n")
  
  cat("Unique feature count:", length(unique(node_features)), "\n")
  
  cat("Duplicated values:\n")
  
  print(unique(
    node_features[duplicated(node_features)]
  ))
}


# C. Count total duplicated occurrences

total_duplicate_occurrences <- sum(
  lengths(features_raw) -
    lengths(lapply(features_raw, unique))
)

cat(
  "\nTotal duplicated feature occurrences:",
  total_duplicate_occurrences,
  "\n"
)

# ==========================================
# 9. Feature Space Validation
# ==========================================

# Remove duplicated indices within each node
features_clean <- lapply(features_raw, unique)

# Get all unique feature indices
unique_features <- sort(unique(
  unlist(features_clean, use.names = FALSE)
))

# Generate expected feature indices
expected_features <- as.character(0:3169)

# Check missing feature indices
missing_features <- setdiff(
  expected_features,
  as.character(unique_features)
)

# Display results
cat("Expected feature columns:", length(expected_features), "\n")

cat("Observed feature columns:", length(unique_features), "\n")

cat("Unused feature indices:", length(missing_features), "\n")

cat("Cleaned feature occurrences:",
    sum(lengths(features_clean)), "\n")


# ==========================================
# 10. Target Attributes Validation
# ==========================================

# Check data types
str(target_raw)

# Check unique values in categorical columns
unique(target_raw$mature)
unique(target_raw$partner)

# Check numeric summaries
summary(target_raw[c("days", "views")])

# Check target distribution
table(target_raw$mature)



# ==========================================
# 11. Prepare Before SNA Attributes
# ==========================================

# Select non-network attributes
before_sna_raw <- target_raw[, c(
  "new_id",
  "days",
  "views",
  "partner",
  "mature"
)]

# Convert boolean strings to binary values
before_sna_raw$partner <- ifelse(
  before_sna_raw$partner == "True", 1, 0
)

before_sna_raw$mature <- ifelse(
  before_sna_raw$mature == "True", 1, 0
)

# Inspect the prepared data
str(before_sna_raw)

head(before_sna_raw)

# Check class distribution
table(before_sna_raw$mature)


# ==========================================
# 12. Build Binary Feature Matrix
# ==========================================

# Create empty matrix
feature_matrix <- matrix(
  0,
  nrow = length(features_clean),
  ncol = 3170
)

# Assign node IDs as row names
rownames(feature_matrix) <- names(features_clean)

# Assign feature names as column names
colnames(feature_matrix) <- paste0(
  "feature_",
  0:3169
)

# Fill the matrix
for (i in seq_along(features_clean)) {
  
  feature_indices <- features_clean[[i]]
  
  feature_matrix[i, feature_indices + 1] <- 1
  
}

# Convert matrix to data frame
feature_matrix <- as.data.frame(feature_matrix)

# Inspect the result
dim(feature_matrix)
head(feature_matrix[, 1:10])

# ==========================================
# 13. Feature Matrix Validation
# ==========================================

# Check matrix values
unique_values <- unique(
  unlist(feature_matrix, use.names = FALSE)
)

cat("Unique values:",
    paste(unique_values, collapse = ", "), "\n")


# Check number of active features per node
active_features <- rowSums(feature_matrix)

expected_counts <- lengths(features_clean)

cat("Feature counts match:",
    all(active_features == expected_counts), "\n")


# Check node IDs
cat("Same node IDs:",
    setequal(
      rownames(feature_matrix),
      names(features_clean)
    ), "\n")


# Display feature count summary
summary(active_features)


# ==========================================
# 14. Merge Before SNA Datasets
# ==========================================

# Add Node IDs as a regular column
feature_matrix$node_id <- rownames(feature_matrix)

# Convert node IDs to character
feature_matrix$node_id <- as.character(
  feature_matrix$node_id
)

before_sna_raw$new_id <- as.character(
  before_sna_raw$new_id
)

# Merge features with target attributes
before_sna_dataset <- merge(
  feature_matrix,
  before_sna_raw,
  by.x = "node_id",
  by.y = "new_id",
  all = TRUE,
  sort = FALSE
)

# Inspect merged dataset
dim(before_sna_dataset)

head(before_sna_dataset[, c(
  "node_id",
  "days",
  "views",
  "partner",
  "mature"
)])

# ==========================================
# 15. Merged Dataset Validation
# ==========================================

# Check dimensions
cat("Rows:", nrow(before_sna_dataset), "\n")
cat("Columns:", ncol(before_sna_dataset), "\n")


# Check duplicate node IDs
cat("Duplicate Node IDs:",
    sum(duplicated(before_sna_dataset$node_id)), "\n")


# Check missing values
cat("Total Missing Values:",
    sum(is.na(before_sna_dataset)), "\n")


# Check whether all nodes were preserved
cat("All nodes preserved:",
    nrow(before_sna_dataset) == length(features_clean), "\n")


# Check feature values
feature_columns <- paste0("feature_", 0:3169)

cat("All feature values are binary:",
    all(
      as.matrix(before_sna_dataset[, feature_columns]) %in% c(0, 1)
    ), "\n")


# ==========================================
# 16. Separate Features and Target
# ==========================================

# Create input feature matrix
before_sna_features <- before_sna_dataset[, c(
  feature_columns,
  "days",
  "views",
  "partner"
)]

# Create target variable
before_sna_target <- factor(
  before_sna_dataset$mature,
  levels = c(0, 1),
  labels = c("False", "True")
)

# Keep node IDs separately
before_sna_ids <- before_sna_dataset$node_id


# Inspect dimensions
cat("X dimensions:",
    dim(before_sna_features), "\n")

cat("Y length:",
    length(before_sna_target), "\n")


# Inspect target distribution
table(before_sna_target)

# Check data types
str(before_sna_features[, c(
  "days",
  "views",
  "partner"
)])

str(before_sna_target)

# ==========================================
# 17. Final X and Y Validation
# ==========================================

# Check dimensions
cat("X rows:", nrow(before_sna_features), "\n")
cat("X columns:", ncol(before_sna_features), "\n")
cat("Y rows:", length(before_sna_target), "\n")


# Check that target is not inside X
cat("Target excluded from X:",
    !"mature" %in% colnames(before_sna_features), "\n")


# Check that identifiers are not inside X
cat("Node ID excluded from X:",
    !"node_id" %in% colnames(before_sna_features), "\n")


# Check missing values
cat("Missing values in X:",
    sum(is.na(before_sna_features)), "\n")


# Check numeric features
cat("All X columns are numeric:",
    all(vapply(before_sna_features, is.numeric, logical(1))), "\n")


# Check row alignment
cat("IDs aligned:",
    identical(
      as.character(before_sna_ids),
      as.character(before_sna_dataset$node_id)
    ), "\n")

# ==========================================
# 18. Save Before SNA Deliverables
# ==========================================

# Create processed directory
processed_dir <- file.path(
  "data", "twitch", "ENGB", "processed"
)

dir.create(
  processed_dir,
  recursive = TRUE,
  showWarnings = FALSE
)


# Save complete cleaned dataset
write.csv(
  before_sna_dataset,
  file.path(processed_dir, "before_sna_cleaned.csv"),
  row.names = FALSE
)


# Save input features (X)
write.csv(
  before_sna_features,
  file.path(processed_dir, "before_sna_features.csv"),
  row.names = FALSE
)


# Save target (Y) with Node IDs
target_output <- data.frame(
  node_id = before_sna_ids,
  mature = before_sna_target
)

write.csv(
  target_output,
  file.path(processed_dir, "before_sna_target.csv"),
  row.names = FALSE
)


# Confirm saved files
list.files(processed_dir)

# ==========================================
# 19. Final Saved Files Validation
# ==========================================

# Read saved files
saved_cleaned <- read.csv(
  file.path(processed_dir, "before_sna_cleaned.csv")
)

saved_features <- read.csv(
  file.path(processed_dir, "before_sna_features.csv")
)

saved_target <- read.csv(
  file.path(processed_dir, "before_sna_target.csv")
)


# Check dimensions
cat("Cleaned Dataset:",
    dim(saved_cleaned), "\n")

cat("Features Matrix:",
    dim(saved_features), "\n")

cat("Target Dataset:",
    dim(saved_target), "\n")


# Check missing values
cat("Missing values in cleaned:",
    sum(is.na(saved_cleaned)), "\n")

cat("Missing values in features:",
    sum(is.na(saved_features)), "\n")

cat("Missing values in target:",
    sum(is.na(saved_target)), "\n")


# Check ID alignment
cat("Target IDs aligned:",
    identical(
      as.character(saved_cleaned$node_id),
      as.character(saved_target$node_id)
    ), "\n")


# Check X and Y consistency
cat("Features match cleaned dataset:",
    isTRUE(all.equal(
      saved_features,
      saved_cleaned[, colnames(saved_features)]
    )), "\n")

cat("Target matches cleaned dataset:",
    identical(
      as.character(saved_cleaned$mature),
      as.character(saved_target$mature)
    ), "\n")

# ==========================================
# 20. Target Consistency Validation
# ==========================================

# Convert saved target labels to binary
saved_target_binary <- ifelse(
  saved_target$mature == "True",
  1,
  0
)

# Compare with cleaned dataset
cat(
  "Target values match:",
  identical(
    as.integer(saved_cleaned$mature),
    as.integer(saved_target_binary)
  ),
  "\n"
)

# Check target distributions
cat("\nCleaned Target:\n")
table(saved_cleaned$mature)

cat("\nSaved Target:\n")
table(saved_target$mature)

# ==========================================
# 21. Majority Class Baseline
# ==========================================

set.seed(42)

# Get class labels
labels <- as.character(before_sna_target)

# Stratified 80/20 split
train_indices <- unlist(
  lapply(unique(labels), function(class_name) {
    
    class_indices <- which(labels == class_name)
    
    sample(
      class_indices,
      size = floor(0.8 * length(class_indices))
    )
  })
)

test_indices <- setdiff(
  seq_along(labels),
  train_indices
)

# Split target
y_train <- before_sna_target[train_indices]
y_test <- before_sna_target[test_indices]

# Identify majority class using training data only
majority_class <- names(
  which.max(table(y_train))
)

# Predict majority class for all test samples
baseline_predictions <- factor(
  rep(majority_class, length(y_test)),
  levels = levels(before_sna_target)
)

# Calculate accuracy
baseline_accuracy <- mean(
  baseline_predictions == y_test
)

# Display results
cat("Training samples:", length(y_train), "\n")
cat("Testing samples:", length(y_test), "\n")

cat("Majority class:", majority_class, "\n")

cat("Baseline Accuracy:",
    round(baseline_accuracy * 100, 2), "%\n")

# Confusion matrix
table(
  Actual = y_test,
  Predicted = baseline_predictions
)