module junction_controller #(
    parameter COUNTER_WIDTH = 16,
    parameter GREEN_TIME  = 8,
    parameter YELLOW_TIME = 3, 
    parameter RED_TIME    = 4,
    parameter PED_TIME    = 5
)(
    input clk,reset,module junction_controller #(
    parameter COUNTER_WIDTH = 16,
    parameter GREEN_TIME  = 8,
    parameter YELLOW_TIME = 3, 
    parameter RED_TIME    = 2,
    parameter PED_TIME    = 5
)(
    input clk,reset,
    input Ped_request,Ped_grant,
    output reg NS_green,
    output reg NS_yellow,
    output reg NS_red,
    output reg EW_green,
    output reg EW_yellow,
    output reg EW_red,
    output reg Ped_light
);
    
    // FSM states - 7 states
    parameter NS_GREEN = 3'b000;
    parameter NS_YELLOW = 3'b001;
    parameter ALL_RED_1 = 3'b010;
    parameter EW_GREEN = 3'b011;
    parameter EW_YELLOW = 3'b100;
    parameter ALL_RED_2 = 3'b101;
    parameter PEDESTRIAN = 3'b110;
    
    reg [2:0] state,state_nxt;
    reg pedestrian_pending,pedestrian_pending_nxt;
    reg [2:0] pedestrian_return_state,pedestrian_return_state_nxt;
    
    reg timer_start;
    reg [COUNTER_WIDTH-1:0] timer_target;
    wire [COUNTER_WIDTH-1:0] timer_count;
    wire timer_done;
    
    // Timer Instance
    generic_timer #(.COUNTER_WIDTH(COUNTER_WIDTH))
    timer_instance(.clk(clk),.reset(reset),.timer_start(timer_start),.count_target(timer_target),.timer_done(timer_done),.timer_count(timer_count));
    
    // Combinational next-state logic
    always@(*) begin
        state_nxt = state;
        pedestrian_pending_nxt  = pedestrian_pending;
        pedestrian_return_state_nxt = pedestrian_return_state;
        
        // Capturing pedestrian request
        if(Ped_request) begin
            pedestrian_pending_nxt = 1;
        end
        // state transitions
        case(state)
            // NORTH-SOUTH GREEN state
            NS_GREEN: begin
                if(timer_done)
                    state_nxt = NS_YELLOW;
            end
            // NORTH-SOUTH YELLOW state
            NS_YELLOW: begin
                if(timer_done)
                    state_nxt = ALL_RED_1;
            end
            // FIRST ALL-RED state
            ALL_RED_1: begin
                if(timer_done)begin
                    if(pedestrian_pending && Ped_grant) begin
                        state_nxt = PEDESTRIAN;
                        pedestrian_return_state_nxt = EW_GREEN;
                        pedestrian_pending_nxt = Ped_request;
                    end
                    else begin
                        state_nxt = EW_GREEN;
                    end
                end
            end
            // EAST-WEST GREEN state
            EW_GREEN: begin
                if(timer_done)
                    state_nxt = EW_YELLOW;
            end
            // EAST-WEST YELLOW state
            EW_YELLOW: begin 
                if(timer_done)
                    state_nxt = ALL_RED_2;
            end
            // SECOND ALL-RED state
            ALL_RED_2: begin
                if(timer_done) begin
                    if(pedestrian_pending && Ped_grant) begin 
                        state_nxt = PEDESTRIAN;
                        pedestrian_return_state_nxt = NS_GREEN;
                        pedestrian_pending_nxt = Ped_request;
                    end
                        else begin
                            state_nxt = NS_GREEN;
                        end
                end
            end
            // PEDESTRIAN state
            PEDESTRIAN: begin
                if(timer_done)
                    state_nxt = pedestrian_return_state;
            end
            // default state should be NORTH-SOUTH GREEN
            default: state_nxt = NS_GREEN;
        endcase
    end
    
    // Combinational state timer_target logic
    // TIMER TARGET SELECTION in each state (GREEN_TIME,YELLOW_TIME,RED_TIME)
    always@(*) begin
        timer_target = RED_TIME;
        case (state)
            NS_GREEN: timer_target = GREEN_TIME;
            EW_GREEN: timer_target = GREEN_TIME;
            NS_YELLOW: timer_target = YELLOW_TIME;
            EW_YELLOW: timer_target = YELLOW_TIME;
            ALL_RED_1, ALL_RED_2: timer_target = RED_TIME;
            PEDESTRIAN: timer_target = PED_TIME;

            default: timer_target = RED_TIME;
        endcase
    end
    
    // Sequential state logic
    always@(posedge clk) begin
        if(reset) begin
            state <= NS_GREEN;
            pedestrian_pending <= 0;
            pedestrian_return_state <= NS_GREEN;
            timer_start <= 1;
        end
        else begin
            state <= state_nxt;
            pedestrian_pending <= pedestrian_pending_nxt;
            pedestrian_return_state <= pedestrian_return_state_nxt;
            timer_start <= 1'b0;
            if(state_nxt != state) begin
                timer_start <= 1'b1;
            end
        end
    end
    
    // Output logic
    always @(*) begin
        // Default red signal should be high
        NS_green  = 1'b0;
        NS_yellow = 1'b0;
        NS_red    = 1'b1;
        EW_green  = 1'b0;
        EW_yellow = 1'b0;
        EW_red    = 1'b1;
        Ped_light = 1'b0;
        
        case(state)
            NS_GREEN: begin
                NS_green = 1'b1;
                NS_red = 1'b0;
            end
            NS_YELLOW: begin
                NS_yellow = 1'b1;
                NS_red = 1'b0;
            end
            EW_GREEN: begin
                EW_green = 1'b1;
                EW_red = 1'b0;
            end
            EW_YELLOW: begin
                EW_yellow = 1'b1;
                EW_red = 1'b0;
            end
            ALL_RED_1,ALL_RED_2: begin
                NS_red = 1'b1;
                EW_red = 1'b1;
            end
            PEDESTRIAN: begin
                NS_red = 1'b1;
                EW_red = 1'b1;
                Ped_light = 1'b1;
            end
            
            default: begin
                NS_red = 1'b1;
                EW_red = 1'b1;
                Ped_light = 1'b0;
            end
        endcase
    end
