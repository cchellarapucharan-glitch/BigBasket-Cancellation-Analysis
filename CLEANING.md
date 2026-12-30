# Data Cleaning Report

## 1. Dataset Overview

- Project: BigBasket Telangana and Andhra Pradesh Cancellation Analysis
- Dataset: `orders_raw.csv`
- Data source: Synthetic data generated using `generate_data.py`
- Cleaning tool: Microsoft Excel
- Raw records: 1621
- Columns: 9
- Final clean records: 1587

## 2. Issue Log

| Issue                                |       Affected records | Action taken                       |
| ------------------------------------ | ---------------------: | ---------------------------------- |
| Extra duplicate order IDs            |                     21 | Removed duplicates                 |
| Non-numeric order values in raw data |                    362 | Converted for numeric validation   |
| Blank order values                   |                      6 | Quarantined                        |
| Negative order values                |                      5 | Quarantined                        |
| Order values above 100000            |                      2 | Quarantined                        |
| City inconsistencies                 |                    263 | Standardised                       |
| Status inconsistencies               |                    459 | Standardised                       |
| Ratings equal to zero                |                      5 | Replaced with blanks               |
| Ratings above 5                      |                      4 | Replaced with blanks               |
| Intermediate Excel city errors       |                     33 | Corrected using store-city mapping |
| Inconsistent date formats            | Not separately counted | Standardised to YYYY-MM-DD         |

Issue counts refer to different cleaning stages and may overlap. Intermediate Excel errors are not additional original data issues.

## 3. Cleaning Methods and Formulas

### 3.1 Duplicate Removal

Duplicate order IDs were identified using:

`=COUNTIF($A$2:$A$1622,A2)`

Excel's Remove Duplicates feature was applied using only the order_id column.

- Raw records: 1621
- Extra duplicate records removed: 21
- Records remaining: 1600

### 3.2 Order Value Cleaning

Currency symbols, incorrectly encoded rupee symbols and commas were removed using:

`=VALUE(SUBSTITUTE(SUBSTITUTE(SUBSTITUTE(F2,"â‚¹",""),"₹",""),",",""))`

Order values were validated using:

`=IF(F2="","Blank",IFERROR(IF(VALUE(SUBSTITUTE(SUBSTITUTE(SUBSTITUTE(F2,"â‚¹",""),"₹",""),",",""))<0,"Negative",IF(VALUE(SUBSTITUTE(SUBSTITUTE(SUBSTITUTE(F2,"â‚¹",""),"₹",""),",",""))>100000,"Above Limit","Valid")),"Check Manually"))`

Invalid order values were quarantined. Valid order values were converted into numeric values.

### 3.3 Quarantine Table

| Reason                    | Number of records |
| ------------------------- | ----------------: |
| Blank order value         |                 6 |
| Negative order value      |                 5 |
| Order value above 100000  |                 2 |
| Total quarantined records |                13 |

Quarantined records were stored in a separate Excel worksheet.

Records remaining after quarantine:

1600 - 13 = 1587

### 3.4 City Cleaning

Extra spaces and non-breaking spaces were removed using:

`=TRIM(SUBSTITUTE(D2,CHAR(160)," "))`

City names were standardised using:

`=IF(O2="Vizag","Visakhapatnam",IF(OR(O2="Hyd",O2="Hyderbad"),"Hyderabad",PROPER(O2)))`

#### City Mapping

| Original city value             | Standardised city value |
| ------------------------------- | ----------------------- |
| Hyd                             | Hyderabad               |
| Hyderbad                        | Hyderabad               |
| Hyderabad with extra spaces     | Hyderabad               |
| Hyderabad                       | Hyderabad               |
| Vizag                           | Visakhapatnam           |
| Visakhapatnam with extra spaces | Visakhapatnam           |
| Visakhapatnam                   | Visakhapatnam           |
| vijayawada with extra spaces    | Vijayawada              |
| Vijayawada                      | Vijayawada              |
| Guntur                          | Guntur                  |

