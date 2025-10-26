`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 13.04.2025 01:59:11
// Design Name: 
// Module Name: multicycle_tb
// Project Name: 
// Target Devices: 
// Tool Versions: 
// Description: 
// 
// Dependencies: 
// 
// Revision:
// Revision 0.01 - File Created
// Additional Comments:
// 
//////////////////////////////////////////////////////////////////////////////////


module multicycle_tb();

    // Testbench signals
    reg clk;
    reg rst;
    wire [31:0] A_out, B_out, WD3_out;
    // Instantiate the Unit Under Test (UUT)
    Multicycle_top uut (
        .clk(clk), 
        .rst(rst), 
        .A(A_out), 
        .B(B_out), 
        .WD3(WD3_out)
    );
    // Clock generation
    initial begin
        clk = 0;
        forever #10 clk = ~clk; // 10ns period (100MHz clock)
    end
    // Test sequence
    initial begin
        #100;
        // Initialize Inputs
        rst = 1;
        // Wait for global reset
        #20;
        rst = 0;
        // Run simulation for a sufficient number of cycles
        // Adjust this based on your program length
        #1000;
        // Check results here (will depend on your specific program)
        $display("Simulation finished");       $display("A_out = %h", A_out);
        $display("B_out = %h", B_out);
        $display("WD3_out = %h", WD3_out);
        // End simulation
        $finish;
    end
    // Monitor important signals
    initial begin
        $monitor("Time = %t, rst = %b, A_out = %h, B_out = %h, WD3_out = %h", 
                 $time, rst, A_out, B_out, WD3_out);
    end
    // Optional: Dump waveforms
    initial begin
        $dumpfile(" multicycle_tb.vcd");
        $dumpvars(0, multicycle_tb);
    end
    // Optional: Add specific test cases based on your processor's expected behavior
    // For example, you might want to check specific register values after certain instructions
endmodule