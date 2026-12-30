# Business Problem Framing

# 1. Problem Question

Which stores, customer sign-up channels and store-type–channel combinations contributed to the increase in order cancellation rates between August–September 2026 and October–November 2026 across the BigBasket Telangana and Andhra Pradesh cluster?
## 2. Hypotheses

### H1: Store-level cancellation increase

- **Hypothesis:** Vijayawada Central experienced a higher cancellation rate in Period 2 compared with Period 1.
- **Columns:** store_code, store_name, order_date, status.
- **Test:** Compare the cancellation rates across both periods, applying the minimum 20-orders reliability rule.
- **Testability:** Testable using the available data.

### H2: App customer cancellation increase

- **Hypothesis:** Customers who signed up through the app had a higher order cancellation rate in Period 2 than in Period 1.
- **Columns:** customer_id, signup_channel, order_date, status.
- **Test:** Join the orders and customers tables and compare cancellation rates for app sign-up customers across both periods.
- **Testability:** Testable using the available data.
### H3: Guntur Brodipet cancellation performance

- **Hypothesis:** Guntur Brodipet had a higher cancellation rate than the overall cluster in Period 2.
- **Columns:** store_code, store_name, opening_date, order_date, status.
- **Test:** Calculate the store's Period 2 order count and cancellation rate. Compare it with the cluster rate only if the store meets the minimum 20-orders reliability rule.
- **Testability:** Testable descriptively, but a reliable performance comparison is not possible if the store has fewer than 20 orders.
### H4: Dark-store website cancellation increase

- **Hypothesis:** Dark-store orders from website sign-up customers had a higher cancellation rate in Period 2 than in Period 1.
- **Columns:** store_code, store_type, customer_id, signup_channel, order_date, status.
- **Test:** Join the orders, stores and customers tables. Filter for dark stores and website sign-up customers, then compare cancellation rates across both periods using the minimum 20-orders reliability rule.
- **Testability:** Testable using the available data.
### H5: Store manager responsibility

- **Hypothesis:** The Vijayawada Central store manager's operational decisions caused the increase in order cancellations.
- **Required columns:** manager_id, manager_decisions, cancellation_reason, store_code, order_date, status.
- **Test:** Compare documented managerial decisions with cancellation reasons and changes in cancellation performance.
- **Testability:** Not testable using the available data.
- **Reason:** The dataset does not contain manager information, operational decisions or cancellation reasons. Therefore, personal responsibility cannot be established.
