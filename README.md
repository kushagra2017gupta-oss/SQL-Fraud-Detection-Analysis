# SQL-Fraud-Detection-Analysis

A comprehensive SQL project that analyzes banking transaction data to identify fraudulent activities using advanced SQL techniques in MySQL. This project implements **12 real-world fraud detection patterns** inspired by financial crime scenarios such as account takeover, money laundering, card testing, merchant collusion, and refund abuse.

---

## 📌 Project Overview

Financial institutions process millions of transactions daily, making fraud detection a critical challenge. This project demonstrates how SQL can be used to detect suspicious transaction patterns without relying on machine learning.

Using MySQL, I analyzed over **200,000 banking transactions** and implemented **12 fraud detection patterns** based on real-world financial fraud techniques.

---

## 📊 Dataset Summary

| Metric | Value |
|--------|-------:|
| Total Transactions | 200,594 |
| Unique Users | 14,755 |
| Time Period | January 2024 – June 2024 |
| Database | MySQL 8.0 |

---

## 🎯 Objectives

- Explore banking transaction data
- Identify suspicious transaction behaviour
- Detect money laundering patterns
- Detect account takeover indicators
- Detect merchant collusion
- Detect card testing attacks
- Demonstrate advanced SQL problem-solving skills

---

# 🛠️ Tools & Technologies

- MySQL 8.0
- MySQL Workbench
- SQL
- Git
- GitHub

---

# 🧠 SQL Concepts Used

- SELECT
- WHERE
- GROUP BY
- HAVING
- ORDER BY
- Aggregate Functions
- CASE WHEN
- JOINS
- Correlated Subqueries
- EXISTS
- Common Table Expressions (CTEs)
- Window Functions
  - ROW_NUMBER()
  - LAG()
- TIMESTAMPDIFF()
- DATE()
- HOUR()

---

# 🚨 Fraud Detection Patterns

| Pattern | Description |
|----------|-------------|
| P1 | Velocity Fraud |
| P2 | Round Amount Clustering |
| P3 | Card Testing |
| P4 | Failed Then Succeeded |
| P5 | Odd Hour Concentration |
| P6 | Mule Accounts |
| P7 | Refund Abuse |
| P8 | Merchant Collusion |
| P9 | Just Under Threshold (Structuring) |
| P10 | Dormant Then Active |
| P11 | Velocity Spike |
| P12 | Geographic Impossibility |

---

# 📂 Repository Structure

```
SQL-Fraud-Detection-Analysis
│
├── README.md
├── LICENSE
├── SQL Scripts
│   ├── 01_Database_Exploration.sql
│   ├── 02_Data_Quality_Check.sql
│   ├── 03_P1_Velocity_Fraud.sql
│   ├── 04_P2_Round_Amount_Clustering.sql
│   ├── 05_P3_Card_Testing.sql
│   ├── 06_P4_Failed_Then_Succeeded.sql
│   ├── 07_P5_Odd_Hour_Concentration.sql
│   ├── 08_P6_Mule_Accounts.sql
│   ├── 09_P7_Refund_Abuse.sql
│   ├── 10_P8_Merchant_Collusion.sql
│   ├── 11_P9_Just_Under_Threshold.sql
│   ├── 12_P10_Dormant_Then_Active.sql
│   ├── 13_P11_Velocity_Spike.sql
│   └── 14_P12_Geographic_Impossibility.sql
│
└── Screenshots
    ├── Database_Overview.png
    ├── P1_Result.png
    ├── ...
    └── P12_Result.png
```

---

# 📈 Key Findings

- Identified high-velocity transaction behaviour associated with automated fraud.
- Detected users performing repeated ₹9,999 transactions, indicating transaction structuring.
- Identified card-testing attacks using numerous low-value transactions.
- Flagged accounts with unusually high refund ratios.
- Detected suspicious overnight transaction activity.
- Identified mule accounts through rapid CREDIT-to-DEBIT fund movement.
- Detected merchants with highly concentrated transaction volumes among a few users.
- Identified dormant accounts showing sudden bursts of activity.
- Detected users with significant monthly transaction spikes.
- Identified geographically impossible transaction sequences occurring across different cities within short time intervals.

---

# 📷 Sample Output

This repository includes screenshots demonstrating:

- Database overview
- SQL query execution
- Fraud detection results
- Pattern-wise outputs
- Final flagged users and merchants

---

# ▶️ How to Run

1. Open MySQL Workbench.
2. Create a new database.
3. Import the transaction dataset.
4. Execute the SQL scripts in the **SQL Scripts** folder.
5. Review the query outputs and compare them with the expected fraud patterns.

---

# 📚 Learning Outcomes

This project strengthened my understanding of:

- Advanced SQL querying
- Financial fraud detection techniques
- Window functions
- CTEs
- Correlated subqueries
- Data aggregation
- Business-focused data analysis
- SQL performance and query design

-----
---

⭐ If you found this project useful, consider giving it a star!
