
module Processor_Basys3_Top(
    input clk,              // 100MHz clock from Basys 3
    input btnC,             // Center button for reset
    input btnR,             // Right button for stepping to next instruction
    output reg [15:0] led,  // 16 LEDs to show verification result/status
    output reg [6:0] seg,   // 7-segment display segments
    output reg [3:0] an     // 7-segment display anode control
);
    // Clock divider for debouncing and creating a slower clock
    reg [26:0] clk_div = 0;
    always @(posedge clk) begin
        clk_div <= clk_div + 1;
    end
    
    // Debounced reset and step signals
    wire rst_debounced, step_debounced;
    wire slow_clk = clk_div[26]; // Very slow clock for debugging
    
    // Debounce the reset and step buttons
    Debouncer reset_debouncer(
        .clk(clk),
        .btn_in(btnC),
        .btn_out(rst_debounced)
    );
    
    Debouncer step_debouncer(
        .clk(clk),
        .btn_in(btnR),
        .btn_out(step_debounced)
    );
    
    // Synchronize the reset signal to avoid timing issues
    reg rst_sync1, rst_sync2;
    always @(posedge clk) begin
        rst_sync1 <= rst_debounced;
        rst_sync2 <= rst_sync1;
    end
    wire reset_synchronized = rst_sync2;
    
    // Edge detection for step button
    reg step_prev = 0;
    wire step_edge;
    always @(posedge clk) begin
        step_prev <= step_debounced;
    end
    assign step_edge = step_debounced & ~step_prev;
    
    // Edge detection for reset button
    reg reset_prev = 0;
    wire reset_edge;
    always @(posedge clk) begin
        reset_prev <= reset_synchronized;
    end
    assign reset_edge = reset_synchronized & ~reset_prev;
    
    // Create a pulse for the processor clock
    reg proc_clk_enable = 0;
    always @(posedge clk) begin
        if (step_edge)
            proc_clk_enable <= 1;
        else if (ns_wire == 4'b0)
            proc_clk_enable <= 0;
    end
    
    // Processor clock gating
    wire proc_clk = clk & proc_clk_enable;
    
    // Track reset state
    reg system_reset = 0;
    
    // On reset edge, set the system_reset signal
    always @(posedge clk) begin
        if (reset_edge)
            system_reset <= 1;
        // Clear the reset after one processor clock cycle
        else if (proc_clk_enable)
            system_reset <= 0;
    end
    
    // Get the current state from controller
    wire [3:0] controller_state;
    
    // Multicycle processor instantiation
    wire [31:0] A, B, WD3;
    wire [3:0] ns_wire; // Wire to connect to the controller's ns
    
    Multicycle_top processor(
        .clk(proc_clk),
        .rst(system_reset),  // Use our system reset signal
        .A(A),
        .B(B),
        .WD3(WD3),
        .current_state(controller_state),
        .next_state(ns_wire)
    );
    
    // Instruction counter logic - only increment when controller goes to state 0
    // This ensures we track completed instructions properly
    reg [7:0] instr_counter = 0;
    //reg prev_state_was_nonzero = 0;
    
    always @(posedge proc_clk or posedge system_reset) begin
        if (system_reset) begin
            instr_counter <= 0;
            //prev_state_was_nonzero <= 0;
        end else begin
            // Check if controller is entering state 0 from a non-zero state
            // This indicates completion of an instruction
            if (ns_wire == 4'd0) begin
                instr_counter <= instr_counter + 1;
            end
            
            // Track if we're in a non-zero state
            //prev_state_was_nonzero <= (controller_state != 4'd0);
        end
    end
    
    // WD3 capture logic - capture WD3 when controller goes to state 0
    reg [31:0] captured_WD3 = 0;
    
    always @(posedge proc_clk) begin
        if (system_reset) begin
            captured_WD3 <= 0;
        end else if (ns_wire == 4'd0) begin
            captured_WD3 <= WD3;
        end
    end
    
    // Status indicator for reset
    reg is_reset_active = 0;
    always @(posedge clk) begin
        is_reset_active <= system_reset;
    end
    
    // Verification logic - simplified to just check WD3
    reg verification_passed;
    reg [31:0] expected_WD3;
    
   
    
    // LED display - show verification status, instruction counter, and reset state
    always @(posedge clk) begin

        led <= instr_counter;                  // Instruction counter
                         // Lower bits of WD3
    end
    
    // 7-segment display control
    reg [3:0] digit_data [3:0];  // 4 digits, 4 bits each
    reg [16:0] refresh_counter = 0;
    
    // Fill digit data with instruction counter and WD3
    always @(posedge clk) begin
        digit_data[0] <= captured_WD3[3:0];              // Rightmost digit - WD3 lowest nibble
        digit_data[1] <= captured_WD3[7:4];              // Second from right - WD3 second nibble
        digit_data[2] <= B[3:0];             // Second from left - Instr counter lowest nibble
        digit_data[3] <= A[3:0];             // Leftmost digit - Instr counter highest nibble
    end
    
    // 7-segment display refresh logic
    always @(posedge clk) begin
        refresh_counter <= refresh_counter + 1;
    end
    
    // 7-segment display control signals
    wire [1:0] digit_select = refresh_counter[16:15];
    
    // Anode activation signals
    wire [3:0] next_an = 
        (digit_select == 2'b00) ? 4'b1110 :
        (digit_select == 2'b01) ? 4'b1101 :
        (digit_select == 2'b10) ? 4'b1011 : 4'b0111;
    
    // BCD to 7-segment conversion
    wire [3:0] digit_value = 
        (digit_select == 2'b00) ? digit_data[0] :
        (digit_select == 2'b01) ? digit_data[1] :
        (digit_select == 2'b10) ? digit_data[2] : digit_data[3];
    
    // 7-segment encoding: abcdefg (active low)
    wire [6:0] next_seg = 
        (digit_value == 4'h0) ? 7'b0000001 : // 0
        (digit_value == 4'h1) ? 7'b1001111 : // 1
        (digit_value == 4'h2) ? 7'b0010010 : // 2
        (digit_value == 4'h3) ? 7'b0000110 : // 3
        (digit_value == 4'h4) ? 7'b1001100 : // 4
        (digit_value == 4'h5) ? 7'b0100100 : // 5
        (digit_value == 4'h6) ? 7'b0100000 : // 6
        (digit_value == 4'h7) ? 7'b0001111 : // 7
        (digit_value == 4'h8) ? 7'b0000000 : // 8
        (digit_value == 4'h9) ? 7'b0000100 : // 9
        (digit_value == 4'ha) ? 7'b0001000 : // A
        (digit_value == 4'hb) ? 7'b1100000 : // b
        (digit_value == 4'hc) ? 7'b0110001 : // C
        (digit_value == 4'hd) ? 7'b1000010 : // d
        (digit_value == 4'he) ? 7'b0110000 : // E
                               7'b0111000;   // F
    
    // Register the output signals
    always @(posedge clk) begin
        seg <= next_seg;
        an <= next_an;
    end
endmodule

// Debouncer module to clean button inputs (unchanged)
module Debouncer(
    input clk,
    input btn_in,
    output reg btn_out
);
    parameter DEBOUNCE_PERIOD = 1000000;  // 10ms at 100MHz
    reg [19:0] counter = 0;
    reg btn_state = 0;
    always @(posedge clk) begin
        if (btn_in != btn_state) begin
            counter <= counter + 1;
            if (counter == DEBOUNCE_PERIOD) begin
                btn_state <= btn_in;
                counter <= 0;
            end
        end else begin
            counter <= 0;
        end
        btn_out <= btn_state;
    end
endmodule