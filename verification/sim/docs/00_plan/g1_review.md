# G1 approver checklist

Use this checklist with the [design verification specification](dv_spec.md). Record the chosen option, reason, reviewers, date and disposition in Sections 3.4 and 14. Mark questions that depend on the as-built environment as pending until their evidence exists.

| Review item | Section |
|---|---|
| Is each in-scope feature assigned a method, and is each out-of-scope item explained? | 1.2, 2.4 |
| Does every verification level have an independent oracle with stated limitations? | 2.2, 8.1 |
| Are oracle qualification, required failure signatures and the machine verdict specified? | 8.2–8.4 |
| Can an engineer write a new testcase by changing only the test layer? | 4.2, 6.2, 7 |
| Do both options identify their reuse and tools, and is the choice recorded verbatim? | 3 |
| Do figures identify the DUT boundary, named blocks, directed connections, active/passive roles and internal taps? | 4.1 |
| Does each component describe its role and limitations and appear in a figure? | 4.3, 5 |
| Are widths, directions, clocks, resets and ownership documented? | 1.5, 4.6 |
| Is a standalone build and replay command proposed for each profile family? | 4.7, 7.6 |
| Does every assertion have a requirement, activity signal and reset rule? | 8.8 |
| Does the scoreboard require a drained queue and distinguish reset epochs? | 8.9 |
| Are code, functional, assertion and requirement targets, merges and exclusions specified? | 6.3 |
| Do all applicable branches have a command or a reason for pending execution? | 6.4 |
| Is requirement-to-check-to-bin traceability generated from the vplan? | 2.6 |
| Do design and measured status remain independently visible? | 9–12 |
| Are risks owned, and is the pilot budget acceptable? | 13, [pilot budget](pilot_budget.md) |
