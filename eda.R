
# ============================================================
# E-COMMERCE CUSTOMER CHURN
# EXPLORATORY DATA ANALYSIS (EDA)
# Base R - Based on Big Data Labs 4 and 5
# ============================================================


# 1. IMPORT CLEANED DATASET
# ============================================================

data <- read.csv(
  "D:/Fall ++26/Big Data/Ecommerce-Customer-Behavior-Analysis-and-Prediction/cleaned_data/churn_clean_imputed.csv"
)

# Display dataset information
dim(data)
str(data)
head(data)
summary(data)

# Check missing values
colSums(is.na(data))


# 2. PREPARE CHURN VARIABLE
# ============================================================

data$Churn_Status <- factor(
  data$Churned,
  levels = c(0, 1),
  labels = c("Not Churned", "Churned")
)


# 3. UNIVARIATE ANALYSIS
# ============================================================

# A. Customer Churn Distribution

churn_counts <- table(data$Churn_Status)

print(churn_counts)

churn_percentages <- prop.table(churn_counts) * 100

print(churn_percentages)

barplot(
  churn_percentages,
  col = c("lightblue", "salmon"),
  main = "Customer Churn Distribution",
  xlab = "Customer Status",
  ylab = "Percentage (%)",
  ylim = c(0, 100)
)


# B. Customer Age Distribution

hist(
  data$Age,
  col = "lightblue",
  xlab = "Customer Age",
  ylab = "Frequency",
  main = "Distribution of Customer Age",
  breaks = 30
)


# C. Membership Duration Distribution

hist(
  data$Membership_Years,
  col = "lightgreen",
  xlab = "Membership Years",
  ylab = "Frequency",
  main = "Distribution of Membership Duration",
  breaks = 30
)


# D. Average Order Value Distribution

hist(
  data$Average_Order_Value,
  col = "orange",
  xlab = "Average Order Value",
  ylab = "Frequency",
  main = "Distribution of Average Order Value",
  breaks = 30
)


# E. Gender Distribution

gender_counts <- table(data$Gender)

print(gender_counts)

barplot(
  gender_counts,
  col = rainbow(length(gender_counts)),
  main = "Customer Distribution by Gender",
  xlab = "Gender",
  ylab = "Number of Customers"
)


# F. Login Frequency Distribution

hist(
  data$Login_Frequency,
  col = "lightcyan",
  xlab = "Login Frequency",
  ylab = "Frequency",
  main = "Distribution of Login Frequency",
  breaks = 30
)


# 4. BIVARIATE ANALYSIS
# ============================================================

# A. Login Frequency vs Customer Churn

boxplot(
  Login_Frequency ~ Churn_Status,
  data = data,
  col = c("lightblue", "salmon"),
  main = "Login Frequency vs Customer Churn",
  xlab = "Customer Status",
  ylab = "Login Frequency"
)


# B. Average Order Value vs Customer Churn

boxplot(
  Average_Order_Value ~ Churn_Status,
  data = data,
  col = c("lightblue", "salmon"),
  main = "Average Order Value vs Customer Churn",
  xlab = "Customer Status",
  ylab = "Average Order Value"
)


# C. Cart Abandonment Rate vs Customer Churn

boxplot(
  Cart_Abandonment_Rate ~ Churn_Status,
  data = data,
  col = c("lightblue", "salmon"),
  main = "Cart Abandonment vs Customer Churn",
  xlab = "Customer Status",
  ylab = "Cart Abandonment Rate"
)


# D. Customer Service Calls vs Customer Churn

boxplot(
  Customer_Service_Calls ~ Churn_Status,
  data = data,
  col = c("lightblue", "salmon"),
  main = "Customer Service Calls vs Customer Churn",
  xlab = "Customer Status",
  ylab = "Number of Service Calls"
)


# E. Membership Duration vs Customer Churn

boxplot(
  Membership_Years ~ Churn_Status,
  data = data,
  col = c("lightblue", "salmon"),
  main = "Membership Duration vs Customer Churn",
  xlab = "Customer Status",
  ylab = "Membership Years"
)


