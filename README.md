
# Hospital Operation & Resource Optimization

End-to-end healthcare operations analytics using **Python, PostgreSQL and Power BI** to study patient flow, waiting time, admissions, bed allocation and staffing.

> **Data disclaimer:** This project uses a **synthetic** EHR-style dataset designed with reference to Mahatma Gandhi Memorial Government Hospital (MGMGH), Tiruchirappalli. It contains no real patient records, and the results are not actual hospital performance.

## Problem Statement
A multi-speciality hospital may face long waiting times, uneven staff workload, peak-hour overcrowding and under- or over-used resources. Data spread across separate tables makes these hard to see. This project brings them into one analytical view.

## Business Questions
- Which departments handle the most encounters?
- How does waiting time vary by department and month?
- What are the admission volume, length of stay and discharge outcomes?
- Which wards record the most bed allocations and occupancy days?
- How do monthly staffing levels compare with patient demand?

## Tools
| Tool | Use |
| --- | --- |
| Python (Pandas, NumPy, Matplotlib, Seaborn) | Data validation and EDA |
| PostgreSQL | Keys, relationships and business queries |
| Power BI and DAX | Data model and interactive dashboard |

## Dataset
12 related tables covering 2024–2025.

| Table | Rows | Table | Rows |
| --- | --- | --- | --- |
| Patients | 10,000 | Lab_Orders | 9,838 |
| Encounters | 18,000 | Lab_Results | 9,838 |
| Departments | 14 | Medications | 16,255 |
| Doctors | 110 | Bed_Allocation | 4,005 |
| Diagnoses | 21,757 | Staffing | 336 |
| Admissions | 4,005 | Billing | 18,000 |

## Workflow
1. **Data quality checks:** no missing values, duplicate rows, duplicate primary keys or invalid foreign keys were found. IQR outliers were flagged for review, not removed.
2. **SQL analysis:** patient volume, waiting time, admissions, bed use and staffing.
3. **EDA:** waiting-time and length-of-stay distributions.
4. **Dashboard:** data model, DAX measures and report pages.

## Key Results
| Metric | Result |
| --- | --- |
| Unique patients / encounters | 10,000 / 18,000 |
| OP / IP / Emergency | 71.93% / 19.93% / 8.14% |
| Average / median waiting time | 55.94 / 47 minutes |
| Long-wait encounters | 1,344 (7.47%) |
| Admissions | 4,005 |
| Average / median length of stay | 4.46 / 4 days |
| Long-stay admissions | 876 (21.87%) |
| Routine discharges | 3,376 (84.29%) |

## Insights
- **General Medicine** has the most encounters (3,896) and admissions (877).
- **Radiology** has the highest average waiting time (58.15 minutes).
- **Laboratory** has the highest long-wait rate (9.01%).
- **General Ward A** has the most bed allocations (1,009) and occupancy days (4,471).

These patterns are descriptive and do not show what causes them.

## Dashboard Pages
Home, Hospital Overview, Patient Volume & Department Workload, Waiting Time & Patient Flow, Admission & Discharge, Bed Utilization, Staffing & Resource Optimization.

## Repository Structure
```
├── data/          # Synthetic dataset
├── notebooks/     # 01 data understanding, 02 post-SQL EDA
├── sql/           # Business analysis queries
├── powerbi/       # .pbix file and screenshots
├── docs/          # Problem statement, report, reference guide (Markdown)
├── images/        # Charts used in this README
├── requirements.txt
└── README.md
```

## How to Run
1. Clone the repository and run `pip install -r requirements.txt`.
2. Create a PostgreSQL database named `MGMGH_Capstone`.
3. Place `MGMGH_Dataset.xlsx` in `data/`.
4. Run `notebooks/01_dataset_understanding.ipynb` to validate and load the data.
5. Run `sql/business_analysis_queries.sql`.
6. Run `notebooks/02_post_sql_eda.ipynb`.
7. Open the Power BI file and point it to your database.

## Limitations
- The data is synthetic.
- Bed capacity is not verified. The dashboard assumes 1,852 beds (illustrative occupancy 1.30%), while the SQL utilization query uses 766.
- Staffing data is monthly snapshots, not shift rosters.
- Discharge delay cannot be measured without planned-discharge timestamps.

## Future Enhancements
Verified bed master data, bed-status history, shift-level staffing and demand forecasting.

## Author
**Your Name** · [LinkedIn](#) · [Email](#)
