# Adaptive-Multi-Junction-Traffic-Grid-Contoller-Project-using-Verilog
A parameterized, synthesizable Verilog RTL design for a coordinated two-junction (Junction-A & Junction-B) 4-way traffic control system. The system features green-wave offset synchronization, starvation-free shared pedestrian arbitration, traffic-density-based adaptive green timing, and a bounded-latency emergency override.

### Project Overview
  This project aims to design an adaptive traffic control system using Verilog HDL. It consists of two 4-way traffic junctions (Junction-A & Junction-B) that work together to improve traffic flow and safety. The system includes coordinated traffic signals, pedestrian request handling, and emergency vehicle priority.

### Objectives

  * **Deterministic 4-Way Phase Control:** Control North-South and East-West traffic signals using a Moore FSM. Enforced All-Red safety clearances between conflicting movements.
  * **Adaptive Green Timing:** Use configurable timers to manage different traffic signal phases respecting minimum and maximum bounds.
  * **Green-Wave Offset Synchronization:** Coordinate green signal timing between Junction A and Junction B to improve traffic flow.
  * **Starvation-Free Pedestrian Arbitration:** Use a shared pedestrian arbiter to handle requests from both junctions fairly.
  * **Emergency Override:** Ensure both junctions safely transition to an All-Red state during an emergency.

### System Architecture
  The planned system consists of the following modules:
  
  * **AMTGC_TOP** – Top-level module connecting all system components.
  * **junction_controller** – Controls traffic signal phases using a parameterized Moore FSM.
  * **generic_timer** – Independent timer module supporting configurable phase durations.
  * **green_wave_coordinator** – Coordinates green signal timing between the two junctions.
  * **pedestrian_arbiter** – Handles pedestrian requests from both junctions fairly.
  * **emergency_controller** – Manages emergency override and safe traffic transitions.

### Project Status

  **Task-1: System Architecture Planning (Completed)**
  * Defined the full multi-junction architecture, module hierarchy, and interfaces.
  * Defined the green-wave coordination mechanism, shared pedestrian arbitration and emergency override functionality.
  * Selected a single clock domain with synchronous reset and drafted a verification plan covering 15+ test scenarios.
    
  **Task-2: Parameterized RTL Module Design  (Completed)**
  * Designed the reusable **generic_timer** and parameterized Moore FSM **junction_controller** modules.
  * Implemented configurable phase timing, non-zero All-Red safety intervals, and pedestrian request handling.
  * Built dedicated testbenches and verified both modules through simulation.
