# =============================================================================
# E-commerce Customer Churn - Data Cleaning (base R only)
# Usage: Rscript clean_churn_data.R [input.csv] [output_dir]
# Output: churn_clean_with_NA.csv  (validated, missing values kept)
#         churn_clean_imputed.csv  (validated, imputed, plus new features)
# =============================================================================

args    <- commandArgs(trailingOnly = TRUE)
in_file <- if (length(args) >= 1) args[1] else "ecommerce_customer_churn_dataset.csv"
out_dir <- if (length(args) >= 2) args[2] else "cleaned_data"
if (!dir.exists(out_dir)) dir.create(out_dir, recursive = TRUE)

# ---- 1. Load ----------------------------------------------------------------
df <- read.csv(in_file, stringsAsFactors = FALSE,
               na.strings = c("", "NA", "N/A", "NULL"))
cat("Loaded:", nrow(df), "rows,", ncol(df), "columns\n")

cat_cols <- c("Gender", "Country", "City", "Signup_Quarter")
num_cols <- setdiff(names(df), c(cat_cols, "Churned"))

# ---- 2. Text, duplicates, target -------------------------------------------
for (col in cat_cols) df[[col]] <- trimws(df[[col]])

cat("Duplicate rows removed:", sum(duplicated(df)), "\n")
df <- df[!duplicated(df), ]

df <- df[df$Churned %in% c(0, 1), ]          # target must be 0 or 1

# ---- 3. Impossible values -> NA ---------------------------------------------
# One table of allowed ranges: column, minimum, maximum
limits <- data.frame(
  col = c("Age", "Total_Purchases", "Customer_Service_Calls",
          "Cart_Abandonment_Rate", "Discount_Usage_Rate", "Returns_Rate",
          "Email_Open_Rate", "Social_Media_Engagement_Score",
          "Membership_Years", "Login_Frequency", "Session_Duration_Avg",
          "Pages_Per_Session", "Wishlist_Items", "Average_Order_Value",
          "Days_Since_Last_Purchase", "Product_Reviews_Written",
          "Mobile_App_Usage", "Lifetime_Value", "Credit_Balance"),
  lo  = c(18, rep(0, 18)),
  hi  = c(100, Inf, Inf, 100, 100, 100, 100, 100, rep(Inf, 11)),
  stringsAsFactors = FALSE
)

for (i in seq_len(nrow(limits))) {
  col <- limits$col[i]
  bad <- !is.na(df[[col]]) & (df[[col]] < limits$lo[i] | df[[col]] > limits$hi[i])
  df[[col]][bad] <- NA
  if (any(bad)) cat("Out of range ->", sum(bad), "set to NA in", col, "\n")
}

# Counts must be whole numbers
count_cols <- c("Total_Purchases", "Login_Frequency", "Wishlist_Items",
                "Customer_Service_Calls", "Product_Reviews_Written",
                "Payment_Method_Diversity")
for (col in count_cols) df[[col]] <- round(df[[col]])

# ---- 4. Extreme outliers -> cap at Q1 - 3*IQR and Q3 + 3*IQR ----------------
cap_cols <- c("Total_Purchases", "Average_Order_Value", "Lifetime_Value",
              "Days_Since_Last_Purchase", "Wishlist_Items",
              "Customer_Service_Calls", "Product_Reviews_Written")

for (col in cap_cols) {
  q  <- quantile(df[[col]], c(0.25, 0.75), na.rm = TRUE)
  lo <- max(q[1] - 3 * (q[2] - q[1]), 0)
  hi <- q[2] + 3 * (q[2] - q[1])
  n  <- sum(df[[col]] < lo | df[[col]] > hi, na.rm = TRUE)
  df[[col]] <- pmin(pmax(df[[col]], lo), hi)
  cat("Capped", n, "values in", col, "\n")
}

write.csv(df, file.path(out_dir, "churn_clean_with_NA.csv"), row.names = FALSE)

# ---- 5. Missing values -------------------------------------------------------
miss_pct <- colMeans(is.na(df[num_cols])) * 100
cat("\nMissing % per column:\n")
print(round(sort(miss_pct[miss_pct > 0], decreasing = TRUE), 1))

# Flag columns with 5%+ missing (missingness is linked to churn), then impute
for (col in names(miss_pct)[miss_pct >= 5]) {
  df[[paste0(col, "_missing")]] <- as.integer(is.na(df[[col]]))
}
for (col in num_cols) {
  df[[col]][is.na(df[[col]])] <- median(df[[col]], na.rm = TRUE)
}

# ---- 6. New features ---------------------------------------------------------
df$Purchases_Per_Year <- df$Total_Purchases / pmax(df$Membership_Years, 0.1)
df$Inactive_60d       <- as.integer(df$Days_Since_Last_Purchase > 60)
df$Complaint_Rate     <- df$Customer_Service_Calls / pmax(df$Total_Purchases, 1)
df$Engagement_Index   <- as.numeric(scale(df$Login_Frequency)) +
                         as.numeric(scale(df$Session_Duration_Avg)) +
                         as.numeric(scale(df$Pages_Per_Session)) +
                         as.numeric(scale(df$Mobile_App_Usage))

# ---- 7. Types and checks -----------------------------------------------------
for (col in cat_cols) df[[col]] <- factor(df[[col]])
df$Churned <- as.integer(df$Churned)

stopifnot(sum(is.na(df)) == 0,
          all(df$Age >= 18 & df$Age <= 100),
          all(df$Total_Purchases >= 0))

write.csv(df, file.path(out_dir, "churn_clean_imputed.csv"), row.names = FALSE)

# ---- 8. Quick summary --------------------------------------
cat("\nFinal:", nrow(df), "rows,", ncol(df), "columns\n")
cat("\nChurn rate by country:\n")
print(aggregate(Churned ~ Country, data = df, FUN = mean))
cat("\nAverage of key features by churn status:\n")
print(aggregate(cbind(Customer_Service_Calls, Cart_Abandonment_Rate,
                      Days_Since_Last_Purchase, Login_Frequency) ~ Churned,
                data = df, FUN = mean))
cat("\nSaved to:", normalizePath(out_dir), "\n")
