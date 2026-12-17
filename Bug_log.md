This document records the issues identified during different stages of project development and the actions taken to resolve them.

### Task-1 — Architecture & Planning
Task 1 mainly focused on understanding the project requirements and planning the overall design. 
So, No major technical bugs were encountered during this task.

### Task-2 — Generic Timer and Junction Controller RTL and testbenchs
This task involved developing the generic timer and junction controller using Verilog HDL.

| Bug ID | Issue Identified | Solution | Status |
| :--- | :--- | :--- | :--- |
| BUG-01 | Timer was not stopping at the expected count | Corrected the terminal count condition | Resolved |
| BUG-02 | Some signal transitions were not appearing correctly | Corrected the timing and transition conditions | Resolved |
| BUG-03 | Yellow signal duration was incorrect | Corrected the timing configuration | Resolved |
| BUG-04 | Timer was not counting correctly | Corrected the timer counting and reset conditions | Resolved |
