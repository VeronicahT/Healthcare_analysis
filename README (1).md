# Healthcare Admissions Analysis

I cleaned and analysed a synthetic healthcare dataset in Excel, cross-checked every result with SQL, and built a dashboard in Power BI.

**Tools:** Excel (cleaning and PivotTables) · SQLite via DB Browser (analysis) · Power BI Desktop (dashboard)

![Dashboard](images/dashboard.png)

---

## The dataset

- **Source:** a healthcare admissions dataset from Kaggle. It is synthetic, generated for training and practice, so none of the patients are real.
- **Size:** 55,500 rows and 15 columns (patient name, age, gender, blood type, medical condition, admission and discharge dates, doctor, hospital, insurance provider, billing amount, room number, admission type, medication, test results).
- **Missing identifiers:** the data has no patient ID or admission ID, so I created my own `Admission_ID` (one row = one admission).
- **Currency:** the file does not state one. I used £ for display.

## Business questions

1. Which medical conditions have the highest average bill?
2. Does the length of stay differ by admission type?
3. Which insurance provider has the highest average bill?
4. Do test results differ by medical condition?

---

## 1. Cleaning in Excel

I kept an untouched `Raw` sheet and did all cleaning on a separate sheet. Every issue and decision was recorded in a cleaning log.

| Issue | What I did |
|---|---|
| Names had inconsistent capitalisation | Used `PROPER(TRIM())` in a helper column, then pasted the values back over the original |
| Hospital names had stray "and" at the start and commas at the end | Removed a leading "and " and a trailing comma with formulas, and left the remaining jumbled names as they were because the data is synthetic |
| Billing Amount was stored as text with no currency | Converted to numbers, rounded to 2 decimal places, applied currency format |
| Duplicate rows | Removed **534** fully duplicated rows, leaving **54,966** rows |
| No ID column | Added a sequential `Admission_ID` |
| No length of stay | Added `Length_of_Stay` (discharge minus admission); the range is 1 to 30 days with no negatives |
| **106 negative billing amounts** | Flagged them in a `Billing_Flag` column ("Negative" or "OK") instead of deleting them |

**Why I flagged the negative bills:** I did not want to delete them. They may be refunds or adjustments, but the dataset cannot confirm this. Flagging keeps the data and lets me exclude them from billing averages. The 106 rows total about -£53,262, which is negligible next to total billing (about £1.40bn).

---

## 2. Analysis in Excel (PivotTables)

| Question | Result |
|---|---|
| Average bill by medical condition | Obesity is highest at **£25,859.22**; Cancer is lowest at **£25,205.92** |
| Average length of stay by admission type | Emergency **15.6 days**, Elective **15.5**, Urgent **15.4** |
| Average bill by insurance provider | Medicare is highest at **£25,678.09**; UnitedHealthcare is lowest at **£25,458.89** |
| Test results by medical condition | About one-third each of Abnormal, Inconclusive and Normal for every condition |

Billing averages exclude the negative bills (`Billing_Flag = OK`).

---

## 3. Cross-checking with SQL

I loaded the cleaned data into SQLite and rewrote each pivot as a query. All results matched Excel, which confirms the cleaning and the numbers.

### Average bill by medical condition
```sql
SELECT Medical_Condition,
       ROUND(AVG(Billing_Amount), 2) AS avg_bill,
       COUNT(*) AS admissions
FROM Admissions
WHERE Billing_Flag = 'OK'
GROUP BY Medical_Condition
ORDER BY avg_bill DESC;
```

### Average length of stay by admission type
```sql
SELECT Admission_Type,
       ROUND(AVG(Length_of_Stay), 1) AS avg_stay,
       COUNT(*) AS admissions
FROM Admissions
GROUP BY Admission_Type
ORDER BY avg_stay DESC;
```

| Admission type | Average stay (days) | Admissions |
|---|---|---|
| Emergency | 15.6 | 18,102 |
| Elective | 15.5 | 18,473 |
| Urgent | 15.4 | 18,391 |

### Average bill by insurance provider
```sql
SELECT Insurance_Provider,
       ROUND(AVG(Billing_Amount), 2) AS avg_bill,
       COUNT(*) AS admissions
FROM Admissions
WHERE Billing_Flag = 'OK'
GROUP BY Insurance_Provider
ORDER BY avg_bill DESC;
```

| Insurance provider | Average bill (£) | Admissions |
|---|---|---|
| Medicare | 25,678.09 | 11,018 |
| Blue Cross | 25,639.27 | 10,937 |
| Aetna | 25,615.26 | 10,795 |
| Cigna | 25,582.23 | 11,115 |
| UnitedHealthcare | 25,458.89 | 10,995 |

### Test results by medical condition
```sql
SELECT Medical_Condition,
       Test_Results,
       COUNT(*) AS admissions
FROM Admissions
GROUP BY Medical_Condition, Test_Results
ORDER BY Medical_Condition, Test_Results;
```

### Further questions
I also looked at total billing by condition and insurer, total bed-days by condition, the most prescribed medication per condition, and where the negative bills fall. All the queries are in [`sql/healthcare_queries.sql`](sql/healthcare_queries.sql).

---

## 4. Dashboard in Power BI

A one-page dashboard with:
- **Cards:** total admissions (54,860) and total billing (£1.40bn)
- **Bar chart:** average bill by medical condition
- **Column chart:** average length of stay by admission type
- **Bar chart:** average bill by insurance provider
- **Slicers:** admission type (and insurance provider)

The page filter `Billing_Flag = OK` excludes the 106 negative bills, so the admissions card shows 54,860 (54,966 minus 106). The dashboard values match my Excel and SQL results.

The file is in [`powerbi/healthcare_dashboard.pbix`](powerbi/healthcare_dashboard.pbix).

---

## Findings

- **Costs and stays are almost identical across groups.** The gap between the highest and lowest average bill is about £653 across conditions (about 2.5%) and about £219 across insurers (under 1%). Admission types differ by only 0.2 days in average stay.
- **Test results are evenly split.** For every condition, Abnormal, Inconclusive and Normal each make up roughly a third. The largest difference in any column is under 2 percentage points.
- **Totals follow volume, not cost per case.** Because average bills are so similar, a group's total billing and total bed-days mostly reflect how many admissions it has.
- **The data looks synthetic.** Real hospital data would show clearer differences, for example between emergency and elective stays. Medication choices also have no clinical pattern. So I treat these findings as practice for the method, not as real-world conclusions.

## What I learned

- Cleaning a dataset means testing whether it makes sense (minimum, maximum, impossible values), not just fixing what looks wrong.
- Document every decision, such as flagging instead of deleting.
- Reconciling Excel, SQL and Power BI against each other is a reliable way to catch mistakes.

## Next steps

- Time trends in SQL (yearly and monthly admissions and billing)
- Age bands with `CASE WHEN`
- Window functions and CTEs
- A second dashboard page

---

## Repository contents

```
healthcare-analysis/
├── README.md
├── data/
│   ├── healthcare_dataset.csv        (original)
│   └── healthcare_clean.csv          (cleaned)
├── excel/
│   └── healthcare_analysis.xlsx      (Raw, Clean, Cleaning Log, pivots)
├── sql/
│   └── healthcare_queries.sql
├── powerbi/
│   └── healthcare_dashboard.pbix
└── images/
    └── dashboard.png
```
