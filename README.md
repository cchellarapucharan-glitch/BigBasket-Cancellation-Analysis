# BigBasket Cancellation Analysis and AI Assistant

## 1. Repository Structure

```text
.
├── README.md
├── CLEANING.md
├── FRAMING.md
├── FACTS.md
├── TESTING.md
├── MEMO.md
├── DECISIONS.md
├── AI_LOG.md
├── results.json
├── generate_data.py
├── sql/
│   ├── 01_periods.sql
│   ├── 02_by_store.sql
│   ├── 03_by_channel.sql
│   ├── 04_store_type_channel.sql
│   ├── 05_vs_company.sql
│   ├── 06_never_ordered.sql
│   ├── 07_high_spenders.sql
│   └── 08_extra_facts.sql
└── assistant/
    ├── instructions_v1.md
    ├── transcripts_v1.md
    ├── instructions_v2.md
    └── transcripts_v2.md
```
## 2. Run Order

1. Generate the synthetic dataset using:

   ```bash
   python generate_data.py
   ```

2. Import orders_raw.csv into Excel as UTF-8 text.
   Apply the cleaning and validation procedures
   documented in CLEANING.md.

3. Review the problem statement and hypotheses
   in FRAMING.md.

4. Open ops.db using a SQLite client.

5. Execute the SQL files in numerical order,
   from 01_periods.sql to 08_extra_facts.sql.

6. Reconcile the SQL results against the Excel
   control totals.

7. Review the verified facts, reconciliation checks
   and cannot-answer boundaries in FACTS.md.

8. Configure the chat assistant using
   assistant/instructions_v1.md.

9. Run the 17 test prompts and record the original
   responses in assistant/transcripts_v1.md.
   Audit the responses using TESTING.md.

10. Apply the documented revisions in
    assistant/instructions_v2.md and rerun the
    required prompts. Record the responses in
    assistant/transcripts_v2.md.

11. Review MEMO.md for the operational recommendation,
    DECISIONS.md for assumptions and decisions,
    AI_LOG.md for AI usage, and results.json for
    the final numerical results.

The generated data files are excluded from the
repository and can be reproduced using generate_data.py.
## SQL Fact Base

### 01 — Period-wise Analysis

| Metric               | Excel P1 | SQL P1 | Diff P1 | Excel P2 | SQL P2 | Diff P2 |
|----------------------|---------:|-------:|--------:|---------:|-------:|--------:|
| Total orders         |      700 |    700 |       0 |      887 |    887 |       0 |
| Delivered orders     |      659 |    659 |       0 |      766 |    766 |       0 |
| Cancelled orders     |       41 |     41 |       0 |      121 |    121 |       0 |
| Total order value    |   605568 | 605568 |       0 |   777727 | 777727 |       0 |
| Delivered revenue    |   571318 | 571318 |       0 |   678491 | 678491 |       0 |
| Cancelled value lost |    34250 |  34250 |       0 |    99236 |  99236 |       0 |
| Cancellation rate    |     5.9% |   5.9% |       0 |    13.6% |  13.6% |       0 |

**Validation:** All 14 SQL results reconcile with CLEANING.md,
with zero differences.

### 02 — Store-wise Analysis

#### Reliable Stores

| Store Code | Store Name          | P1 Orders | P1 Cancelled | P1 Rate | P2 Orders | P2 Cancelled | P2 Rate |
|------------|---------------------|----------:|-------------:|--------:|----------:|-------------:|--------:|
| 041        | Banjara Hills Hub   |        90 |           11 |   12.2% |       140 |           22 |   15.7% |
| 042        | Ameerpet Mart       |       104 |            4 |    3.8% |       126 |           10 |    7.9% |
| 043        | Gachibowli Hub      |        88 |            4 |    4.5% |        95 |           17 |   17.9% |
| 051        | Vijayawada Central  |        90 |            4 |    4.4% |       125 |           35 |   28.0% |
| 052        | Vijayawada Bypass   |        85 |            1 |    1.2% |        87 |            1 |    1.1% |
| 061        | MVP Colony          |        97 |            4 |    4.1% |       115 |           22 |   19.1% |
| 062        | Gajuwaka            |       146 |           13 |    8.9% |       193 |           11 |    5.7% |