During cleaning, 33 intermediate Excel city errors were identified and repaired using:

`=IFERROR(D2,IF(OR(C2=41,C2=42,C2=43),"Hyderabad","Check Manually"))`

The store-city mapping was checked against existing valid city records.

Final city error validation:

`=SUMPRODUCT(--ISERROR(D2:D1588))`

Result: 0.

#### City Correction Count

Original city values were retrieved based on order_id using:

`=XLOOKUP(A2,reference!$A$2:$A$1622,reference!$D$2:$D$1622,"Not Found")`

Original and cleaned city values were compared using:

`=IF(EXACT(D2,J2),"Unchanged","Changed")`

Changed records:

`=COUNTIF(K2:K1588,"Changed")`

Unchanged records:

`=COUNTIF(K2:K1588,"Unchanged")`

| Result    | Count |
| --------- | ----: |
| Changed   |   263 |
| Unchanged |  1324 |
| Total     |  1587 |

Reconciliation difference: 0.

### 3.5 Status Cleaning

Extra spaces and non-breaking spaces were removed using:

`=TRIM(SUBSTITUTE(G2,CHAR(160)," "))`

Cancellation spelling was standardised using:

=IF(LOWER(K2)="canceled","cancelled",LOWER(K2))

Final standard status values:

- delivered
- cancelled

Changed status records were counted using:

`=SUMPRODUCT(--NOT(EXACT(G2:G1588,L2:L1588)))`

Total changed records: 459.

Final lowercase validation:

`=SUMPRODUCT(--NOT(EXACT(G2:G1588,LOWER(G2:G1588))))`

Result: 0.

### 3.6 Date Cleaning

The original CSV was inspected for slashed dates, and none were found in the inspected file. The order_date and delivery_date columns were formatted to YYYY-MM-DD.

| Validation             |     Result |
| ---------------------- | ---------: |
| Numeric order dates    |       1587 |
| Blank order dates      |          0 |
| Numeric delivery dates |       1425 |
| Blank delivery dates   |        162 |
| Earliest order date    | 2026-08-01 |
| Latest order date      | 2026-11-30 |
| Earliest delivery date | 2026-08-01 |
| Latest delivery date   | 2026-12-02 |

Date validation formulas:

`=COUNT(E2:E1588)`

`=COUNTBLANK(E2:E1588)`

`=COUNT(H2:H1588)`

`=COUNTBLANK(H2:H1588)`

`=MIN(E2:E1588)`

`=MAX(E2:E1588)`

`=MIN(H2:H1588)`

`=MAX(H2:H1588)`

Eight sample order dates were compared with their original records and matched correctly.

Full date reconciliation against the SQL database remains pending.

### 3.7 Rating Cleaning

Ratings outside the range of 1–5 were replaced with blanks using:

`=IF(I2="","",IF(OR(I2<1,I2>5),"",I2))`

| Validation      | Before | After |
| --------------- | -----: | ----: |
| Numeric ratings |   1033 |  1024 |
| Blank ratings   |    554 |   563 |
| Invalid ratings |      9 |     0 |
| Valid ratings   |   1024 |  1024 |

Total invalid ratings corrected: 9.

No order records were removed because of invalid ratings.

## 4. Before-and-After Validation

| Validation                    | Before cleaning | After cleaning |
| ----------------------------- | --------------: | -------------: |
| Total orders                  |            1621 |           1587 |
| COUNT of order_value          |            1253 |           1587 |
| COUNTA of order_value         |            1615 |           1587 |
| Blank order values            |               6 |              0 |
| Negative numeric order values |               5 |              0 |
| Extra duplicate order IDs     |              21 |              0 |

### Before Cleaning Formulas

Total orders:

`=COUNTA(A2:A1622)`

Numeric order values:

`=COUNT(F2:F1622)`

Non-empty order values:

`=COUNTA(F2:F1622)`

Blank order values:

`=COUNTBLANK(F2:F1622)`

