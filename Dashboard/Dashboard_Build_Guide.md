# Power BI Dashboard Build Guide
## Customer Churn Analysis and Prediction

This document preserves the eight dashboard pages and key values described in the project presentation. Use `Dataset/processed/churn_master.csv` exported by the Python notebook, or load the original CSV and create equivalent calculated columns in Power BI.

## Data model
- One row per customer; `customerID` is the unique key.
- Logical source tables: `customers`, `services`, and `billing`.
- The SQL view `v_churn_master` combines the three tables.
- Relationship key: `customerID`.

## Recommended measures (DAX)
```DAX
Total Customers = DISTINCTCOUNT(v_churn_master[customerID])

Churned Customers =
CALCULATE([Total Customers], v_churn_master[Churn] = "Yes")

Retained Customers =
CALCULATE([Total Customers], v_churn_master[Churn] = "No")

Churn Rate =
DIVIDE([Churned Customers], [Total Customers])

Average Tenure = AVERAGE(v_churn_master[tenure])

Average Monthly Charges = AVERAGE(v_churn_master[MonthlyCharges])

Monthly Revenue at Risk =
CALCULATE(
    SUM(v_churn_master[MonthlyCharges]),
    v_churn_master[Churn] = "Yes"
)
```

## Page 1 — Executive Overview
**KPI cards**
- Total customers: 7,043
- Churn rate: 26.5%
- Average tenure: 32.4 months
- Monthly revenue at risk: approximately $139,131

**Visuals:** churn vs retained donut; customer count and churn trend-style summary; slicers for Contract, InternetService, and PaymentMethod.

## Page 2 — Contract Analysis
**Churn rates:** Month-to-month 42.7%; One year 11.3%; Two year 2.8%.

**Customer counts:** Month-to-month 3,875; One year 1,473; Two year 1,695.

**Visuals:** clustered column chart for churn rate by Contract; stacked column for churned/retained counts. Highlight the month-to-month contract as the highest-risk contract group.

## Page 3 — Tenure Analysis
**Churn rates by tenure band:** 0–12 months 47.4%; 13–24 months 28.7%; 25–48 months 20.4%; 49–72 months 9.5%.

**Customer counts:** 2,186; 1,024; 1,594; 2,239 respectively.

**Visuals:** column chart for churn rate by TenureBand; bar chart for customer count by TenureBand.

## Page 4 — Services Analysis
**Internet service churn:** DSL 19.0%; Fiber optic 41.9%; No internet service 7.4%.

**Add-on comparison (with vs without):**
- Online security: 14.6% vs 41.8%
- Tech support: 15.2% vs 41.6%
- Online backup: 21.5% vs 39.9%
- Device protection: 22.5% vs 39.1%

**Visuals:** churn rate by InternetService; comparison bars for each add-on.

## Page 5 — Payment and Billing Analysis
**Payment method churn:** Bank transfer 16.7%; Credit card 15.2%; Mailed check 19.1%; Electronic check 45.3%.

**Other comparisons:** Paperless billing Yes 33.6% vs No 16.3%; Senior citizen Yes 41.7% vs No 23.6%.

**Visuals:** bar chart by PaymentMethod; clustered columns for PaperlessBilling and SeniorCitizen.

## Page 6 — Charges and Revenue Analysis
**Monthly charge band churn:** Below $35 10.9%; $35–55 28.0%; $55–75 27.0%; $75+ 34.6%.

**Churners:** average monthly charge $74.44; average tenure 17.98 months.  
**Retained customers:** average monthly charge $61.27; average tenure 37.57 months.

**Visuals:** churn rate by ChargeBand; churned vs retained comparison of average MonthlyCharges and tenure.

## Page 7 — Customer Profile Analysis
**Churn comparisons:** Senior citizen Yes 41.7% / No 23.6%; Partner Yes 19.7% / No 33.0%; Dependents Yes 15.5% / No 31.3%.

**Lower-difference attributes in the presentation:** Streaming TV Yes 30.1% / No 33.5%; Streaming Movies Yes 29.9% / No 33.7%; Multiple Lines Yes 28.6% / No 25.0%; Gender Female 26.9% / Male 26.2%.

**Visuals:** small-multiple or clustered column charts by profile attribute.

## Page 8 — Customer Risk Segment Heatmap
**Primary highlighted group:** Month-to-month contract + Fiber optic internet + first year tenure; 916 customers; 70.2% churn; $53,178 monthly revenue lost.

**Visuals:** matrix/heatmap using Contract and InternetService, with tenure band as a slicer or drill-down. Use churn rate as conditional background formatting and customer count as a value.

## Model risk scoring (from the prediction stage)
The presentation describes risk score bands: 0–20%, 20–40%, 40–60%, 60–80%, and 80–100%, with test-set counts 438, 282, 242, 289, and 158 respectively. It reports that the top 20% risk group captures 50.5% of churners (2.5x lift).

The Python notebook computes risk bands from its own train/test split. Its values may differ if the random seed, split, or library version differs from the presentation.

## Retention recommendations
1. Encourage month-to-month customers to move to one-year or two-year contracts.
2. Improve first-year onboarding with a 90-day engagement plan.
3. Bundle online security and tech support.
4. Encourage electronic-check customers to adopt automatic payment methods.
5. Review fiber-optic pricing and service quality.

## Revenue scenario (illustrative)
| Share of churners retained | Customers retained (approx.) | Monthly revenue protected | Annual revenue protected |
|---|---:|---:|---:|
| 10% | 187 | $13,913 | $166,957 |
| 20% | 374 | $27,826 | $333,914 |
| 30% | 561 | $41,739 | $500,871 |

These scenarios are illustrative, not guaranteed outcomes or causal estimates.

## Important note
This guide records the page structure and figures stated in the supplied presentation. It is not an editable Power BI `.pbix` file. Build the pages in Power BI Desktop using the visuals and measures above, then save the `.pbix` file in this folder.
