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
    reg pending_a,next_pending_a;
    reg pending_b,next_pending_b;
    reg grant_pending,grant_pending_next;
    reg turn_ptr_next;
    reg next_grant_a,next_grant_b;
    reg selected,next_selected; // if '0' Junction-A pedestrain selected & if '1' Junction-B pedestrain selected
    
    // Combinational logic
    always @ (*) begin
        next_pending_a = pending_a;
        next_pending_b = pending_b;
        grant_pending_next = grant_pending;
        next_selected = selected;
        turn_ptr_next = turn_ptr;
        next_grant_a = 1'b0;
        next_grant_b = 1'b0;
                
        // Capturing request from Junction-A
        if (req_a)
            next_pending_a = 1'b1;
        else
            next_pending_a = 1'b0;

        // Capturing request from Junction-B
        if (req_b)
            next_pending_b = 1'b1;
        else   
            next_pending_b = 1'b0;

        case (grant_pending)
            
            1'b1: begin
                case (selected)
                    1'b0: begin
                        next_grant_a = 1'b1;
                        if (busy_a) begin
                            grant_pending_next = 1'b0;
                            next_pending_a = 1'b0;
                            turn_ptr_next = 1'b1;
                        end
                    end
                    1'b1: begin
                        next_grant_b = 1'b1;
                        if (busy_b) begin
                            grant_pending_next = 1'b0;
                            next_pending_b = 1'b0;
                            turn_ptr_next = 1'b0;
                        end
                    end

                    default: begin
                        next_grant_a = 1'b0;
                        next_grant_b = 1'b0;
                        grant_pending_next = 1'b0;
                    end
                endcase
            end

            1'b0: begin
            
                if (!busy_a && !busy_b) begin
                    case ({next_pending_a, next_pending_b})
                        
                        2'b10: begin
                            next_selected = 1'b0;
                            next_grant_a = 1'b1;
                            grant_pending_next = 1'b1;
                        end

                        2'b01: begin
                            next_selected = 1'b1;
                            next_grant_b = 1'b1;
                            grant_pending_next = 1'b1;
                        end

                        2'b11: begin
                            case(turn_ptr)
                                1'b0: begin
                                    next_selected = 1'b0;
                                    next_grant_a = 1'b1;
                                end
                                1'b1: begin
                                    next_selected = 1'b1;
                                    next_grant_b = 1'b1;
                                end

                                default: begin
                                    next_selected = 1'b0;
                                    next_grant_a = 1'b1;
                                end
                            endcase
                            grant_pending_next = 1'b1;
                        end
                        
                        default: begin
                            next_grant_a = 1'b0;
                            next_grant_b = 1'b0;
                            grant_pending_next = 1'b0;
                        end
                    endcase
                end
            end

            default: begin
                next_grant_a = 1'b0;
                next_grant_b = 1'b0;
                grant_pending_next = 1'b0;
            end
        endcase  
    end
    
    always@(posedge clk) begin
        if (reset) begin
            pending_a <= 1'b0;
            pending_b <= 1'b0;
            grant_pending <= 1'b0;
            selected <= 1'b0;
            turn_ptr <= 1'b0;
            grant_a <= 1'b0;
            grant_b <= 1'b0;
        end
        else begin
            pending_a <= next_pending_a;
            pending_b <= next_pending_b;
            grant_pending <= grant_pending_next;
            selected <= next_selected;
            turn_ptr <= turn_ptr_next;
            grant_a <= next_grant_a;
            grant_b <= next_grant_b;
        end
    end
endmodule
