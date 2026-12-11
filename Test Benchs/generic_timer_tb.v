`timescale 1ns/1ps

module generic_timer_tb;
    reg clk=0,reset;

    // For counter width of 4
    reg timer_start_4;
    reg [4-1:0] count_target_4;
    wire timer_done_4;
    wire [4-1:0] timer_count_4;

    // For counter width of 8
    reg timer_start_8;
    reg [8-1:0] count_target_8;
    wire timer_done_8;
    wire [8-1:0] timer_count_8;

    // For counter width of 12
    reg timer_start_12;
    reg [12-1:0] count_target_12;
    wire timer_done_12;
    wire [12-1:0] timer_count_12;

    always #5 clk = ~clk; // 10 ns clock period
    
    // Width of 4 Instantiate with generic_timer 
    generic_timer #(.COUNTER_WIDTH(4)) dut1 (
        .clk(clk),
        .reset(reset),
        .timer_start(timer_start_4),
        .count_target (count_target_4),
        .timer_done(timer_done_4),
        .timer_count(timer_count_4)
        );

    // Width of 8 Instantiate with generic_timer 
    generic_timer #(.COUNTER_WIDTH(8)) dut2 (
        .clk(clk),
        .reset(reset),
        .timer_start(timer_start_8),
        .count_target (count_target_8),
        .timer_done(timer_done_8),
        .timer_count(timer_count_8)
        );

    // Width of 12 Instantiate with generic_timer 
    generic_timer #(.COUNTER_WIDTH(12)) dut3 (
        .clk(clk),
        .reset(reset),
        .timer_start(timer_start_12),
        .count_target (count_target_12),
        .timer_done(timer_done_12),
        .timer_count(timer_count_12)
        );


    initial begin
        reset = 1; // on reset
        // Test 1 => Normal counting on the target
        timer_start_4 = 1'b0; timer_start_8 = 1'b0; timer_start_12 = 1'b0; // initializing the timer start
        count_target_4 = 4'd7; count_target_8 = 8'd15; count_target_12 = 12'd26; // setting target
        repeat (2) @(posedge clk); 
        reset = 0;  // releasing reset
        @(negedge clk);
        timer_start_4 = 1'b1; timer_start_8 = 1'b1; timer_start_12 = 1'b1; // timer starts

        // detects the timer done after competion of target cycles of all three parameter timers
        fork
        begin
        @(posedge timer_done_4);
        #1;
        $display("t=%0t => 4-bit timer done of target = %0d", $time, count_target_4);
        end
        begin
        @(posedge timer_done_8);
        #1;
        $display("t=%0t => 8-bit timer done of target = %0d ", $time, count_target_8);
        end
        begin
        @(posedge timer_done_12);
        #1;
        $display("t=%0t => 12-bit timer done of target = %0d ", $time, count_target_12);
        end
        join_none

        @(negedge clk);
        timer_start_4 = 1'b0; timer_start_8 = 1'b0; timer_start_12 = 1'b0; // timer stops
        repeat (3) @(posedge clk);

        // Test 2 => when count_target is 0
        count_target_4 = 4'd0; count_target_8 = 8'd0; count_target_12 = 12'd0;
        @(negedge clk);
        timer_start_4  = 1'b1; timer_start_8 = 1'b1; timer_start_12 = 1'b1;
        repeat (2) begin
        @(posedge clk);
        #1;
        $display("t=%0t => target=0: 4-bit timer=%b, 8-bit timer=%b, 12-bit timer=%b", $time, timer_done_4, timer_done_8, timer_done_12); // check wheather the timer_done is going high immediately or not
        end
        @(negedge clk);
        timer_start_4 = 1'b0; timer_start_8 = 1'b0; timer_start_12 = 1'b0;
        repeat (2) @(posedge clk);

        // Test 3 => Reset while timer is counting
        @(negedge clk);
        count_target_4 = 4'd6; count_target_8 = 8'd11; count_target_12 = 12'd17;
        timer_start_4  = 1'b1; timer_start_8  = 1'b1; timer_start_12  = 1'b1;
        repeat (2) @(posedge clk);
        #1;
        reset = 1'b1;
        @(posedge clk);
        #1;
        $display("t=%0t => mid-count reset check => timer_done=%b", $time, timer_done_4);
        $display("t=%0t => mid-count reset check => timer_done=%b", $time, timer_done_8);
        $display("t=%0t => mid-count reset check => timer_done=%b", $time, timer_done_12);
        @(negedge clk);
        reset   = 1'b0;
        @(negedge clk);
        timer_start_4 = 1'b0; timer_start_8 = 1'b0; timer_start_12 = 1'b0;
        repeat (3) @(posedge clk);
        $finish;
    end

    initial begin
        $dumpfile("tb_generic_timer.vcd");$dumpvars(0, generic_timer_tb);
    end    
endmodule