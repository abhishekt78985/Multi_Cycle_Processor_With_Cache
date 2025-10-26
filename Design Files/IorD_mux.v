`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 10.04.2025 14:26:40
// Design Name: 
// Module Name: IorD_mux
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


module IorD_mux(
    input [31:0] PC, ALUOut,
    input IorD,
    output [31:0] Adr);
    
    assign Adr = IorD? ALUOut: PC;
endmodule
