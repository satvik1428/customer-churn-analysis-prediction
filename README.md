# Customer Churn Analysis and Prediction

An end-to-end data analytics and machine learning project focused on identifying customer churn patterns, understanding the factors influencing customer retention, and predicting customers who are likely to leave.

## Project Overview

Customer churn is a major challenge for subscription-based businesses. This project analyzes customer information, service usage, contract details, and billing data to identify churn patterns and support data-driven retention strategies.

The project uses Python, SQL, and Power BI as part of a complete data analytics workflow.

## Project Objectives

- Analyze customer churn and retention patterns.
- Identify key factors influencing customer churn.
- Perform data cleaning and preprocessing.
- Use SQL to organize and analyze customer data.
- Build interactive dashboards to communicate insights.
- Develop machine learning models to predict customer churn.
- Identify high-risk customers and suggest retention strategies.

## Dataset

**Dataset:** Telco Customer Churn

- Total records: 7,043 customers
- Total attributes: 21
- Target variable: `Churn`
- Churn categories: Yes and No

The dataset contains customer demographics, subscribed services, contract information, payment methods, and billing details.

Dataset file: [`Dataset/Telco_Customer_Churn.csv`](Dataset/Telco_Customer_Churn.csv)

## Tools and Technologies

| Technology | Purpose |
|---|---|
| Python | Data cleaning, EDA and machine learning |
| Pandas, NumPy | Data manipulation |
| Matplotlib, Seaborn | Data visualization |
| SQL | Data management and querying |
| Power BI | Dashboard development |
| Scikit-learn | Machine learning and evaluation |
| Jupyter Notebook | Python development |

## Project Workflow

1. **Data Collection:** Obtain the Telco Customer Churn dataset.
2. **ETL Process:** Clean, transform, and prepare the data.
3. **Data Combining:** Organize customer, service, and billing information for analysis.
4. **Data Dashboard:** Present important metrics and churn patterns through dashboards.
5. **Publishing:** Document and share the completed project.

## Key Findings

- Overall customer churn rate: 26.5%.
- Month-to-month contracts have a higher churn rate than longer-term contracts.
- Customers in their first year show a higher likelihood of churn.
- Electronic check users have a higher churn rate than other payment groups.
- Fiber optic customers show relatively high churn.

## Machine Learning

Three classification algorithms were evaluated:

- Logistic Regression
- Random Forest
- Gradient Boosting

The presentation reports Random Forest as the selected model.

**Reported Random Forest evaluation:**

| Metric | Result |
|---|---:|
| Accuracy | 75.2% |
| Precision | 52.2% |
| Recall | 79.7% |
| F1-score | 63.1% |
| ROC-AUC | 84.3% |

These figures are the results documented in the project presentation.

## Repository Structure

```text
customer-churn-analysis-prediction/
│
├── Dataset/
├── Python/
├── SQL/
├── Dashboard/
├── Presentation/
└── README.md
```

## Project Files

- [Dataset](Dataset/)
- [Python Analysis](Python/)
- [SQL Queries](SQL/)
- [Dashboard Documentation](Dashboard/)
- [Final Project Presentation](Presentation/)

## Business Recommendations

- Focus retention campaigns on month-to-month contract customers.
- Identify and engage customers with short tenure.
- Investigate service-related dissatisfaction.
- Review payment-related churn patterns.
- Use churn risk scores to prioritize customer retention efforts.

## Conclusion

This project demonstrates how data analytics and machine learning can be combined to understand customer behavior, identify churn risks, and support better customer retention decisions.

## Author

**Customer Churn Analysis and Prediction Project**

*Technologies: Python | SQL | Power BI | Machine Learning*
