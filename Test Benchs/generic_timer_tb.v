module generic_timer_tb;
    reg clk=0,reset;

    // For counter width of 4
    reg timer_start_4;
    reg [4-1:0] count_target_4;
    wire timer_done_4;

    // For counter width of 8
    reg timer_start_8;
    reg [8-1:0] count_target_8;
    wire timer_done_8;

    // For counter width of 12
    reg timer_start_12;
    reg [12-1:0] count_target_12;
    wire timer_done_12;

    always #5 clk = ~clk; // 10 ns clock period
    
    // Width of 4 Instantiate with generic_timer 
    generic_timer #(.COUNTER_WIDTH(4)) dut1 (
        .clk(clk),
        .reset(reset),
        .timer_start(timer_start_4),
        .count_target (count_target_4),
        .timer_done(timer_done_4)
        );

    // Width of 8 Instantiate with generic_timer 
    generic_timer #(.COUNTER_WIDTH(8)) dut2 (
        .clk(clk),
        .reset(reset),
        .timer_start(timer_start_8),
        .count_target (count_target_8),
        .timer_done(timer_done_8)
        );

    // Width of 12 Instantiate with generic_timer 
    generic_timer #(.COUNTER_WIDTH(12)) dut3 (
        .clk(clk),
        .reset(reset),
        .timer_start(timer_start_12),
        .count_target (count_target_12),
        .timer_done(timer_done_12)
        );


    // for width of 4
    initial begin
        reset = 1;
        // Test 1 => Normal counting on the target
        timer_start_4 = 1'b0; count_target_4 = 4'd7;
        repeat (2) @(posedge clk); 
        reset = 0; @(posedge clk);
        timer_start_4 = 1'b1;
        @(posedge timer_done_4);
        $display("t=%0t => 4-bit timer done of target = %0d", $time, count_target_4);
        timer_start_4 = 1'b0;
        repeat (2) @(posedge clk);

        // Test 2 => when count_target is 0
        count_target_4 = 8'd0;
        timer_start_4  = 1'b1;
        @(posedge clk);
        $display("t=%0t => target=0 check => timer_done_4 = %b", $time, timer_done_4); // check wheather the timer_done is going high immediately or not
        @(posedge clk);
        timer_start_4 = 1'b0;
        repeat (3) @(posedge clk);

        // Test 3 => Reset while timer is counting
        count_target_4 = 4'd6;
        timer_start_4  = 1'b1;
        repeat (4) @(posedge clk);
        reset = 1'b1;
        @(posedge clk);
        $display("t=%0t => mid-count reset check => timer_done=%b", $time, timer_done_4);
        reset   = 1'b0;
        timer_start_4 = 1'b0;
        repeat (3) @(posedge clk);
        $finish;
    end

    // for width of 8
    initial begin
        reset = 1;
        // Test 1 => Normal counting on the target
        timer_start_8 = 1'b0; count_target_8 = 4'd15;
        repeat (2) @(posedge clk); 
        reset = 0; @(posedge clk);
        timer_start_8 = 1'b1;
        @(posedge timer_done_8);
        $display("t=%0t => 8-bit timer done of target = %0d ", $time, count_target_8);
        timer_start_8 = 1'b0;
        repeat (2) @(posedge clk);

        // Test 2 => when count_target is 0
        count_target_8 = 8'd0;
        timer_start_8 = 1'b1;
        @(posedge clk);
        $display("t=%0t => target=0 check => timer_done_8 = %b", $time, timer_done_8); // check wheather the timer_done is going high immediately or not
        @(posedge clk);
        timer_start_8 = 1'b0;
        repeat (3) @(posedge clk);

        // Test 3 => Reset while timer is counting
        count_target_8 = 4'd10;
        timer_start_8  = 1'b1;
        repeat (4) @(posedge clk);
        reset = 1'b1;
        @(posedge clk);
        $display("t=%0t => mid-count reset check => timer_done=%b", $time, timer_done_8);
        reset   = 1'b0;
        timer_start_8 = 1'b0;
        repeat (3) @(posedge clk);
        $finish;
    end

    // for width of 12
    initial begin
        reset = 1;
        // Test 1 => Normal counting on the target
        timer_start_12 = 1'b0; count_target_12 = 4'd26;
        repeat (2) @(posedge clk); 
        reset = 0; @(posedge clk);
        timer_start_12 = 1'b1;
        @(posedge timer_done_12);
        $display("t=%0t => 12-bit timer done of target = %0d ", $time, count_target_12);
        timer_start_12 = 1'b0;
        repeat (2) @(posedge clk);

        // Test 2 => when count_target is 0
        count_target_12 = 8'd0;
        timer_start_12 = 1'b1;
        @(posedge clk);
        $display("t=%0t => target=0 check => timer_done_12 = %b", $time, timer_done_12); // check wheather the timer_done is going high immediately or not
        @(posedge clk);
        timer_start_12 = 1'b0;
        repeat (3) @(posedge clk);

        // Test 3 => Reset while timer is counting
        count_target_12 = 4'd10;
        timer_start_12  = 1'b1;
        repeat (4) @(posedge clk);
        reset = 1'b1;
        @(posedge clk);
        $display("t=%0t => mid-count reset check => timer_done=%b", $time, timer_done_12);
        reset   = 1'b0;
        timer_start_12 = 1'b0;
        repeat (3) @(posedge clk);
        $finish;
    end

    initial begin
        $dumpfile("tb_generic_timer.vcd");$dumpvars(0, generic_timer_tb);
    end
    
endmodule
