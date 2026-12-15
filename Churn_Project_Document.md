# E-commerce Customer Churn: Problem Statement, Objectives & Data Preparation

## 1. Business Problem Statement

An online retailer loses a large share of its customers. In the dataset provided, **28.9% of 50,000 customers have churned** (14,450 customers). Acquiring a new customer costs far more than retaining an existing one, so the business needs to know **which customers are likely to leave, why they leave, and which of them are worth saving first**.

Today there is no systematic way to answer these questions. Retention offers (discounts, emails, service outreach) are either untargeted, which wastes budget, or too late, which wastes the opportunity.

**Problem statement:** *Using customer demographics, browsing/engagement behaviour, purchase history and service interactions, build a data-driven solution that predicts whether a customer will churn, identifies the main drivers of churn, and ranks at-risk customers by the value at stake, so that the retention team can intervene with the right customers, with the right action, at the right time.*

---

## 2. Dataset Understanding

| Property | Value |
|---|---|
| File | `ecommerce_customer_churn_dataset.csv` |
| Size | 50,000 rows x 25 columns |
| Target | `Churned` (1 = churned, 0 = retained) |
| Class balance | 71.1% retained / 28.9% churned (moderate imbalance) |
| Duplicates | 0 |

### 2.1 Variable groups

| Group | Variables |
|---|---|
| **Demographics** | Age, Gender, Country (8), City (40; 5 per country), Signup_Quarter |
| **Tenure** | Membership_Years |
| **Browsing / engagement** | Login_Frequency, Session_Duration_Avg, Pages_Per_Session, Mobile_App_Usage, Social_Media_Engagement_Score, Email_Open_Rate, Wishlist_Items, Product_Reviews_Written |
| **Purchase behaviour** | Total_Purchases, Average_Order_Value, Days_Since_Last_Purchase, Cart_Abandonment_Rate, Discount_Usage_Rate, Returns_Rate, Payment_Method_Diversity |
| **Service & financial** | Customer_Service_Calls, Credit_Balance, Lifetime_Value |
| **Target** | Churned |

### 2.2 Data quality findings (from profiling)

| # | Issue | Evidence | Treatment |
|---|---|---|---|
| 1 | **Missing values** in 16 columns | Up to 12% per column; **32,133 rows (about 64%) have at least one missing value**, so dropping rows is not an option | Median imputation plus missing-indicator flags |
| 2 | **Impossible ages** | 30 customers aged 5-15, 20 aged above 100 (max = 200) | Set to NA, then imputed |
| 3 | **Negative purchase counts** | 40 rows with `Total_Purchases` < 0 | Set to NA, then imputed |
| 4 | **Counts stored as decimals** | `Total_Purchases` has 11,228 non-integer values (for example 128.7) | Rounded to whole numbers |
| 5 | **Rates outside 0-100%** | `Cart_Abandonment_Rate` > 100 in 30 rows (max 143.7); `Discount_Usage_Rate` > 100 in 207 rows (max 116.6) | Set to NA, then imputed |
| 6 | **Extreme outliers** | `Average_Order_Value` max = 9,666 vs 99.9th percentile = 335; `Total_Purchases` max = 128.7 | Capped at Q1 - 3xIQR and Q3 + 3xIQR (winsorised) |
| 7 | **Right-skewed variables** | `Lifetime_Value`, `Days_Since_Last_Purchase`, `Average_Order_Value` | Capped, not removed; log transform recommended for linear models |
| 8 | **Text consistency** | Whitespace checked; every city maps to exactly one country | No changes needed |
| 9 | **Missingness may carry signal** | Churn rate is 41% when `Session_Duration_Avg` is missing and 41% when `Email_Open_Rate` is missing, against 28.9% overall | `<col>_missing` indicators added for columns with 5% or more missing |

### 2.3 Early signals (correlation with `Churned`)

| Direction | Variable | r |
|---|---|---|
| Higher churn | Customer_Service_Calls | +0.29 |
| Higher churn | Cart_Abandonment_Rate | +0.28 |
| Higher churn | Days_Since_Last_Purchase | +0.15 |
| Lower churn | Pages_Per_Session | -0.23 |
| Lower churn | Session_Duration_Avg | -0.23 |
| Lower churn | Mobile_App_Usage | -0.22 |
| Lower churn | Email_Open_Rate | -0.22 |
| Lower churn | Login_Frequency | -0.20 |