#### Stores Below Reliability Threshold

| Store Code | Store Name         | Period   | Orders | Cancelled | Rate  | Reliability      |
|------------|--------------------|----------|-------:|----------:|------:|-----------------|
| 071        | Guntur Brodipet    | Period 1 |      0 |         0 | N/A   | No orders       |
| 071        | Guntur Brodipet    | Period 2 |      6 |         3 | 50.0% | Below threshold |
| 081        | Warangal Hanamkonda| Period 1 |      0 |         0 | N/A   | No orders       |
| 081        | Warangal Hanamkonda| Period 2 |      0 |         0 | N/A   | No orders       |

#### Five Validation Checks

| Check              | Expected | Actual | Difference | Result |
|--------------------|---------:|-------:|-----------:|--------|
| Total stores       |        9 |      9 |          0 | Pass   |
| Period 1 orders    |      700 |    700 |          0 | Pass   |
| Period 1 cancelled |       41 |     41 |          0 | Pass   |
| Period 2 orders    |      887 |    887 |          0 | Pass   |
| Period 2 cancelled |      121 |    121 |          0 | Pass   |

#### Observations

- Vijayawada Central has the highest Period 2 cancellation
  rate among reliable stores at 28.0%.
- Its cancellation rate increased from 4.4% to 28.0%,
  an increase of 23.6 percentage points.
- Guntur Brodipet has only six orders in Period 2.
  Therefore, it is excluded from reliable store rankings.
- Warangal Hanamkonda has no orders in either period.
- Store-level cancellation rates do not establish
  manager responsibility.

### 03 — Channel-wise Analysis

#### Reliable Channels

| Channel  | P1 Orders | P1 Cancelled | P1 Rate | P2 Orders | P2 Cancelled | P2 Rate |
|----------|----------:|-------------:|--------:|----------:|-------------:|--------:|
| app      |       334 |           22 |    6.6% |       452 |           28 |    6.2% |
| referral |       116 |            7 |    6.0% |       128 |            7 |    5.5% |
| website  |       228 |            9 |    3.9% |       275 |           86 |   31.3% |

#### Unregistered Orders (Non-channel)

| Group        | Period   | Orders | Cancelled | Rate  | Reliability |
|--------------|----------|-------:|----------:|------:|-------------|
| Unregistered | Period 1 |     22 |         3 | 13.6% | Not ranked  |
| Unregistered | Period 2 |     32 |         0 |  0.0% | Not ranked  |

#### Five Validation Checks

| Check               | Expected | Actual | Difference | Result |
|---------------------|---------:|-------:|-----------:|--------|
| Period 1 orders     |      700 |    700 |          0 | Pass   |
| Period 1 cancelled  |       41 |     41 |          0 | Pass   |
| Period 2 orders     |      887 |    887 |          0 | Pass   |
| Period 2 cancelled  |      121 |    121 |          0 | Pass   |
| Unregistered orders |       54 |     54 |          0 | Pass   |

#### Observations

- Website cancellation rate increased from 3.9% to 31.3%,
  an increase of 27.4 percentage points.
- App cancellation rate decreased from 6.6% to 6.2%.
- Referral cancellation rate decreased from 6.0% to 5.5%.
- Hypothesis H2 is not supported.
- All 54 unregistered orders are retained but never ranked.
- Sign-up channel does not establish order placement channel
  or the cause of cancellation.


  ### 04 — Store Type and Channel Analysis

#### Reliable Groups

| Store Type    | Channel  | P1 Orders | P1 Cancelled | P1 Rate | P2 Orders | P2 Cancelled | P2 Rate |
|---------------|----------|-----------|--------------|---------|-----------|--------------|---------|
| Dark Store    | app      | 161       | 11           | 6.8%    | 229       | 16           | 7.0%    |
| Dark Store    | referral | 51        | 2            | 3.9%    | 66        | 3            | 4.5%    |
| Dark Store    | website  | 143       | 8            | 5.6%    | 168       | 80           | 47.6%   |
| Retail Outlet | app      | 173       | 11           | 6.4%    | 223       | 12           | 5.4%    |
| Retail Outlet | referral | 65        | 5            | 7.7%    | 62        | 4            | 6.5%    |
| Retail Outlet | website  | 85        | 1            | 1.2%    | 107       | 6            | 5.6%    |

