`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 12.04.2025 14:45:43
// Design Name: 
// Module Name: Data_reg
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


module Data_reg(
    input [31:0] RD,
    input rst,
    input clk,
    output reg [31:0] Data
    );
    
    always @(posedge clk)begin //deleted async rst
        if(rst) Data <= 32'b0;
        else Data <= RD;
    end
endmodule
