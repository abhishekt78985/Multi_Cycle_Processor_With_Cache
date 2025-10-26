`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 12.04.2025 12:32:04
// Design Name: 
// Module Name: Instr_reg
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


module Instr_reg(
    input [31:0] RD,
    input rst,
    input clk, 
    output reg [31:0] Instr
    );
    
    always @(posedge clk)begin //deleted async rst
        if(rst) Instr <= 32'b0;
        else Instr <= RD;
    end
endmodule
