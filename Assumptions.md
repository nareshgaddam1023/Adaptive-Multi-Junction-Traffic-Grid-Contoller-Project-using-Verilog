This document describes the assumptions should considered during the development of the Adaptive Traffic Signal Controller. These assumptions contains design assumptions and corner-case decisions made across the project so that any reviewer can follow how the RTL is expected to behave.
### Task-1 System Architecture & Interface
The initial traffic signal controller is designed using Verilog HDL. The controller operates using a clock and reset signal and follows a predefined sequence of traffic light transitions.
* The system operates using a common clock.
* An active-high reset signal is used to initialize the controller to its default state.
* The controller follows a predefined sequence of traffic light operations.
* Conflicting traffic directions (North-South vs. East-West) are not allowed to receive green signals simultaneously without passing through a non-zero All-Red interval (RED_TIME > 0).
### Task-2 Parameterized Junction controller and Generic Timer
This task introduces a reusable generic timer and a junction controller to manage traffic signal timing.
