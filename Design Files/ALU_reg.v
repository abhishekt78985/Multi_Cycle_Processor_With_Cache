`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 12.04.2025 18:25:52
// Design Name: 
// Module Name: ALU_reg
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


module ALU_reg(
    input [31:0] ALUResult,
    input rst,
    input clk,
    output reg [31:0] ALUOut
    );
    
    always @(posedge clk)begin //deleted async rst
        if(rst) ALUOut <= 32'b0;
        else ALUOut <= ALUResult;
    end
endmodule
