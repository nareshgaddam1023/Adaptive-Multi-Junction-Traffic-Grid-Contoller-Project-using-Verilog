module generic_timer_tb;
reg clk=0,reset;
reg timer_start;
reg [COUNTER_WIDTH-1:0] COUNTER_WIDTH_4;
wire timer_done;

always #5 clk = ~clk; // 10 ns clock period

// Width of 4 Instantiate with generic_timer 
generic_timer #(.COUNTER_WIDTH(4)) dut1 (
    .clk(clk),
    .reset(reset),
    .timer_start(timer_start),
    .count_target (COUNTER_WIDTH_4),
    .timer_done(timer_done)
    );

    
endmodule
