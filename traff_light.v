
module traffic_light_controller(
    input wire clk,
    input wire reset,
    input wire pedestrian_button,
    input wire emergency_vehicle,
    output reg [2:0] main_lights,    // [Red, Yellow, Green]
    output reg [1:0] walk_lights,    // [Don't Walk, Walk]
    output reg emergency_active
);

    // State definitions
    parameter MAIN_GREEN     = 3'b001;
    parameter MAIN_YELLOW    = 3'b010;
    parameter MAIN_RED       = 3'b100;
    parameter WALK_SIGNAL    = 3'b101;
    parameter EMERGENCY      = 3'b110;
    
    reg [2:0] current_state, next_state;
    reg [7:0] timer_count;
    reg pedestrian_request;
    
    // Timer parameters (in clock cycles)
    parameter GREEN_TIME  = 8'd60;
    parameter YELLOW_TIME = 8'd10;
    parameter RED_TIME    = 8'd50;
    parameter WALK_TIME   = 8'd20;
    
    // State register and timer
    always @(posedge clk or posedge reset) begin
        if (reset) begin
            current_state <= MAIN_GREEN;
            timer_count <= 8'd0;
            pedestrian_request <= 1'b0;
        end else begin
            current_state <= next_state;
            if (current_state != next_state)
                timer_count <= 8'd0;
            else
                timer_count <= timer_count + 1;
                
            // Latch pedestrian request
            if (pedestrian_button)
                pedestrian_request <= 1'b1;
            else if (current_state == WALK_SIGNAL)
                pedestrian_request <= 1'b0;
        end
    end
    
    // Next state logic
    always @(*) begin
        case (current_state)
            MAIN_GREEN: begin
                if (emergency_vehicle)
                    next_state = EMERGENCY;
                else if ((timer_count >= GREEN_TIME) || pedestrian_request)
                    next_state = MAIN_YELLOW;
                else
                    next_state = MAIN_GREEN;
            end
            
            MAIN_YELLOW: begin
                if (emergency_vehicle)
                    next_state = EMERGENCY;
                else if (timer_count >= YELLOW_TIME)
                    next_state = pedestrian_request ? WALK_SIGNAL : MAIN_RED;
                else
                    next_state = MAIN_YELLOW;
            end
            
            MAIN_RED: begin
                if (emergency_vehicle)
                    next_state = EMERGENCY;
                else if (timer_count >= RED_TIME)
                    next_state = MAIN_GREEN;
                else
                    next_state = MAIN_RED;
            end
            
            WALK_SIGNAL: begin
                if (emergency_vehicle)
                    next_state = EMERGENCY;
                else if (timer_count >= WALK_TIME)
                    next_state = MAIN_RED;
                else
                    next_state = WALK_SIGNAL;
            end
            
            EMERGENCY: begin
                if (!emergency_vehicle && timer_count >= 8'd5)
                    next_state = MAIN_RED;
                else
                    next_state = EMERGENCY;
            end
            
            default: next_state = MAIN_GREEN;
        endcase
    end
    
    // Output logic
    always @(*) begin
        // Default outputs
        main_lights = 3'b000;
        walk_lights = 2'b10;  // Don't Walk
        emergency_active = 1'b0;
        
        case (current_state)
            MAIN_GREEN: begin
                main_lights = 3'b001;
                walk_lights = 2'b10;
            end
            
            MAIN_YELLOW: begin
                main_lights = 3'b010;
                walk_lights = 2'b10;
            end
            
            MAIN_RED: begin
                main_lights = 3'b100;
                walk_lights = 2'b10;
            end
            
            WALK_SIGNAL: begin
                main_lights = 3'b100;
                walk_lights = 2'b01;  // Walk
            end
            
            EMERGENCY: begin
                main_lights = 3'b001;  // Green for emergency vehicle
                walk_lights = 2'b10;
                emergency_active = 1'b1;
            end
        endcase
    end
    
endmodule