Negative numeric order values:

`=COUNTIF(F2:F1622,"<0")`

Extra duplicate order IDs:

`=COUNTA(A2:A1622)-ROWS(UNIQUE(A2:A1622))`

### After Cleaning Formulas

Total orders:

`=COUNTA(A2:A1588)`

Numeric order values:

`=COUNT(F2:F1588)`

Non-empty order values:

`=COUNTA(F2:F1588)`

Blank order values:

`=COUNTBLANK(F2:F1588)`

Negative order values:

`=COUNTIF(F2:F1588,"<0")`

Extra duplicate order IDs:

`=COUNTA(A2:A1588)-ROWS(UNIQUE(A2:A1588))`

## 5. Control Totals

All monetary values are in Indian rupees.

| Metric               |  Result |
| -------------------- | ------: |
| Total orders         |    1587 |
| Delivered orders     |    1425 |
| Cancelled orders     |     162 |
| Total order value    | 1383295 |
| Delivered revenue    | 1249809 |
| Cancelled value lost |  133486 |
| Mean order value     |  871.64 |
| Median order value   |     596 |

### Control Total Formulas

Total orders:

`=COUNTA(A2:A1588)`

Delivered orders:

`=COUNTIF(G2:G1588,"delivered")`

Cancelled orders:

`=COUNTIF(G2:G1588,"cancelled")`

Total order value:

`=SUM(F2:F1588)`

Delivered revenue:

`=SUMIF(G2:G1588,"delivered",F2:F1588)`

Cancelled value lost:

`=SUMIF(G2:G1588,"cancelled",F2:F1588)`

Mean order value:

`=ROUND(AVERAGE(F2:F1588),2)`

Median order value:

`=MEDIAN(F2:F1588)`

The mean and median were calculated using all clean orders.

## 6. City-by-Status PivotTable

| City          | Cancelled | Delivered | Total |
| ------------- | --------: | --------: | ----: |
| Guntur        |         3 |         3 |     6 |
| Hyderabad     |        68 |       575 |   643 |
| Vijayawada    |        41 |       346 |   387 |
| Visakhapatnam |        50 |       501 |   551 |
| Grand Total   |       162 |      1425 |  1587 |

PivotTable configuration:

- Rows: city
- Columns: status
- Values: Count of order_id

## 7. Reconciliation

### Raw Record Reconciliation

| Description              | Records |
| ------------------------ | ------: |
| Raw records              |    1621 |
| Extra duplicates removed |      21 |
| Quarantined records      |      13 |
| Expected clean records   |    1587 |
| Actual clean records     |    1587 |
| Difference               |       0 |

1621 - 21 - 13 = 1587

### Order Count Reconciliation

Total orders = Delivered orders + Cancelled orders

1587 = 1425 + 162

Difference: 0.

### Order Value Reconciliation

Total order value = Delivered revenue + Cancelled value lost

1383295 = 1249809 + 133486

Difference: 0.
## 8. Period-wise Control Totals

- Period 1: 2026-08-01 to 2026-09-30
- Period 2: 2026-10-01 to 2026-11-30
- Period classification is based on order_date.

| Metric | Period 1 | Period 2 | Overall | Difference |
|---|---:|---:|---:|---:|
| Total orders | 700 | 887 | 1587 | 0 |
| Delivered orders | 659 | 766 | 1425 | 0 |
| Cancelled orders | 41 | 121 | 162 | 0 |
| Total order value | 605568 | 777727 | 1383295 | 0 |
| Delivered revenue | 571318 | 678491 | 1249809 | 0 |
| Cancelled value lost | 34250 | 99236 | 133486 | 0 |
| Cancellation rate | 5.9% | 13.6% | 10.2% | N/A |

### Reconciliation

All six additive metrics reconcile with the overall control totals, with zero differences.

Cancellation rates are calculated independently for each period and rounded to one decimal place. They are not additive.

The cancellation rate increased by 7.7 percentage points between Period 1 and Period 2.


