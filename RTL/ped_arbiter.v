module ped_arbiter (
    input  clk,reset,
    input  req_a,   // pedestrian request from Junction-A
    input  req_b,   // pedestrian request from Junction-B
    input  busy_a,  // Junction A pedestrian is active
    input  busy_b,  // Junction B pedestrian is active
    output reg  grant_a,
    output reg  grant_b
);
    
    reg turn_ptr; // when '0' -> Junction-A gets tie-breaker next; when '1' -> Junction B gets tie-breaker next
    reg next_grant_a;
    reg next_grant_b;
    reg next_turn_ptr;

    // checking wheather which request is came and which pedestrain is active before
    wire elig_a = req_a & ~busy_a & ~busy_b; 
    wire elig_b = req_b & ~busy_a & ~busy_b;
    
    // Combinational logic
    always @ (*) begin
        next_grant_a   = 1'b0;
        next_grant_b   = 1'b0;
        next_turn_ptr  = turn_ptr;
        case ({elig_a, elig_b})
            2'b10: begin // if elig_a is high and elig_b is low
                next_grant_a  = 1'b1;
                next_turn_ptr = 1'b1;
            end
            
            2'b01: begin // if elig_a is low and elig_b is high
                next_grant_b  = 1'b1;
                next_turn_ptr = 1'b0;
            end
            
            2'b11: begin // if both are high
                if (turn_ptr == 0) begin
                    next_grant_a  = 1'b1;
                    next_turn_ptr = 1'b1;
                end  
                else begin
                    next_grant_b  = 1'b1;
                    next_turn_ptr = 1'b0;
                end
            end
                
            default: begin
                next_grant_a  = 1'b0;
                next_grant_b  = 1'b0;
                next_turn_ptr = turn_ptr;
            end
        endcase
    end
    
    // Sequential logic with synchronous active-high reset
    always @ (posedge clk) begin
        if (reset) begin
            grant_a  <= 1'b0;
            grant_b  <= 1'b0;
            turn_ptr <= 1'b0;
        end
        else begin
            grant_a  <= next_grant_a;
            grant_b  <= next_grant_b;
            turn_ptr <= next_turn_ptr;
        end
    end
        
endmodule