Effects are moderate and spread across many variables, so no single feature decides churn. This points to a multivariate model rather than simple rules.

---

## 3. Project Objectives

### 3.1 Business objectives

1. Reduce customer churn by targeting retention actions at customers who are likely to leave.
2. Spend the retention budget where it pays back most, using churn risk combined with customer value.
3. Give marketing, support and product teams an explanation of why customers churn so they can fix root causes.

### 3.2 Translation into data science objectives

| ID | Business question | Data science task | Technique | Success measure |
|---|---|---|---|---|
| **DS1** (primary) | Who will churn? | **Binary classification** of `Churned` | Logistic regression (baseline), Random Forest, Gradient Boosting (XGBoost/LightGBM) | ROC-AUC and PR-AUC on held-out test data; recall for churners at an agreed precision. Target: beat the baseline logistic model and the majority-class rate (28.9% positive) by a clear margin. The exact AUC target is set after the baseline is measured. |
| **DS2** | Why do they churn? | **Driver analysis / explainability** | Feature importance, permutation importance, SHAP, partial dependence, odds ratios | A ranked list of the top 10 drivers that is stable across models and CV folds |
| **DS3** | What kinds of customers do we have? | **Customer segmentation** (unsupervised) | K-means / hierarchical clustering on scaled behavioural features, PCA for visualisation | 3-6 interpretable segments with distinct churn rates (silhouette score as a sanity check) |
| **DS4** | Whom should we call first? | **Risk x value prioritisation** | Expected loss = P(churn) x `Lifetime_Value`; lift / gains curves; decile analysis | Top 20% of customers by expected loss capture a clearly disproportionate share of churners (lift greater than 1) |
| **DS5** | Is the model safe to use? | **Validation & robustness** | Stratified k-fold CV, calibration curve, performance by Country/Gender/Age group | Stable CV scores (low variance) and no large performance gap between subgroups |

### 3.3 Hypotheses to test

- **H1:** Customers with more service calls churn more (dissatisfaction).
- **H2:** High cart abandonment and a long gap since the last purchase predict churn (disengagement).
- **H3:** Higher engagement (sessions, pages, app usage, email opens, logins) protects against churn.
- **H4:** Missing behavioural data is itself associated with churn (customers who barely interact leave no data).
- **H5:** Churn differs by country and signup quarter (to be checked with chi-square tests).

### 3.4 Evaluation design

- **Metric choice:** accuracy alone is misleading with 28.9% churners. Use ROC-AUC, PR-AUC, F1 and recall at a chosen precision.
- **Split:** stratified 70 / 15 / 15 train / validation / test, or 5-fold stratified CV, with a fixed random seed.
- **Imbalance:** class weights or threshold tuning first; SMOTE only inside CV folds if needed.
- **Threshold:** chosen from the business cost of a missed churner versus a wasted offer, not left at 0.5.

### 3.5 Risks and assumptions

- **Possible target leakage.** `Lifetime_Value`, `Total_Purchases` and `Days_Since_Last_Purchase` may be measured *after* a customer churned (a churned customer stops buying, which lowers these). Confirm with the data owner how and when each field is captured, and rerun models without these fields as a sensitivity check.
- The data is a single snapshot, so we predict *who has churned*, not *when*. A time-to-churn (survival) model needs dated data.
- Some of the quality problems (for example ages above 100, negative counts) look like injected errors; we assume they are entry or system errors rather than real customers.
- Correlation is not causation: driver analysis supports prioritising hypotheses, not proving that an intervention will work. An A/B test of retention offers is the way to confirm.

---

## 4. Solution Approach

```
Raw CSV -> Validate & clean (R) -> Impute + engineer features -> EDA
        -> Train/test split -> Models (DS1) -> Explain (DS2) -> Segment (DS3)
        -> Score & prioritise (DS4) -> Validate (DS5) -> Retention playbook
```

