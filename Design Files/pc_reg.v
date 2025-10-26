`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 10.04.2025 14:04:43
// Design Name: 
// Module Name: pc_reg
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


module pc_reg(
    input [31:0] PC_o,
    input rst,
    input clk, 
    output reg [31:0] PC
    );
    
    always @(posedge clk)begin //deleted async rst
        if(rst) PC <= 32'b0;
        else PC <= PC_o;
    end
    
endmodule
