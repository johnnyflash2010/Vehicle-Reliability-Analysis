# Vehicle Reliability Analysis (2006–2011)

## Project Overview

This end-to-end data analytics project evaluates vehicle reliability using consumer complaint data from the National Highway Traffic Safety Administration (NHTSA).

The project combines Oracle SQL data processing, statistical analysis, a custom weighted reliability scoring model, and Microsoft Excel dashboard visualizations to identify vehicle reliability patterns across manufacturers, models, and model years.

## Dashboard Preview

### Vehicle Reliability Overview

![Dashboard Overview](dashboard_overview.png)

### Top and Bottom 25 Vehicles

![Vehicle Rankings](vehicle_rankings.png)

### Reliability Scoring Methodology

![Scoring Methodology](scoring_methodology.png)

## Project Downloads

- [Complete Excel Workbook](Vehicle_Reliability_Analysis_2006-2011.xlsx)
- [Dashboard PDF Report](Vehicle_Reliability_Dashboard.pdf)
- [Database Creation Script](create_nhtsa_tables.sql)
- [SQL Analysis Queries](nhtsa_analysis.sql)

## Dataset Overview

| Metric | Total |
|---|---:|
| Model-Year Combinations | 607 |
| Vehicle Makes | 30 |
| Total Complaints | 283,379 |
| Valid Mileage Reports | 213,925 |
| Model Years | 2006–2011 |

## Project Objectives

- Identify the highest and lowest scoring vehicles.
- Compare average reliability scores across manufacturers.
- Evaluate reliability trends by model year.
- Analyze reported mileage at the time of vehicle complaints.
- Evaluate mechanical and serious complaint percentages.
- Develop a standardized vehicle reliability scoring model.
- Present analytical findings through an Excel dashboard.

## Tools and Technologies

- Oracle Database
- Oracle SQL Developer
- Microsoft Excel
- SQL
- GitHub

## Technical Skills Demonstrated

- Data cleaning and transformation
- Relational database queries
- SQL joins
- Common table expressions (CTEs)
- Database views
- Aggregate functions
- Analytical and window functions
- Percentile rankings
- Weighted scoring models
- Excel PivotTables
- Data visualization
- Dashboard development
- Business intelligence reporting

## Reliability Scoring Methodology

Each qualifying model-year combination receives a composite reliability score on a scale of 0–100 using weighted percentile rankings.

| Scoring Component | Weight | Evaluation Criteria |
|---|---:|---|
| Mileage Score | 40% | Higher median reported complaint mileage |
| Mechanical Score | 40% | Lower mechanical complaint percentage |
| Safety Score | 20% | Lower serious complaint percentage |

### Reliability Score Formula

Reliability Score = (Mileage Score × 0.40) + (Mechanical Score × 0.40) + (Safety Score × 0.20)

Only model-year combinations with at least 100 valid mileage reports are included in the reliability rankings.

## Key Findings

- The 2010 Pontiac G6 earned the highest reliability score of 93.63.
- The 2007 MINI Cooper S earned the lowest reliability score of 11.91.
- Mercury achieved the highest average reliability score of 65.32 among makes with at least five qualifying model-year combinations.
- The 2006 model year achieved the highest average reliability score of 52.33.
- The 2008 Toyota Highlander Hybrid had the highest median reported complaint mileage of 110,000 miles.

## Dashboard

The Microsoft Excel dashboard includes:

- Key performance indicators (KPIs)
- Average reliability score by model year
- Average reliability score by vehicle make
- Top 25 vehicles by reliability score
- Bottom 25 vehicles by reliability score
- Key analytical findings
- Reliability scoring methodology visualization

## Limitations

Reliability scores are based on reported consumer complaints rather than actual vehicle failure rates.

Vehicle sales volume, driving habits, maintenance history, vehicle age, and reporting bias may influence the results.

The scoring model is intended for comparative analysis within the selected dataset and does not represent an official NHTSA reliability rating.

## Data Source

National Highway Traffic Safety Administration (NHTSA) – Vehicle Consumer Complaints Database

https://www.nhtsa.gov/nhtsa-datasets-and-apis

## Project Summary

This project demonstrates the complete data analytics workflow, from raw data preparation and SQL analysis to statistical scoring, dashboard development, and communication of actionable insights.
