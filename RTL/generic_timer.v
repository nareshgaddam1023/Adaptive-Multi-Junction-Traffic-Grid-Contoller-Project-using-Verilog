module generic_timer #(
    parameter COUNTER_WIDTH = 16
)(
    input clk,reset,timer_start,
    input [COUNTER_WIDTH-1:0] count_target,
    output reg timer_done,
    output [COUNTER_WIDTH-1:0] timer_count
);

assign timer_count = counter_r;

reg [COUNTER_WIDTH-1:0] counter_r,counter_nxt;
reg [COUNTER_WIDTH-1:0] target_reg,target_reg_nxt;
reg timer_active,timer_active_nxt;
reg timer_done_nxt;

// Combinational next-state logic 
    always@(*) begin
        counter_nxt = counter_r;
        target_reg_nxt = target_reg;
        timer_active_nxt = timer_active;
        timer_done_nxt = 0;
        
        if (!timer_active && timer_start) begin  //  starting the timer
            counter_nxt = 0;
            target_reg_nxt = count_target;
            
            if (count_target == 0) begin  // when count_target is 0
                timer_active_nxt = 1'b0;
                timer_done_nxt = 1'b1;
            end
                
            else begin
                timer_active_nxt = 1'b1;
            end 
        end
            
        else if (timer_active) begin  // if timer is active and count_target is not equal to 0
            
            if (counter_r == target_reg - 1'b1) begin
                counter_nxt = 0;
                timer_active_nxt = 1'b0;
                timer_done_nxt = 1'b1;
            end
                
            else begin
                counter_nxt = counter_r + 1'b1;
                end
        end    
    end

// Sequential state logic (single clock, synchronous active-high reset)
    always @(posedge clk) begin
        if (reset) begin
            counter_r <= {COUNTER_WIDTH{1'b0}};
            timer_done <= 0;
            target_reg <= 0;
            timer_active <= 0;
        end
            
        else begin
            counter_r <= counter_nxt;
            timer_active <= timer_active_nxt;
            target_reg <= target_reg_nxt;
            timer_done <= timer_done_nxt;
        end
        
    end

endmodule
