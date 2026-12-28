`timescale 1ns/1ps

module junction_controller_tb;
    parameter COUNTER_WIDTH = 8;
    
    // Junction-A Timer target 
    parameter A_GREEN_TIME = 9;
    parameter A_YELLOW_TIME = 3;
    parameter A_RED_TIME = 2;
    parameter A_PED_TIME = 5;
    
    // Junction-B Timer target
    parameter B_GREEN_TIME  = 6;
    parameter B_YELLOW_TIME = 2;
    parameter B_RED_TIME    = 3;
    parameter B_PED_TIME    = 4;
    
    reg clk;
    reg reset;
    
    // Junction-A signals 
    reg Ped_request_A;
    reg Ped_grant_A;
    wire NS_green_A,NS_yellow_A,NS_red_A;
    wire EW_green_A,EW_yellow_A,EW_red_A;
    wire Ped_light_A;
    
    // Junction-B signals
    reg Ped_request_B;
    reg Ped_grant_B;
    wire NS_green_B,NS_yellow_B,NS_red_B;
    wire EW_green_B,EW_yellow_B,EW_red_B;
    wire Ped_light_B;
    
    initial clk=0;
    always #5 clk = ~clk;
    
    // Junction-A Instance 
    junction_controller #(
        .COUNTER_WIDTH(COUNTER_WIDTH),
        .GREEN_TIME(A_GREEN_TIME),
        .YELLOW_TIME(A_YELLOW_TIME),
        .RED_TIME(A_RED_TIME),
        .PED_TIME(A_PED_TIME)
    ) dut1 (.clk(clk),.reset(reset),.Ped_request(Ped_request_A),.Ped_grant(Ped_grant_A),.emergency_override (1'b0),.NS_green(NS_green_A),.NS_yellow(NS_yellow_A),.NS_red(NS_red_A),.EW_green(EW_green_A),.EW_yellow(EW_yellow_A),.EW_red(EW_red_A),.Ped_light(Ped_light_A));
    
    // Junction-B Instance 
    junction_controller #(
        .COUNTER_WIDTH(COUNTER_WIDTH),
        .GREEN_TIME(B_GREEN_TIME),
        .YELLOW_TIME(B_YELLOW_TIME),
        .RED_TIME(B_RED_TIME),
        .PED_TIME(B_PED_TIME)
    ) dut2 (.clk(clk),.reset(reset),.Ped_request(Ped_request_B),.Ped_grant(Ped_grant_B),.emergency_override (1'b0),.NS_green(NS_green_B),.NS_yellow(NS_yellow_B),.NS_red(NS_red_B),.EW_green(EW_green_B),.EW_yellow(EW_yellow_B),.EW_red(EW_red_B),.Ped_light(Ped_light_B));
    
    // task for reset and intitializing the values
    task automatic apply_reset; begin
        reset = 1'b1;
        Ped_request_A = 1'b0;
        Ped_grant_A = 1'b0;
        Ped_request_B = 1'b0;
        Ped_grant_B = 1'b0;
        repeat (2) @(posedge clk);
        @(negedge clk);
        reset = 1'b0;
    end
    endtask
        
    initial begin
        $dumpfile("junction_controller_waveform.vcd"); $dumpvars(0,junction_controller_tb);
        // Appling reset and running to get a normal full cycle
        apply_reset();
        // normal cycle phase (NS_GREEN -> NS_YELLOW -> ALL_RED_1 -> EW_GREEN -> EW_YELLOW -> ALL_RED_2)
        repeat (30) @(posedge clk);
        // Ped_request of Junction-A during NS_YELLOW and release before ALL_RED_1
        wait (NS_yellow_A == 1'b1);
        @(negedge clk);
        Ped_request_A = 1'b1;
        Ped_grant_A = 1'b1;
        $display("t=%0t => Ped_request_A requested during NS_YELLOW", $time);
        @(posedge clk);
        @(negedge clk); Ped_request_A = 1'b0;
        $display("t=%0t => Ped_request_A released early", $time);
        repeat (2) @(posedge clk);
        Ped_request_B = 1'b1;
        Ped_grant_B = 1'b1;
        $display("t=%0t => Ped_request_B requested during NS_YELLOW", $time);
        @(posedge clk);
        @(negedge clk); Ped_request_B = 1'b0;
        $display("t=%0t => Ped_request_B released early", $time);
        // Waiting through pedestrian crossing and next full cycle completion
        repeat (35) @(posedge clk);
        $display("t=%0t => junction_controller finished.", $time);
        $finish;
    end
endmodule
