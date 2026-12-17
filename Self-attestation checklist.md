This checklist tracks the development, testing and verification activities completed during the Adaptive Multi Grid Traffic Signal Controller project

### Task-1 — System Architecture and Interface
- [x] Designed the overall architecture for the two-junction traffic control system.
- [x] Prepared the top-level system block diagram.
- [x] Defined the interfaces of all planned modules.
- [x] Identified the purpose and responsibility of each module.
- [x] Planned the shared pedestrian arbitration mechanism.
- [x] Defined the pedestrian request handling and fairness strategy.
- [x] Planned the green-wave coordination between Junction A and Junction B.
- [x] Defined the system-wide emergency override behavior.
- [x] Selected and documented the clocking strategy and reset strategy.
- [x] Prepared a verification plan containing at least 15 test scenarios.
- [x] Documented the initial system assumptions and requirements.

### Task-2 — Parameterized Junction Controller and Generic Timer Rtl design and testbench
- [x] Developed the reusable generic_timer.v module.
- [x] Developed the parameterized junction_controller.v module.
- [x] Implemented the Moore FSM for traffic signal control.
- [x]  Defined parameters for configurable traffic signal timings.
- [x]  Implemented the required traffic signal phases.
- [x]  Implemented the all-red safety interval between conflicting directions.
- [x]  Integrated the generic timer with the junction controller.
- [x]  Ensured timer logic was not duplicated inside the FSM.
- [x]  Included default cases in FSM and combinational case statements.
- [x]  Handled the count_target = 0 condition.
- [x]  Handled reset during timer operation.
- [x]  Ensured pedestrian requests during the yellow phase were handled correctly.
- [x]  Created a standalone generic timer testbench.
- [x]  Verified the timer using at least three different parameter values.
- [x]  Created a standalone junction controller testbench.
- [x]  Verified the complete traffic signal sequence.
- [x]  Captured the required simulation waveforms.

### Task-3 — System Integration
