This checklist tracks the development, testing and verification activities completed during the Adaptive Multi Grid Traffic Signal Controller project

### Task-1 — System Architecture and Interface
- [x] Designed the overall architecture for the two-junction traffic control system
- [x] Prepared the top-level system block diagram
- [x] Defined the interfaces of all planned modules
- [x] Identified the purpose and responsibility of each module
- [x] Planned the shared pedestrian arbitration mechanism
- [x] Defined the pedestrian request handling and fairness strategy
- [x] Planned the green-wave coordination between Junction A and Junction B
- [x] Defined the system-wide emergency override behavior
- [x] Selected and documented the clocking strategy and reset strategy
- [x] Prepared a verification plan containing at least 15 test scenarios
- [x] Documented the initial system assumptions and requirements

### Task-2 — Parameterized Junction Controller and Generic Timer Rtl design and testbench
- [x] Developed the reusable generic_timer.v module
- [x] Developed the parameterized junction_controller.v module
- [x] Implemented the Moore FSM for traffic signal control
- [x]  Defined parameters for configurable traffic signal timings
- [x]  Implemented the required traffic signal phases
- [x]  Implemented the all-red safety interval between conflicting directions
- [x]  Integrated the generic timer with the junction controller
- [x]  Ensured timer logic was not duplicated inside the FSM
- [x]  Included default cases in FSM and combinational case statements
- [x]  Handled the count_target = 0 condition
- [x]  Handled reset during timer operation
- [x]  Ensured pedestrian requests during the yellow phase were handled correctly
- [x]  Created a standalone generic timer testbench
- [x]  Verified the timer using at least three different parameter values
- [x]  Created a standalone junction controller testbench
- [x]  Verified the complete traffic signal sequence
- [x]  Captured the required simulation waveforms

### Task-3 — System Integration, Green Wave Coordination and Pedestrian Arbitration
**Top-level and Generic Timer Integration:**
- [ ] Created amtgc_top module
- [ ] Replaced the temporary Task 2 top-level design
- [ ] Instantiated Junction A controller
- [ ] Instantiated Junction B controller
- [ ] Used different parameter values for both junctions
- [ ] Connected common clock and reset
- [ ] Used named port connections for all module instantiations
- [ ] Maintained separate RTL files
- [ ] Integrated generic_timer into Junction A
- [ ] Integrated generic_timer into Junction B
- [ ] Verified timer expiration and reset

**Pedestrian Arbitration:**
- [ ] Created ped_arbiter module
- [ ] Connected requests from both junctions
- [ ] Implemented round-robin arbitration
- [ ] Verified simultaneous pedestrian requests
- [ ] Verified only the selected junction receives a grant
- [ ] Verified priority alternation
- [ ] Tested repeated simultaneous requests
- [ ] Verified no starvation
- [ ] Verified arbiter independence from junction FSM states

**Green-Wave Coordination:**
- [ ] Implemented green-wave coordination
- [ ] Connected Junction A NS green reference
- [ ] Connected coordination logic to Junction B
- [ ] Verified Junction B NS green activation
- [ ] Measured actual green-wave delay in simulation
- [ ] Captured green-wave waveform

**Emergency Override:**
- [ ] Added emergency_override input to amtgc_top
- [ ] Implemented emergency priority
- [ ] Verified both junctions enter all-red
- [ ] Measured emergency response time
- [ ] Verified all-red condition remains active
- [ ] Tested emergency during pedestrian operation
- [ ] Verified safe recovery after emergency release