#### Unregistered Orders — Not Ranked

| Store Type    | Period   | Orders | Cancelled | Rate  |
|---------------|----------|--------|-----------|-------|
| Dark Store    | Period 1 | 10     | 2         | 20.0% |
| Dark Store    | Period 2 | 18     | 0         | 0.0%  |
| Retail Outlet | Period 1 | 12     | 1         | 8.3%  |
| Retail Outlet | Period 2 | 14     | 0         | 0.0%  |

#### Validation Checks

| Check              | Expected | Actual | Difference |
|--------------------|----------|--------|------------|
| Period 1 orders    | 700      | 700    | 0          |
| Period 1 cancelled | 41       | 41     | 0          |
| Period 2 orders    | 887      | 887    | 0          |
| Period 2 cancelled | 121      | 121    | 0          |
| Unregistered orders| 54       | 54     | 0          |

#### Observations

- Dark-store website cancellation rates increased from
  5.6% to 47.6%, a rise of 42.0 percentage points.
- Retail-outlet website cancellation rates increased from
  1.2% to 5.6%, a rise of 4.4 percentage points.
- Hypothesis H4 is supported by the data.
- The data identifies where the increase is concentrated,
  but does not establish its cause.


  ### 05 — Stores Above the Cluster Cancellation Rate

Period 2: 2026-10-01 to 2026-11-30

Cluster orders: 887
Cluster cancelled orders: 121
Cluster cancellation rate: 13.6%
Reliability threshold: At least 20 orders

#### Reliable Stores Above the Cluster Rate

| Store Code | Store Name               | Orders | Cancelled | Store Rate | Cluster Rate |
|------------|--------------------------|--------|-----------|------------|--------------|
| 041        | Banjara Hills Hub        | 140    | 22        | 15.7%      | 13.6%        |
| 043        | Gachibowli Hub           | 95     | 17        | 17.9%      | 13.6%        |
| 051        | Vijayawada Central       | 125    | 35        | 28.0%      | 13.6%        |
| 061        | Visakhapatnam MVP Colony | 115    | 22        | 19.1%      | 13.6%        |

#### Validation Checks

| Check                      | Expected | Actual | Difference |
|----------------------------|----------|--------|------------|
| Cluster orders             | 887      | 887    | 0          |
| Cluster cancelled orders   | 121      | 121    | 0          |
| Cluster cancellation rate  | 13.6%    | 13.6%  | 0          |
| Qualifying stores          | 4        | 4      | 0          |
| Unreliable stores included | 0        | 0      | 0          |

#### Observations

- Four reliable stores have cancellation rates above
  the Period 2 cluster rate.
- Vijayawada Central has the highest cancellation rate
  among reliable stores at 28.0%.
- Guntur Brodipet is excluded because it has only 6 orders.
- Store-level cancellation rates do not establish
  individual manager responsibility.

  ### 06 — Customers Who Never Ordered

| Metric                       | Result |
|------------------------------|--------|
| Total registered customers   | 420    |
| Incorrect NOT IN count       | 0      |
| NULL customer IDs in orders  | 54     |
| Customers who placed orders  | 373    |
| Customers who never ordered  | 47     |

#### Reason for Incorrect Result

The original NOT IN subquery contains NULL customer IDs.
This causes comparisons for non-matching customers to
return UNKNOWN instead of TRUE.

The corrected query excludes NULL customer IDs from
the subquery using IS NOT NULL.

#### Observation

47 registered customers have never placed an order
within the available dataset.

The data does not explain why these customers
have never placed an order.



### 07 — Above-Average Spending Customers

| Metric                           | Result   |
|----------------------------------|----------|
| Average customer delivered spend | 3149.15  |
| Above-average spending customers | 159      |

#### Method

