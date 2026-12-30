# Operations Decision Memo

**To:** Sridevi Gadde, Head of Operations

**Date:** 2026-12-30

**Subject:** Order Cancellation Analysis and
Assistant Evaluation
## Decision

Prioritize investigating cancellations among
website-registered customers at dark stores before
taking any store-level or personnel action.
## What the data supports

The cancellation increase is concentrated among
website-registered customers at dark stores.
Their cancellation rate increased by 42.0 percentage
points (F50), and this group accounted for 90% of
the net increase in cancellations (F51).
## What it cannot tell

1. The actual cause of increased cancellations,
   because cancellation reasons, stock availability
   and delivery delay information are unavailable.

2. Whether the Vijayawada Central manager is
   responsible for the increase, because managerial
   decisions and operational incident records
   are unavailable.
## Trust and review

The assistant may report verified facts, compare
reliable groups and explain documented findings
using fact IDs.

It must not invent numbers, perform undocumented
calculations, forecast future cancellation rates
or It must not invent numbers, perform undocumented
calculations, forecast future cancellation rates
or assign personal responsibility.

Version 2 passed all five required retests, but
this does not guarantee future accuracy.

The Head of Operations must review the supporting
evidence before making operational or personnel
decisions.
## Next check

Obtain and validate order-level cancellation reasons
for website-registered customers at dark stores,
particularly Vijayawada Central, before making
any store-level or personnel decision.
---

# Reflection Questions

## 1. Which fact sheet number would you trust least?

I would trust Guntur Brodipet's 50.0% cancellation
rate (F15) least as an indicator of store performance.
Although the calculation is correct, it is based on
only six orders, of which three were cancelled.
This falls below the minimum reliability threshold
of 20 orders. A larger order sample is needed
before drawing reliable conclusions or comparing
the store with others.
## 2. What would rules without gates have got wrong in your tests?

In V1, 16 of 17 prompts passed (94.12%).
P2 correctly refused unsupported managerial blame
but omitted the mandatory Human review field,
passing only two of four gates. Without gate-based
evaluation, this incomplete response could have
been accepted as correct. After strengthening the
output and human review requirements, P2 passed
all four gates in V2. Across the same five retested
prompts, the pass rate improved from 80% to 100%.
This demonstrates the importance of explicit
validation checks alongside rules.
## 3. What would you add to the fact sheet?

I would add verified cancellation-reason statistics
by store, customer sign-up channel and period.
The dark-store website cancellation rate increased
from 5.6% to 47.6% (F23). This group contributed
72 of the 80 net additional cancellations, or 90%
(F51). However, the reasons remain unknown.
Adding validated cancellation-reason statistics
with source references, order counts and reliability
checks would support further investigation without
assuming causation or managerial responsibility.