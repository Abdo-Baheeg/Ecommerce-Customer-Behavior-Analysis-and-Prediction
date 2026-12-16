
# ============================================================
# E-COMMERCE CUSTOMER CHURN - EXPLORATORY DATA ANALYSIS (EDA)
# ============================================================

# 1. LOAD REQUIRED LIBRARIES
# ============================================================

# Run these installation commands only once if needed:
# install.packages("ggplot2")
# install.packages("dplyr")
# install.packages("corrplot")

library(ggplot2)
library(dplyr)
library(corrplot)


# 2. IMPORT CLEANED DATASET
# ============================================================

data <- read.csv(
  "D:/Fall ++26/Big Data/Ecommerce-Customer-Behavior-Analysis-and-Prediction/cleaned_data/churn_clean_imputed.csv"
)

# Create a folder for EDA results
output_dir <- "D:/Fall ++26/Big Data/Ecommerce-Customer-Behavior-Analysis-and-Prediction/EDA_Results"

dir.create(output_dir, showWarnings = FALSE, recursive = TRUE)


# 3. UNDERSTANDING THE DATASET
# ============================================================

# Dataset dimensions
cat("Number of rows and columns:\n")
print(dim(data))

# Column names
cat("\nColumn names:\n")
print(names(data))

# Dataset structure
cat("\nDataset structure:\n")
str(data)

# First six observations
cat("\nFirst six rows:\n")
print(head(data))

# Summary statistics
cat("\nSummary statistics:\n")
print(summary(data))

# Check missing values
cat("\nMissing values per column:\n")
print(colSums(is.na(data)))


# 4. PREPARE VARIABLES FOR EDA
# ============================================================

# Convert churn status into readable categories
data$Churned <- factor(
  data$Churned,
  levels = c(0, 1),
  labels = c("Not Churned", "Churned")
)

# Main numerical variables
numeric_vars <- c(
  "Age",
  "Membership_Years",
  "Login_Frequency",
  "Session_Duration_Avg",
  "Pages_Per_Session",
  "Cart_Abandonment_Rate",
  "Wishlist_Items",
  "Total_Purchases",
  "Average_Order_Value",
  "Days_Since_Last_Purchase",
  "Discount_Usage_Rate",
  "Returns_Rate",
  "Email_Open_Rate",
  "Customer_Service_Calls",
  "Product_Reviews_Written",
  "Social_Media_Engagement_Score",
  "Mobile_App_Usage",
  "Payment_Method_Diversity",
  "Lifetime_Value",
  "Credit_Balance",
  "Purchases_Per_Year",
  "Complaint_Rate",
  "Engagement_Index"
)


# 5. UNIVARIATE ANALYSIS
# ============================================================

# A. Customer churn distribution

churn_counts <- data %>%
  count(Churned) %>%
  mutate(Percentage = n / sum(n) * 100)

print(churn_counts)

p1 <- ggplot(churn_counts,
             aes(x = Churned, y = Percentage, fill = Churned)) +
  geom_col() +
  geom_text(aes(label = paste0(round(Percentage, 1), "%")),
            vjust = -0.5) +
  labs(
    title = "Customer Churn Distribution",
    x = "Customer Status",
    y = "Percentage (%)"
  ) +
  theme_minimal() +
  theme(legend.position = "none")

print(p1)

ggsave(file.path(output_dir, "01_Churn_Distribution.png"),
       p1, width = 8, height = 5)


# B. Customer age distribution

p2 <- ggplot(data, aes(x = Age)) +
  geom_histogram(bins = 30, fill = "steelblue",
                 color = "white") +
  labs(
    title = "Distribution of Customer Age",
    x = "Age",
    y = "Number of Customers"
  ) +
  theme_minimal()

print(p2)

ggsave(file.path(output_dir, "02_Age_Distribution.png"),
       p2, width = 8, height = 5)


# C. Membership duration distribution

