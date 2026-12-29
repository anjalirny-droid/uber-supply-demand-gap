# Uber Supply Demand Gap Analysis

Exploratory data analysis of 6,745 Uber ride requests between the City and the Airport (11–15 July 2016), to find **when, where and why** customers do not get a ride.

**Tools:** Excel · SQL (MySQL) · Python (Pandas, NumPy, Matplotlib, Seaborn)

## Key findings
- Only **42.0%** of requests became completed trips. 18.7% were cancelled and 39.3% found no car available.
- **City, 5–10 AM:** 71.9% of requests failed, mainly because drivers cancelled.
- **Airport, 5–10 PM:** 79.3% of requests failed, mainly because no cars were available.
- These two situations make up **67%** of the total supply-demand gap.
- The pattern repeats on all five days. Trip duration (about 52 minutes) is the same in both directions, so it does not explain the gap.

## Recommendations
1. Give drivers an incentive for morning Airport trips from the City.
2. Offer a waiting-time payment or priority booking for drivers at the Airport.
3. Move more cars to the Airport before 5 PM.
4. Add night-shift drivers for the early morning hours.
5. Record the reason for cancellation in the app.

## Files
| File | Description |
|---|---|
| `Uber Request Data.csv` | Raw dataset |
| `Uber_Supply_Demand_Dashboard.xlsx` | Data cleaning, COUNTIFS pivot tables and dashboard |
| `1_Uber_Create_Load.sql` | Creates the MySQL table and loads the data |
| `2_Uber_Insight_Queries.sql` | 13 business queries |
| `Uber_Supply_Demand_EDA.ipynb` | Python EDA notebook with 21 charts |
| `Uber_Supply_Demand_Insights.pdf` | Final insights report |

## How to run
- **SQL:** run `1_Uber_Create_Load.sql` first, then `2_Uber_Insight_Queries.sql` (MySQL 8.0).
- **Python:** keep `Uber Request Data.csv` in the same folder as the notebook and run all cells.

## Limitations
The data covers only five working days and has no fare or cancellation-reason information.

**Author:** Anjali Nair