# F. Session Duration vs Customer Churn

boxplot(
  Session_Duration_Avg ~ Churn_Status,
  data = data,
  col = c("lightblue", "salmon"),
  main = "Session Duration vs Customer Churn",
  xlab = "Customer Status",
  ylab = "Average Session Duration"
)


# 5. GROUPED ANALYSIS USING AGGREGATE()
# ============================================================

# A. Average Login Frequency by Churn Status

avg_login <- aggregate(
  data$Login_Frequency,
  list(data$Churn_Status),
  mean
)

print(avg_login)

barplot(
  avg_login$x,
  names.arg = avg_login$Group.1,
  col = c("lightblue", "salmon"),
  main = "Average Login Frequency by Churn Status",
  xlab = "Customer Status",
  ylab = "Average Login Frequency"
)


# B. Churn Rate by Gender

gender_churn <- aggregate(
  data$Churned,
  list(data$Gender),
  mean
)

gender_churn$x <- gender_churn$x * 100

print(gender_churn)

barplot(
  gender_churn$x,
  names.arg = gender_churn$Group.1,
  col = rainbow(nrow(gender_churn)),
  main = "Customer Churn Rate by Gender",
  xlab = "Gender",
  ylab = "Churn Rate (%)"
)


# C. Churn Rate by Signup Quarter

quarter_churn <- aggregate(
  data$Churned,
  list(data$Signup_Quarter),
  mean
)

quarter_churn$x <- quarter_churn$x * 100

print(quarter_churn)

barplot(
  quarter_churn$x,
  names.arg = quarter_churn$Group.1,
  col = rainbow(nrow(quarter_churn)),
  main = "Customer Churn Rate by Signup Quarter",
  xlab = "Signup Quarter",
  ylab = "Churn Rate (%)"
)


# 6. SCATTER PLOT USING plot()
# ============================================================

# Relationship between login frequency and session duration

plot(
  data$Login_Frequency,
  data$Session_Duration_Avg,
  col = ifelse(data$Churned == 1, "salmon", "lightblue"),
  pch = 16,
  main = "Login Frequency vs Session Duration",
  xlab = "Login Frequency",
  ylab = "Average Session Duration"
)

legend(
  "topright",
  legend = c("Not Churned", "Churned"),
  col = c("lightblue", "salmon"),
  pch = 16
)


# 7. MULTIPLE PLOTS ON ONE PAGE
# ============================================================

# Four histograms displayed together

par(mfrow = c(2, 2))

hist(
  data$Age,
  col = "lightblue",
  main = "Customer Age",
  xlab = "Age"
)

hist(
  data$Login_Frequency,
  col = "lightgreen",
  main = "Login Frequency",
  xlab = "Login Frequency"
)

hist(
  data$Average_Order_Value,
  col = "orange",
  main = "Average Order Value",
  xlab = "Order Value"
)

hist(
  data$Membership_Years,
  col = "pink",
  main = "Membership Duration",
  xlab = "Membership Years"
)

# Reset layout
par(mfrow = c(1, 1))


# 8. NUMERICAL COMPARISON BETWEEN CHURN GROUPS
# ============================================================

behavior_summary <- aggregate(
  cbind(
    Login_Frequency,
    Session_Duration_Avg,
    Pages_Per_Session,
    Cart_Abandonment_Rate,
    Customer_Service_Calls,
    Email_Open_Rate,
    Days_Since_Last_Purchase,
    Average_Order_Value
  ) ~ Churn_Status,
  data = data,
  mean
)

print(behavior_summary)

# Save comparison table
write.csv(
  behavior_summary,
  "Customer_Behavior_Summary.csv",
  row.names = FALSE
)


# 9. OVERALL CHURN RATE
# ============================================================

overall_churn_rate <- mean(data$Churned) * 100

cat(
  "\nOverall Customer Churn Rate:",
  round(overall_churn_rate, 2),
  "%\n"
)


# 10. FINISHED
# ============================================================

cat("\n====================================\n")
cat("EDA COMPLETED SUCCESSFULLY!\n")
cat("====================================\n")

