module amtgc_top(
     parameter COUNTER_WIDTH = 16,
     // Junction A timing parameters
     parameter [COUNTER_WIDTH-1:0] A_GREEN_TIME = 9,
     parameter [COUNTER_WIDTH-1:0] A_YELLOW_TIME = 3,
     parameter [COUNTER_WIDTH-1:0] A_RED_TIME = 2,
     parameter [COUNTER_WIDTH-1:0] A_PED_TIME = 5,
     // Junction B timing parameters (different configuration compared to A)
     parameter [COUNTER_WIDTH-1:0] B_GREEN_TIME = 6,
     parameter [COUNTER_WIDTH-1:0]B_YELLOW_TIME = 2,
     parameter [COUNTER_WIDTH-1:0] B_RED_TIME = 3,
     parameter [COUNTER_WIDTH-1:0] B_PED_TIME = 4,
     // Green-wave coordination timing (cycles after Junction A NS_green starts)
     parameter [COUNTER_WIDTH-1:0]   GW_OFFSET_MIN = 2,
     parameter [COUNTER_WIDTH-1:0]   GW_OFFSET_MAX = 10
)(
     input clk,reset,
     input Ped_request_A,Ped_request_B,
     input emergency_override,
     // Junction-A outputs
     output reg NS_green_A,NS_yellow_A,NS_red_A,
     output reg EW_green_A,EW_yellow_A,EW_red_A,
     output reg Ped_light_A,
     output reg Ped_grant_A,
     // Junction-B outputs
     output reg NS_green_B,NS_yellow_B,NS_red_B,
     output reg EW_green_B,EW_yellow_B,EW_red_B,
     output reg Ped_light_B,
     output reg Ped_grant_B,
     output reg  emerg_all_red_active,
     output reg  [COUNTER_WIDTH-1:0] gw_offset_cycles, // green wave coordinator waiting cycles
     output reg  gw_in_window
);
     

     wire junc_reset_A = reset | emerg_hold_q;
     wire junc_reset_B = reset | emerg_hold_q;
     
     // Pedestrian Arbiter
     wire arb_req_A = Ped_req_A & ~junc_reset_A;
     wire arb_req_B = Ped_req_B & ~junc_reset_B;
     
     ped_arbiter u_ped_arbiter (
     .clk     (clk),
     .reset   (reset),
     .req_a   (arb_req_A),
     .req_b   (arb_req_B),
     .busy_a  (Ped_light_A_raw),
     .busy_b  (Ped_light_B_raw),
     .grant_a (Ped_grant_A),
     .grant_b (Ped_grant_B)
);

     // Emergency Override
     reg emerg_hold_q;
     always @(posedge clk) begin
          if (reset) begin
               emerg_hold_q         <= 1'b0;
               emerg_all_red_active <= 1'b0;
          end
          else if (emergency_override) begin
               emerg_hold_q         <= 1'b1;
               emerg_all_red_active <= 1'b1;
          end
          else begin
               emerg_hold_q <= 1'b0;
               emerg_all_red_active <= 1'b0;
          end
     end
     
     // Junction-A Junction Controller Instance
     wire NS_green_A_raw, NS_yellow_A_raw, NS_red_A_raw;
     wire EW_green_A_raw, EW_yellow_A_raw, EW_red_A_raw;
     wire Ped_light_A_raw;
     
     junction_controller #(
          .COUNTER_WIDTH (COUNTER_WIDTH),
          .GREEN_TIME (A_GREEN_TIME),
          .YELLOW_TIME (A_YELLOW_TIME),
          .RED_TIME (A_RED_TIME),
          .PED_TIME (A_PED_TIME)
     ) junction_A_instance (
          .clk (clk),
          .reset (junc_reset_A),
          .Ped_request (Ped_req_A),
          .Ped_grant (Ped_grant_A),
          .NS_green (NS_green_A_raw),
          .NS_yellow (NS_yellow_A_raw),
          .NS_red (NS_red_A_raw),
          .EW_green (EW_green_A_raw),
          .EW_yellow (EW_yellow_A_raw),
          .EW_red (EW_red_A_raw),
          .Ped_light (Ped_light_A_raw)
     )
     
     // Junction-B Junction Controller Instance
     wire NS_green_B_raw, NS_yellow_B_raw, NS_red_B_raw;
     wire EW_green_B_raw, EW_yellow_B_raw, EW_red_B_raw;
     wire Ped_light_B_raw;
     
     junction_controller #(
          .COUNTER_WIDTH (COUNTER_WIDTH),
          .GREEN_TIME (B_GREEN_TIME),
          .YELLOW_TIME (B_YELLOW_TIME),
          .RED_TIME (B_RED_TIME),
          .PED_TIME (B_PED_TIME)
     ) junction_B_instance (
          .clk (clk),
          .reset (junc_reset_B),
          .Ped_request (Ped_req_B),
          .Ped_grant (Ped_grant_B),
          .NS_green (NS_green_B_raw),
          .NS_yellow (NS_yellow_B_raw),
          .NS_red (NS_red_B_raw),
          .EW_green (EW_green_B_raw),
          .EW_yellow (EW_yellow_B_raw),
          .EW_red (EW_red_B_raw),
          .Ped_light (Ped_light_B_raw)
     )
     
     // Safe Output Masking During Emergency Override
     // Junction-A outputs
     assign NS_green_A  = emerg_all_red_active ? 1'b0 : NS_green_A_raw;
     assign NS_yellow_A = emerg_all_red_active ? 1'b0 : NS_yellow_A_raw;
     assign NS_red_A    = emerg_all_red_active ? 1'b1 : NS_red_A_raw;
     assign EW_green_A  = emerg_all_red_active ? 1'b0 : EW_green_A_raw;
     assign EW_yellow_A = emerg_all_red_active ? 1'b0 : EW_yellow_A_raw;
     assign EW_red_A    = emerg_all_red_active ? 1'b1 : EW_red_A_raw;
     assign Ped_light_A = emerg_all_red_active ? 1'b0 : Ped_light_A_raw;
     
     // Junction-B outputs
     assign NS_green_B  = emerg_all_red_active ? 1'b0 : NS_green_B_raw;
     assign NS_yellow_B = emerg_all_red_active ? 1'b0 : NS_yellow_B_raw;
     assign NS_red_B    = emerg_all_red_active ? 1'b1 : NS_red_B_raw;
     assign EW_green_B  = emerg_all_red_active ? 1'b0 : EW_green_B_raw;
     assign EW_yellow_B = emerg_all_red_active ? 1'b0 : EW_yellow_B_raw;
     assign EW_red_B    = emerg_all_red_active ? 1'b1 : EW_red_B_raw;
     assign Ped_light_B = emerg_all_red_active ? 1'b0 : Ped_light_B_raw;
endmodule 
