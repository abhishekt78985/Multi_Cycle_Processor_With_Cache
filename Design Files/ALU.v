`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 12.04.2025 17:54:08
// Design Name: 
// Module Name: ALU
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


module ALU(
    input [31:0] SrcA, SrcB,
    input [2:0] ALUControl,
    output reg [31:0] ALUResult, 
    output zero);
    
    assign zero = (ALUResult == 32'd0) ? 1'b1: 1'b0;
    
    always @(*) begin
    case(ALUControl)
        3'd0: ALUResult = SrcA & SrcB;
        3'd1: ALUResult = SrcA | SrcB;
        3'd2: ALUResult = SrcA + SrcB;
        3'd6: ALUResult = SrcA - SrcB;
        3'd7: ALUResult = (SrcA < SrcB) ? 32'b1 : 32'b0; // SLT
        default: ALUResult = SrcA + SrcB;
    endcase
    end
endmodule
