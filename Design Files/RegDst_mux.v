`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 12.04.2025 14:57:28
// Design Name: 
// Module Name: RegDst_mux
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


module RegDst_mux(
    input [4:0] Instr20_16,
    input [4:0] Instr15_11,
    input RegDst,
    output [4:0] A3);
    
    assign A3 = RegDst? Instr15_11: Instr20_16;
endmodule