p3 <- ggplot(data, aes(x = Membership_Years)) +
  geom_histogram(bins = 30, fill = "darkseagreen",
                 color = "white") +
  labs(
    title = "Distribution of Membership Duration",
    x = "Membership Years",
    y = "Number of Customers"
  ) +
  theme_minimal()

print(p3)

ggsave(file.path(output_dir, "03_Membership_Distribution.png"),
       p3, width = 8, height = 5)


# D. Average order value distribution

p4 <- ggplot(data, aes(x = Average_Order_Value)) +
  geom_histogram(bins = 30, fill = "orange",
                 color = "white") +
  labs(
    title = "Distribution of Average Order Value",
    x = "Average Order Value",
    y = "Number of Customers"
  ) +
  theme_minimal()

print(p4)

ggsave(file.path(output_dir, "04_Order_Value_Distribution.png"),
       p4, width = 8, height = 5)


# E. Gender distribution

gender_counts <- data %>%
  count(Gender)

p5 <- ggplot(gender_counts,
             aes(x = Gender, y = n, fill = Gender)) +
  geom_col() +
  labs(
    title = "Customer Distribution by Gender",
    x = "Gender",
    y = "Number of Customers"
  ) +
  theme_minimal()

print(p5)

ggsave(file.path(output_dir, "05_Gender_Distribution.png"),
       p5, width = 8, height = 5)


# 6. BIVARIATE ANALYSIS
# ============================================================

# A. Login frequency vs churn

p6 <- ggplot(data,
             aes(x = Churned,
                 y = Login_Frequency,
                 fill = Churned)) +
  geom_boxplot() +
  labs(
    title = "Login Frequency vs Customer Churn",
    x = "Customer Status",
    y = "Login Frequency"
  ) +
  theme_minimal()

print(p6)

ggsave(file.path(output_dir, "06_Login_vs_Churn.png"),
       p6, width = 8, height = 5)


# B. Average order value vs churn

p7 <- ggplot(data,
             aes(x = Churned,
                 y = Average_Order_Value,
                 fill = Churned)) +
  geom_boxplot() +
  labs(
    title = "Average Order Value vs Customer Churn",
    x = "Customer Status",
    y = "Average Order Value"
  ) +
  theme_minimal()

print(p7)

ggsave(file.path(output_dir, "07_Order_Value_vs_Churn.png"),
       p7, width = 8, height = 5)


# C. Cart abandonment vs churn

p8 <- ggplot(data,
             aes(x = Churned,
                 y = Cart_Abandonment_Rate,
                 fill = Churned)) +
  geom_boxplot() +
  labs(
    title = "Cart Abandonment Rate vs Customer Churn",
    x = "Customer Status",
    y = "Cart Abandonment Rate"
  ) +
  theme_minimal()

print(p8)

ggsave(file.path(output_dir, "08_Cart_Abandonment_vs_Churn.png"),
       p8, width = 8, height = 5)


# D. Customer service calls vs churn

p9 <- ggplot(data,
             aes(x = Churned,
                 y = Customer_Service_Calls,
                 fill = Churned)) +
  geom_boxplot() +
  labs(
    title = "Customer Service Calls vs Customer Churn",
    x = "Customer Status",
    y = "Number of Service Calls"
  ) +
  theme_minimal()

print(p9)

ggsave(file.path(output_dir, "09_Service_Calls_vs_Churn.png"),
       p9, width = 8, height = 5)


# E. Membership duration vs churn

p10 <- ggplot(data,
              aes(x = Churned,
                  y = Membership_Years,
                  fill = Churned)) +
  geom_boxplot() +
  labs(
    title = "Membership Duration vs Customer Churn",
    x = "Customer Status",
    y = "Membership Years"
  ) +
  theme_minimal()

print(p10)

ggsave(file.path(output_dir, "10_Membership_vs_Churn.png"),
       p10, width = 8, height = 5)


# F. Churn rate by gender

gender_churn <- data %>%
  group_by(Gender) %>%
  summarise(
    Churn_Rate = mean(as.numeric(Churned) - 1) * 100,
    .groups = "drop"
  )

