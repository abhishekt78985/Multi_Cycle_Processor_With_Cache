`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 10.04.2025 11:22:27
// Design Name: 
// Module Name: pc_mux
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


module pc_mux(

    input [31:0] ALUResult, ALUOut,PCJump,
    input [1:0] PCSrc,
    output reg [31:0] PC_o);
    
    always @(*) begin
    case(PCSrc) 
        2'b00: PC_o = ALUResult;
        2'b01: PC_o = ALUOut;
        2'b10: PC_o = PCJump;
        default: PC_o = ALUResult;
    endcase
    end
    
endmodule