### 4.1 Data preparation (implemented in `clean_churn_data.R`)

| Step | What the script does | Why |
|---|---|---|
| 1. Load | Reads the CSV, treats `""`, `NA`, `N/A`, `NULL` as missing | Consistent missing-value handling |
| 2. Structure | Trims text, removes duplicate rows, keeps only rows where the target is 0 or 1 | Prevents hidden category splits and bad labels |
| 3. Invalid values -> NA | One table of allowed ranges: Age 18-100; percentages 0-100; counts and amounts not negative | Impossible values are errors, so they are treated as missing instead of kept or capped |
| 4. Count variables | Rounds counts to whole numbers | Purchases and calls cannot be fractional |
| 5. Outliers | Caps 7 skewed variables at Q1 - 3xIQR / Q3 + 3xIQR (lower bound 0) | Removes extreme influence while keeping every customer |
| 6. Missing values | Adds `<col>_missing` flags for columns with 5% or more missing; imputes numerics with the median | Too many rows are affected to drop (64%); medians are robust to skew; flags keep the signal that data was absent |
| 7. Feature engineering | `Purchases_Per_Year`, `Inactive_60d`, `Complaint_Rate`, `Engagement_Index` | Captures purchase rate, recency, service burden and overall engagement in single features |
| 8. Types and checks | Converts text columns to factors; asserts no NA remain, ages 18-100, purchases not negative | Correct modelling types; guards against silent errors |
| 9. Summary | Uses `aggregate()` to print churn rate by country and key feature averages by churn status | Quick sanity check of the cleaned data |

**Outputs**

| File | Purpose |
|---|---|
| `churn_clean_with_NA.csv` | Validated data with missing values kept. **Use this for modelling** and impute inside each training fold. |
| `churn_clean_imputed.csv` | Fully imputed data with engineered features, ready for exploration and quick models |

**Expected effect of cleaning on the data** (counts from profiling the raw file; the script prints the exact figures when it runs):

| Action | Approx. cells affected |
|---|---|
| Age outside 18-100 set to NA | 50 |
| Negative `Total_Purchases` set to NA | 40 |
| `Cart_Abandonment_Rate` > 100 set to NA | 30 |
| `Discount_Usage_Rate` > 100 set to NA | 207 |
| `Total_Purchases` rounded to integers | about 11,200 |
| Capped (largest groups) | `Days_Since_Last_Purchase` about 465, `Lifetime_Value` about 202, `Total_Purchases` about 105, `Average_Order_Value` about 78 |

### 4.2 Avoiding data leakage in modelling

The imputed file uses medians from the whole dataset, which is acceptable for exploration. For model evaluation, split the data first, compute medians and any scaling parameters on the **training set only**, and apply them to validation and test data (for example with a `tidymodels` recipe or `caret` preprocessing pipeline).

### 4.3 Next steps after cleaning

1. **EDA:** churn rate by country, quarter, age group and tenure; distributions by churn status; correlation heat map; chi-square and t-tests for H1-H5.
2. **Modelling (DS1):** baseline logistic regression, then Random Forest and gradient boosting with cross-validated tuning.
3. **Explainability (DS2):** SHAP and permutation importance; check that conclusions hold with and without the leakage-suspect fields.
4. **Segmentation (DS3) and prioritisation (DS4):** cluster customers, then score each customer by P(churn) x `Lifetime_Value`.
5. **Recommendations:** map each driver to an action, for example proactive service follow-up for customers with many support calls, cart-recovery emails for high abandonment, and win-back offers for customers inactive for 60 or more days. Test with an A/B experiment.

---

## 5. Deliverables Summary

| Deliverable | File |
|---|---|
| Cleaning script (R, base packages only) | `clean_churn_data.R` |
| Problem statement, objectives, approach | `Churn_Project_Document.md` (this file) |
| Cleaned datasets | created when the script runs: `churn_clean_with_NA.csv`, `churn_clean_imputed.csv` |

**How to run**

```bash
Rscript clean_churn_data.R ecommerce_customer_churn_dataset.csv output
```

or, inside RStudio, set the working directory to the folder containing the CSV and `source("clean_churn_data.R")`.