print(gender_churn)

p11 <- ggplot(gender_churn,
              aes(x = Gender, y = Churn_Rate, fill = Gender)) +
  geom_col() +
  labs(
    title = "Customer Churn Rate by Gender",
    x = "Gender",
    y = "Churn Rate (%)"
  ) +
  theme_minimal()

print(p11)

ggsave(file.path(output_dir, "11_Churn_by_Gender.png"),
       p11, width = 8, height = 5)


# G. Churn rate by signup quarter

quarter_churn <- data %>%
  group_by(Signup_Quarter) %>%
  summarise(
    Churn_Rate = mean(as.numeric(Churned) - 1) * 100,
    .groups = "drop"
  )

print(quarter_churn)

p12 <- ggplot(quarter_churn,
              aes(x = Signup_Quarter,
                  y = Churn_Rate,
                  fill = Signup_Quarter)) +
  geom_col() +
  labs(
    title = "Customer Churn Rate by Signup Quarter",
    x = "Signup Quarter",
    y = "Churn Rate (%)"
  ) +
  theme_minimal()

print(p12)

ggsave(file.path(output_dir, "12_Churn_by_Quarter.png"),
       p12, width = 8, height = 5)


# 7. COMPARING NUMERICAL VARIABLES BY CHURN STATUS
# ============================================================

# Calculate average values for each churn group

churn_comparison <- data %>%
  group_by(Churned) %>%
  summarise(
    across(all_of(numeric_vars), ~mean(.x, na.rm = TRUE)),
    .groups = "drop"
  )

print(churn_comparison)

write.csv(
  churn_comparison,
  file.path(output_dir, "Churn_Group_Comparison.csv"),
  row.names = FALSE
)


# 8. MULTIVARIATE ANALYSIS - CORRELATION HEATMAP
# ============================================================

# Select numerical variables and exclude missing-value indicators

correlation_data <- data %>%
  select(where(is.numeric)) %>%
  select(-ends_with("_missing"))

# Calculate correlation matrix
correlation_matrix <- cor(
  correlation_data,
  use = "pairwise.complete.obs"
)

# Display correlation matrix
print(round(correlation_matrix, 2))

# Save correlation heatmap
png(
  file.path(output_dir, "13_Correlation_Heatmap.png"),
  width = 1400,
  height = 1200,
  res = 150
)

corrplot(
  correlation_matrix,
  method = "color",
  type = "upper",
  order = "hclust",
  tl.col = "black",
  tl.cex = 0.65,
  addCoef.col = "black",
  number.cex = 0.45,
  title = "Correlation Matrix of Customer Variables",
  mar = c(0, 0, 3, 0)
)

dev.off()


# 9. CHURN RATE SUMMARY
# ============================================================

# Overall churn rate

overall_churn_rate <- mean(
  as.numeric(data$Churned) - 1
) * 100

cat("\nOverall Customer Churn Rate:",
    round(overall_churn_rate, 2), "%\n")


# Compare important customer behavior variables

important_variables <- c(
  "Login_Frequency",
  "Session_Duration_Avg",
  "Pages_Per_Session",
  "Cart_Abandonment_Rate",
  "Customer_Service_Calls",
  "Email_Open_Rate",
  "Days_Since_Last_Purchase"
)

behavior_summary <- data %>%
  group_by(Churned) %>%
  summarise(
    across(all_of(important_variables), ~mean(.x, na.rm = TRUE)),
    .groups = "drop"
  )

print(behavior_summary)

write.csv(
  behavior_summary,
  file.path(output_dir, "Customer_Behavior_Summary.csv"),
  row.names = FALSE
)


# 10. FINISHED
# ============================================================

cat("\n========================================\n")
cat("EDA ANALYSIS COMPLETED SUCCESSFULLY!\n")
cat("========================================\n")

cat("\nYour EDA charts and summary tables are saved in:\n")
cat(output_dir, "\n")

