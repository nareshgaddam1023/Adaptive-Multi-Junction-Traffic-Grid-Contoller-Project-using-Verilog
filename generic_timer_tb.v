module generic_timer_tb;
    reg clk=0,reset;
    reg timer_start;
    reg [4-1:0] count_target_4; // counter width of 4 
    wire timer_done;
    
    always #5 clk = ~clk; // 10 ns clock period
    
    // Width of 4 Instantiate with generic_timer 
    generic_timer #(.COUNTER_WIDTH(4)) dut1 (
        .clk(clk),
        .reset(reset),
        .timer_start(timer_start),
        .count_target (count_target_4),
        .timer_done(timer_done)
        );
    
    initial begin
        reset = 1;
        // Test 1: Normal counting on the target
        timer_start = 1'b0; count_target_4 = 4'd7;
        repeat (2) @(posedge clk); 
        reset = 0; @(posedge clk);
        timer_start = 1'b1;
        @(posedge timer_done);
        $display("t=%0t : 4-bit timer done (target=%0d)", $time, count_target_4);
        timer_start = 1'b0;
        repeat (2) @(posedge clk);
        // Test 2: if count_target is 0
        count_target_4 = 8'd0;
        timer_start  = 1'b1;
    end

    initial begin
        $dumpfile("tb_generic_timer.vcd");$dumpvars(0, generic_timer_tb);
    end
    
endmodule
