# Brewline Coffee Expansion Analysis

## SQL & Tableau | Sales Performance, Customer Behaviour & Market Expansion Analysis

## Project Overview

This project analyses Brewline Coffee's sales performance, product performance, customer behaviour, and city-level opportunities to support data-driven business and expansion decisions.

Using **MySQL** for data analysis and **Tableau** for data visualisation, I explored sales transactions, customer purchasing patterns, product satisfaction, and the performance of 14 cities.

The analysis covers January 2023 to October 2024.

## Business Objectives

The project aims to:

- Evaluate overall sales performance and revenue trends.
- Identify high-performing cities and products.
- Understand customer purchasing frequency and loyalty segments.
- Examine customer satisfaction across cities and products.
- Assess potential city expansion opportunities using available population, revenue, and estimated rent data.
- Translate findings into practical business recommendations.

## Tools & Technologies

- **MySQL:** Data exploration, cleaning checks, SQL queries, aggregations, and business analysis.
- **Tableau:** Interactive dashboards, calculated fields, KPI visualisation, and exploratory analysis.
- **Microsoft Excel / CSV:** Dataset handling and preparation.

## Dataset

The project uses four datasets:

| Dataset | Description |
|---|---|
| `sales.csv` | Sales transactions, dates, revenue, product and customer references, and ratings |
| `customers.csv` | Customer information and city references |
| `products.csv` | Product names and prices |
| `city.csv` | City population, estimated rent, and city rankings |

The sales dataset contains 10,388 transactions across 14 cities and 497 customers.

## Analysis Performed

### 1. Sales Performance Analysis
- Total revenue and transaction volume.
- Average sale value.
- Monthly revenue trends.
- Revenue contribution by city.

### 2. City Performance & Expansion Analysis
- Revenue and customer distribution by city.
- Customer penetration relative to city population.
- Revenue per customer.
- Revenue compared with estimated rent as an exploratory indicator.

### 3. Product Performance Analysis
- Top-performing products by revenue and sales volume.
- Average customer ratings by product.
- Percentage of low product ratings.
- Relationship between product revenue and customer satisfaction.

### 4. Customer Behaviour & Loyalty Analysis
- Customer purchase frequency.
- Customer segmentation based on transaction frequency.
- Revenue contribution by customer segment.
- Customer segment performance across cities.
- New and returning customer activity over time.

### 5. Customer Satisfaction Analysis
- Average customer ratings by city.
- Percentage of low-rated transactions by city.
- Product-level satisfaction and low-rating patterns.

## Key Findings

### Overall Business Performance

- **Total Revenue:** 6,070,190
- **Total Transactions:** 10,388
- **Unique Customers:** 497
- **Average Sale Value:** 584.35
- **Average Customer Rating:** 3.99/5

### City Performance

- Pune generated the highest revenue at 1,258,290.
- The top five cities contributed approximately 76.2% of total revenue.
- Pune recorded the highest revenue per customer.
- Jaipur had the highest customer penetration relative to its population among the cities analysed.

### Product Performance

- Cold Brew Coffee Pack (6 Bottles) generated the highest product revenue at 1,193,400.
- The top five products contributed approximately 53.5% of total revenue.
- Caramel Syrup recorded the highest average rating of 4.20.
- Ground Espresso Coffee had a relatively high proportion of low ratings and deserves further investigation.

### Customer Behaviour

- The Very Frequent segment contained 119 customers, approximately 23.9% of the customer base.
- This segment contributed approximately 46.7% of total revenue.
- Very Frequent customers were heavily concentrated in Pune, Chennai, and Bangalore.

### Customer Satisfaction

- Chennai recorded the highest average city rating at 4.52.
- Hyderabad recorded the lowest average rating at 3.39.
- Approximately 25.5% of transactions received ratings of 3 or below.

The unusually large differences in ratings between some cities should be validated before making operational decisions.

## Tableau Dashboards

Four interactive dashboards were developed:

1. **Executive Sales Overview** – Revenue, transactions, customers, monthly trends, city contribution, and top products.
2. **Customer Satisfaction Overview** – Average ratings and low-rating percentages across cities.
3. **Product Performance Overview** – Product revenue, ratings, and customer satisfaction.
4. **Customer Behaviour & Loyalty Overview** – Purchase frequency, customer segments, and revenue contribution.

[View all dashboard screenshots](Dashboard_Screenshots/)

## Business Recommendations

Based on the findings:

1. **Prioritise high-performing markets:** Investigate Pune, Chennai, and Bangalore further when evaluating expansion opportunities.
2. **Strengthen customer loyalty:** Develop engagement strategies for frequent and very frequent customers, who contribute a substantial share of revenue.
3. **Investigate product dissatisfaction:** Review products with relatively high low-rating percentages, particularly Ground Espresso Coffee.
4. **Improve customer experience:** Investigate the differences in satisfaction across cities to identify potential service or product-quality issues.
5. **Validate expansion economics:** Assess rent, operating expenses, demand, and other costs before making investment decisions.

These recommendations are exploratory and should be supported by further market research and operational data.

## Important Analytical Considerations

- October 2024 contains only eight transactions and is treated as an incomplete month.
- Customer segments are based on purchase frequency across the full dataset period.
- Revenue-to-rent comparisons are exploratory indicators, not profit or return-on-investment calculations.
- Customer penetration figures are descriptive ratios, not market-share estimates.
- The dataset's customer acquisition and rating patterns should be validated before being interpreted as actual business trends.

## Repository Contents

- `Schemas.sql` – SQL database and table schema.
- `Brewline_Coffee_Analysis.sql` – Complete SQL analysis covering sales, cities, products, customer behaviour, segmentation and satisfaction.
- `city.csv` – City dataset.
- `customers.csv` – Customer dataset.
- `products.csv` – Product dataset.
- `sales.csv` – Sales dataset.
- `Dashboard_Screenshots/` – Tableau dashboard screenshots.
- `Brewline Coffee Expansion Analysis.twb` – Tableau workbook.

## Conclusion

This project demonstrates how SQL and Tableau can be used together to transform raw business data into meaningful insights.

It strengthened my practical experience in SQL querying, data exploration, KPI analysis, customer segmentation, data visualisation, and communicating business findings.

**Tools:** MySQL | Tableau | Excel

**Project Author:** [Olamide Obadairo](https://github.com/vheeq22)