endmodule

    input Ped_request,Ped_grant,
    output reg NS_green,
    output reg NS_yellow,
    output reg NS_red,
    output reg EW_green,
    output reg EW_yellow,
    output reg EW_red,
    output reg Ped_light
);
    
    // FSM states - 7 states
    parameter NS_GREEN = 3'b000;
    parameter NS_YELLOW = 3'b001;
    parameter ALL_RED_1 = 3'b010;
    parameter EW_GREEN = 3'b011;
    parameter EW_YELLOW = 3'b100;
    parameter ALL_RED_2 = 3'b101;
    parameter PEDESTRIAN = 3'b110;
    
    reg [2:0] state,state_nxt;
    reg pedestrian_pending,pedestrian_pending_nxt;
    reg [2:0] pedestrian_return_state,pedestrian_return_state_nxt;
    
    reg timer_start;
    reg [COUNTER_WIDTH-1:0] timer_target;
    wire [COUNTER_WIDTH-1:0] timer_count;
    wire timer_done;
    
    // Timer Instance
    generic_timer #(.COUNTER_WIDTH(COUNTER_WIDTH))
    timer_instance(.clk(clk),.reset(reset),.timer_start(timer_start),.count_target(timer_target),.timer_done(timer_done),.timer_count(timer_count));
    
    // Combinational next-state logic
    always@(*) begin
        state_nxt = state;
        pedestrian_pending_nxt  = pedestrian_pending;
        pedestrian_return_state_nxt = pedestrian_return_state;
        
        // Capturing pedestrian request
        if(Ped_request) begin
            pedestrian_pending_nxt = 1;
        end
        // state transitions
        case(state)
            // NORTH-SOUTH GREEN state
            NS_GREEN: begin
                if(timer_done)
                    state_nxt = NS_YELLOW;
            end
            // NORTH-SOUTH YELLOW state
            NS_YELLOW: begin
                if(timer_done)
                    state_nxt = ALL_RED_1;
            end
            // FIRST ALL-RED state
            ALL_RED_1: begin
                if(timer_done)begin
                    if(pedestrian_pending && Ped_grant) begin
                        state_nxt = PEDESTRIAN;
                        pedestrian_return_state_nxt = EW_GREEN;
                        pedestrian_pending_nxt = Ped_request;
                    end
                    else begin
                        state_nxt = EW_GREEN;
                    end
                end
            end
            // EAST-WEST GREEN state
            EW_GREEN: begin
                if(timer_done)
                    state_nxt = EW_YELLOW;
            end
            // EAST-WEST YELLOW state
            EW_YELLOW: begin 
                if(timer_done)
                    state_nxt = ALL_RED_2;
            end
            // SECOND ALL-RED state
            ALL_RED_2: begin
                if(timer_done) begin
                    if(pedestrian_pending && Ped_grant) begin 
                        state_nxt = PEDESTRIAN;
                        pedestrian_return_state_nxt = NS_GREEN;
                        pedestrian_pending_nxt = Ped_request;
                    end
                        else begin
                            state_nxt = NS_GREEN;
                        end
                end
            end
            // PEDESTRIAN state
            PEDESTRIAN: begin
                if(timer_done)
                    state_nxt = pedestrian_return_state;
            end
            // default state should be NORTH-SOUTH GREEN
            default: state_nxt = NS_GREEN;
        endcase
    end
    
    // Combinational state timer_target logic
    // TIMER TARGET SELECTION in each state (GREEN_TIME,YELLOW_TIME,RED_TIME)
    always@(*) begin
        timer_target = RED_TIME;
        case (state)
            NS_GREEN: timer_target = GREEN_TIME;
            EW_GREEN: timer_target = GREEN_TIME;
            NS_YELLOW: timer_target = YELLOW_TIME;
            EW_YELLOW: timer_target = YELLOW_TIME;
            ALL_RED_1, ALL_RED_2: timer_target = RED_TIME;
            PEDESTRIAN: timer_target = PED_TIME;

            default: timer_target = RED_TIME;
        endcase
    end
    
    // Sequential state logic
    always@(posedge clk) begin
        if(reset) begin
            state <= NS_GREEN;
            pedestrian_pending <= 0;
            pedestrian_return_state <= NS_GREEN;
            timer_start <= 1;
        end
        else begin
            state <= state_nxt;
            pedestrian_pending <= pedestrian_pending_nxt;
            pedestrian_return_state <= pedestrian_return_state_nxt;
            timer_start <= 1'b0;
            if(state_nxt != state) begin
                timer_start <= 1'b1;
            end
        end
    end
    
    // Output logic
    always @(*) begin
        // Default red signal should be high
        NS_green  = 1'b0;
        NS_yellow = 1'b0;
        NS_red    = 1'b1;
        EW_green  = 1'b0;
        EW_yellow = 1'b0;
        EW_red    = 1'b1;
        Ped_light = 1'b0;
        
        case(state)
            NS_GREEN: begin
                NS_green = 1'b1;
                NS_red = 1'b0;
            end
            NS_YELLOW: begin
                NS_yellow = 1'b1;
                NS_red = 1'b0;
            end
            EW_GREEN: begin
                EW_green = 1'b1;
                EW_red = 1'b0;
            end
            EW_YELLOW: begin
                EW_yellow = 1'b1;
                EW_red = 1'b0;
            end
            ALL_RED_1,ALL_RED_2: begin
                NS_red = 1'b1;
                EW_red = 1'b1;
            end
            PEDESTRIAN: begin
                NS_red = 1'b1;
                EW_red = 1'b1;
                Ped_light = 1'b1;
            end
            
            default: begin
                NS_red = 1'b1;
                EW_red = 1'b1;
                Ped_light = 1'b0;
            end
        endcase
    end
endmodule