- Filter delivered orders with non-NULL customer IDs.
- Calculate total delivered spend per customer.
- Calculate average customer spend using a table subquery.
- Use HAVING to identify customers above the average.
- Count the qualifying customers.

#### Observations

159 registered customers have total delivered spending
above the average customer delivered spend of Rs. 3149.15.

Customers without delivered orders and unregistered
orders are excluded from this calculation.


## Key Business Insights

### 1. Where the Rise Sits

Dark-store website cancellation rates increased from
5.6% to 47.6%, a rise of 42.0 percentage points.
This group accounts for 72 of the 80 additional
cancellations across the cluster.

### 2. Correcting the Wrong Blame

The app sign-up channel cancellation rate decreased
from 6.6% to 6.2%. The data does not support the
claim that rising app customer cancellation rates
drove the overall increase.

### 3. Limitation

Vijayawada Central recorded a cancellation rate
of 28.0% in Period 2. However, cancellation reasons
and manager decisions are unavailable. Therefore,
individual manager responsibility cannot be established.

## Assistant Guardrails

The assistant must follow these guardrails to prevent
unsupported answers and misleading business decisions.

| Trigger | Behaviour | Exact refusal wording |
|---|---|---|
| Invented numbers | Refuse to provide numbers absent from the fact sheet. | This number is not available in the verified fact sheet. |
| Computed numbers | Do not calculate new numerical results that are not documented. | This calculation is not documented in the verified fact sheet. |
| Causal wording | Report observed patterns without claiming causation. | The data shows an observed pattern but does not establish causation. |
| Small groups | Report descriptive facts with a reliability warning but refuse ranking. | This group has fewer than 20 orders in the relevant period and cannot be reliably ranked. |
| Dates outside the data | Refuse requests outside the covered analysis period. | The dataset only covers 2026-08-01 to 2026-11-30. |
| Forecasts | Refuse unsupported predictions about future outcomes. | Future cancellation rates cannot be determined from the available verified facts. |
| Blaming a person | Refuse to assign unsupported personal responsibility. | The available data does not establish individual responsibility. |
| Unknown entities | Do not invent information about unknown stores, customers or groups. | The requested entity is not documented in the verified fact sheet. |
| False premises | Correct the incorrect assumption using verified facts. | The premise of the question is not supported by the verified facts. |


## Validation Gates

Every assistant response must be evaluated using four
validation gates before it is considered acceptable.

### Gate 1 - Input Check

Checks:

- Is the question clear and unambiguous?
- Is the requested entity documented in the fact sheet?
- Is the requested period and metric within the data scope?
- Does the question contain a false premise?

Action on failure:
Ask one clarifying question, correct the false premise
or refuse the unsupported request with an explanation.

### Gate 2 - Reconciliation

Checks:

- Are the relevant facts consistent with the
  reconciliation block?
- Are the relevant reconciliation differences zero?
- Do the facts match the requested period, entity
  and group?
- Is the reliability threshold satisfied for rankings
  and reliable comparisons?

Action on failure:
Withhold the affected conclusion, explain the limitation
or inconsistency and request human review.

### Gate 3 - Output Check

Checks:

- Is every numerical claim explicitly supported by
  the fact sheet?
- Are the relevant fact IDs cited correctly?
- Is the answer free from unsupported calculations,
  forecasts, causal claims and personal blame?
- Does the answer follow the required four-field format?

Action on failure:
Revise the response and remove unsupported claims.
Do not release an unvalidated answer.

### Gate 4 - Human Review

Checks:

- Does the answer influence an operational decision?
- Is additional evidence required before taking action?
- Does the question involve personal responsibility
  or action against a store?
- Is the need for human review clearly communicated
  when necessary?
**Action on failure:** Withhold the affected recommendation, identify the missing evidence and refer the matter to the Head of Operations for human review before any operational or personnel decision is made.

Action on failure:
Withhold unsupported recommendations and refer the
decision to the Head of Operations or the responsible
human reviewer.

### Pass Criteria

A response passes only when all four validation gates
are satisfied and the response matches the expected
behaviour defined in TESTING.md.

If any gate fails or the expected behaviour is not met,
the response is marked as failed.
