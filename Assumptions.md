This document describes the assumptions should considered during the development of the Adaptive Traffic Signal Controller. These assumptions contains design assumptions and corner-case decisions made across the project so that any reviewer can follow how the RTL is expected to behave.

### Task-1 System Architecture & Interface
The initial traffic signal controller is designed using Verilog HDL. The controller operates using a clock and reset signal and follows a predefined sequence of traffic light transitions.
* The system operates using a common clock.
* An active-high reset signal is used to initialize the controller to its default state.
* The controller follows a predefined sequence of traffic light operations.
* Conflicting traffic directions (North-South vs. East-West) are not allowed to receive green signals simultaneously without passing through a non-zero All-Red interval (RED_TIME > 0).
  
### Task-2 Parameterized Junction controller and Generic Timer
This task introduces a reusable generic timer and a junction controller to manage traffic signal timing.
* The generic timer is reusable for different timing requirements.
* Timer values are configurable through parameters
* **count_target == 0** When count_target is set to 0, the timer treats zero cycles as immediately satisfied timer_done assert right away without wrapping around the full counter width, preventing a 16-bit counter from counting through 65535 cycles unexpectedly.
* North-South and East-West traffic operate according to predefined timing sequences.
* An all-red interval is provided between conflicting traffic phases.
* **Pedestrian Request During Yellow Phase:**
  * A pedestrian crossing request arriving during a yellow phase (NS_YELLOW or EW_YELLOW) or green phase is latched in a pending flag (pedestrian_pending / ped_pending) so it is not lost when the phase ends.
  * While PEDESTRIAN is active, both NS_red and EW_red remain asserted 1 to protect crossing pedestrians.
* **Separation of Timer and FSM:** generic_timer handles cycle counting as a standalone module, while junction_controller selects counter_Target and pulses start based on state transitions—avoiding duplicated counter logic inside the FSM.
