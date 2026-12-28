This document describes the assumptions should considered during the development of the Adaptive Multi-Junction Traffic Grid Controller. These assumptions contains design assumptions and corner-case decisions made across the project so that any reviewer can follow how the RTL is expected to behave.

### Task-1 — System Architecture & Interface Assumptions
  The initial traffic signal controller is designed using Verilog HDL. The controller operates using a clock and reset signal and follows a predefined sequence of traffic light transitions.
  * The system operates using a common clock.
  * An active-high reset signal is used to initialize the controller to its default state.
  * The controller follows a predefined sequence of traffic light operations.
  * Conflicting traffic directions (North-South vs. East-West) are not allowed to receive green signals simultaneously without passing through a non-zero All-Red interval (RED_TIME > 0).
  
### Task-2 — Parameterized Junction controller and Generic Timer Assumptions
This task introduces a reusable generic timer and a junction controller to manage traffic signal timing.
  * The generic timer is reusable for different timing requirements.
  * Timer values are configurable through parameters
  * **count_target == 0** When count_target is set to 0, the timer treats zero cycles as immediately satisfied timer_done assert right away without wrapping around the full counter width, preventing a 16-bit counter from counting through 65535 cycles unexpectedly.
  * North-South and East-West traffic operate according to predefined timing sequences.
  * An all-red interval is provided between conflicting traffic phases.
  * **Pedestrian Request During Yellow P
  * hase:**
    * A pedestrian crossing request arriving during a yellow phase (NS_YELLOW or EW_YELLOW) or green phase is latched in a pending flag (pedestrian_pending / ped_pending) so it is not lost when the phase ends.
    * While PEDESTRIAN is active, both NS_red and EW_red remain asserted 1 to protect crossing pedestrians.
  * **Separation of Timer and FSM:** generic_timer handles cycle counting as a standalone module, while junction_controller selects counter_Target and pulses start based on state transitions—avoiding duplicated counter logic inside the FSM.

### Task-3 — System Integration Assumptions
This task integrates the individual modules developed in the previous tasks into a complete Adaptive Multi-Junction Traffic Grid Controller (AMTGC). The system consists of two independent traffic junctions Junction A and Junction B, which are controlled using separate instances of the same junction_controller module.
**Top-level and Generic Timer Integration:**
  Both junction controllers operate using the common system clock. The reset strategy established in Task 1 will be maintained throughout thia task  to ensure consistent initialization of all FSMs, timers and arbitration logic. Reset initializes the system into its defined initial condition. Emergency override is handled separately and must not change or conflict with the existing reset strategy.
  * Junction A and Junction B use different parameter values.
  * Each junction has its own generic_timer instance.
  * Both junctions share a common system clock and reset.
  * All module instantiations use named port connections.

**Pedestrian Arbitration:**
  A centralized ped_arbiter module is used to handle pedestrian requests from both junctions. Round-robin arbitration is selected to provide fair access when both junctions request pedestrian service simultaneously.
  * Pedestrian requests from both junctions are handled by a centralized ped_arbiter module.
  * Round-robin arbitration is used to ensure fairness.
  * When both junctions request pedestrian service simultaneously, one junction receives priority.
  * After a successful grant, priority changes to the other junction.
  * Requests remain pending until they are acknowledged or serviced.
  * Neither junction should experience starvation.
  * The arbiter communicates only through request, grant and any required acknowledgement signals.
  * The arbiter does not access internal junction FSM states.

**Green-Wave Coordination:**
  Green-wave coordination is implemented between Junction A and Junction B to improve traffic flow. Junction A acts as the reference junction, while Junction B's North-South green phase is coordinated with Junction A's corresponding green phase.
  * Junction A acts as the reference junction.
  * Junction B follows Junction A's North-South green phase.
  * Junction B must start its North-South green phase within the timing window specified in Task 1.Green-wave timing is measured using simulation clock cycles.
  * The timing requirement must be verified through the integration testbench.

**Emergency Override:**
  A system-wide emergency_override input is introduced at the top-level module. When this signal is asserted, both junction controllers must interrupt normal operation and transition into an all-red condition.
  * **Decoupled `emergency_override` port on `junction_controller`:** Added input wire emergency_override to `junction_controller` instead of OR-ing the top-level override into the reset pin. Preserves the Task 1 synchronous reset strategy strictly for system resets, keeps each junction's internal FSM synchronized with the top-level all-red output mask via a dedicated EMERGENCY_ALL_RED recovery state, and ensures clean recovery when the override is deasserted.
  * **Emergency override latency (0-cycle mask / 1-cycle registered status):** Combinational masking in amtgc_top forces all-red outputs immediately (0 cycles) when emergency_override is asserted, while Emerg_all_red_active registers on the next rising clock edge (1 cycle) and holds the mask for 1 extra cycle after deassertion. 
  * A common emergency_override input controls both junctions.
  * Emergency override has priority over normal traffic operation.
  * Both junctions must enter the all-red condition within the documented maximum number of clock cycles.
  * Both junctions remain all-red while emergency_override is active
  * After emergency_override is deasserted, both junctions enter a defined safe recovery sequence.

**Integration-Level Verification:**
  A dedicated integration testbench is developed to verify the complete AMTGC system rather than testing individual modules independently. The testbench covers simultaneous junction operation, repeated pedestrian requests, fair arbitration, green-wave timing and emergency override behavior.
  * A dedicated integration-level testbench verifies the complete AMTGC system.
  * Both junctions are tested simultaneously.
  * Repeated simultaneous pedestrian requests are generated.
  * Round-robin fairness is verified through simulation.
  * Green-wave timing is measured and checked against the Task 1 requirement.
  * Emergency override is tested during normal operation and active pedestrian operation.
  * Safe recovery after emergency deactivation is verified.

**Timing Parameters:**
  * Junction A and Junction B use different configurable timing parameters.
  * Green-wave minimum and maximum delays follow Task 1 specifications.
  * All timing requirements are verified through simulation.
