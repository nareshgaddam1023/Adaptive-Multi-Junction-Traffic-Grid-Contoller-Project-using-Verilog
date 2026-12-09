module generic_timer_tb;
reg clk=0,reset;
reg timer_start;
reg [COUNTER_WIDTH-1:0] count_target_4;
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
    timer_start = 1'b0; count_target_4 = 4'd7;
    repeat (2) @(posedge clk); 
    reset = 1'b0; @(posedge clk);
    
    end

    initial begin
     $dumpfile("tb_generic_timer.vcd");$dumpvars(0, tb_generic_timer);
    end
endmodule
