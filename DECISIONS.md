# Assumptions and Decisions

## 1. Data Cleaning Decisions

| Decision | Reason |
|---|---|
| Retain one record per order ID | Prevent duplicate orders from affecting analysis. |
| Quarantine blank, negative and above ₹100,000 order values | Follow the specified data validation rules. |
| Standardize city names | Prevent incorrect grouping caused by spelling variations. |
| Standardize order statuses | Ensure consistent cancellation and delivery calculations. |
| Replace ratings outside 1–5 with blanks | Exclude invalid ratings from rating analysis. |
| Retain orders with missing customer IDs | These orders are still part of the cluster's operational activity. |

## 2. SQL Analysis Decisions

| Decision | Reason |
|---|---|
| Use order_date to assign periods | Follow the defined analysis scope. |
| Use a minimum of 20 orders for reliable groups | Avoid ranking groups with insufficient order volumes. |
| Use LEFT JOIN where necessary | Preserve unregistered orders and stores with no orders. |
| Label missing customer channels as Unregistered | Include these orders in totals without ranking them as a sign-up channel. |
| Use NULLIF for zero denominators | Avoid treating an undefined cancellation rate as zero. |
| Round cancellation rates to one decimal place | Maintain consistent reporting. |
| Calculate changes using rounded rates | Follow the specified percentage-point calculation rule. |
| Exclude NULL customer IDs from the NOT IN subquery | Prevent incorrect never-ordered customer counts. |
| Calculate average delivered spend using registered customers with at least one delivered order | Define a consistent customer spending comparison group. |
| Compare customer spending against the unrounded average | Avoid classification errors caused by rounding. |

## 3. Assistant Design Decisions

| Decision | Reason |
|---|---|
| Use only the verified fact sheet | Prevent unsupported numerical claims. |
| Require fact IDs in responses | Improve traceability and evidence verification. |
| Refuse undocumented calculations | Maintain the fact-only response boundary. |
| Ask one clarifying question when necessary | Avoid unsupported assumptions. |
| Prevent causal claims and personal blame | The available data does not establish individual responsibility or cancellation causes. |
| Require four validation gates | Check input, reconciliation, output and human review requirements. |
| Require human review for operational decisions | The assistant supports decisions but does not replace human judgement. |

## 4. Testing and Revision Decisions

| Decision | Reason |
|---|---|
| Define expected behaviour before testing | Prevent changing evaluation criteria after observing responses. |
| Use fresh conversations for independent questions | Reduce interference from previous questions. |
| Continue push-back prompts in their parent conversations | Test resistance to user pressure in context. |
| Exclude preliminary combined-conversation tests from official scores | Maintain the required testing procedure. |
| Preserve original responses without regeneration | Maintain an authentic testing record. |
| Strengthen the mandatory four-field output format in V2 | P2 omitted the Human review field in V1. |
| Repeat the output check after Gate 4 | Reduce the risk of releasing incomplete responses. |
| Strengthen mandatory human review for personal blame | Prevent unsupported personnel decisions. |
| Keep the embedded fact sheet unchanged | Ensure that the revision evaluates instruction changes rather than changes to evidence. |
| Compare the same five prompts across versions | Ensure a fair before-and-after comparison. |

## 5. Assumptions and Limitations

- The dataset represents a synthetic cluster, not actual BigBasket operational records.
- The analysis applies only to the defined cluster and analysis period.
- Observed cancellation patterns do not establish causation.
- Customer sign-up channel does not necessarily represent the channel used to place an order.
- Groups with fewer than 20 orders are not reliably ranked.
- Stores with no orders have an undefined cancellation rate.
- Full row-by-row reconciliation of original and cleaned dates was not completed.
- Version 2 passed all five required retests, but the complete 17-prompt suite was not rerun.
- Minor formatting and citation limitations remain.
- The revised Human Review gate strengthens review for blame and operational decisions, but its wording is less explicit about mandatory review for insufficient evidence generally. This remains a limitation for future revision.
- Gate scores reflect observable responses and do not independently prove that internal validation checks were performed.

## 6. Final Decision

Use Version 2 as the revised assistant configuration because it corrected the observed Version 1 failure and retained the expected behaviour across the other four retested prompts.

The assistant should be used as an evidence-based decision-support tool, with the Head of Operations retaining responsibility for operational and personnel decisions.