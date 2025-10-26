// Modified Controller to expose the current and next state
module Controller_with_states(
    input rst, clk,
    input [5:0] Op,
    input [5:0] Funct,
    output reg IRWrite, MemWrite, IorD, PCWrite, Branch, ALUSrcA, RegWrite, MemtoReg, RegDst,
    output reg [1:0] ALUSrcB, PCSrc, 
    output reg [2:0] ALUControl,
    output [3:0] current_state,  // Current state output
    output [3:0] next_state      // Next state output
);
    
    parameter s0 = 0, s1 = 1, s2 = 2, s3 = 3, s4 = 4, s5 = 5, s6 = 6, s7 = 7, s8 = 8, s9 = 9, s10 = 10, s11 = 11;
    
    (* ASYNC_REG = "true" *)
    reg [3:0] ps, ns;
    
    // Expose current and next state
    assign current_state = ps;
    assign next_state = ns;
    
    always @(posedge clk) begin
        if(rst) ps <= s0;
        else ps <= ns;
    end  
    
    always @(*) begin
        //RegDst,
        Branch = 0; PCWrite = 0; IRWrite = 0; RegWrite = 0; MemtoReg = 1'bx; ALUSrcA = 1'bx; PCSrc = 2'bx; MemWrite = 0; IorD = 1'b0;
        ALUSrcB = 2'bx; ALUControl = 3'b0; RegDst = 1'bx;
        
        case(ps)
        s0:begin ns = s1; IorD = 1'b0; ALUSrcA = 1'b0; ALUSrcB = 2'b01; ALUControl = 3'b010; PCSrc = 2'b00; IRWrite= 1'b1; PCWrite= 1'b1;end
        s1:begin ALUSrcA = 1'b0; ALUSrcB = 2'b11; ALUControl = 3'b010;
                    case (Op)
                    6'b100011 : ns = s2;
                    6'b101011 : ns = s2;
                    6'b000000 : ns = s6;
                    6'b000100 : ns = s8;
                    6'b001000 : ns = s9;
                    6'b000010 : ns = s11;
                    default : ns = s6;
                    endcase  
            end
        s2:begin ALUSrcA = 1'b1; ALUSrcB = 2'b10; ALUControl = 3'b010;
                    case (Op)
                    6'b100011 : ns = s3;
                    6'b101011 : ns = s5;
                    default : ns = s3;
                    endcase  
            end
        s3:begin ns = s4; IorD = 1'b1; end
        s4:begin ns = s0; MemtoReg = 1'b1; RegWrite = 1'b1; RegDst = 1'b0; end
        s5:begin ns = s0; IorD = 1'b1; MemWrite = 1'b1; end
        s6:begin ns = s7; ALUSrcA = 1'b1; ALUSrcB = 2'b00;
                    case (Funct)
                    6'b100000: ALUControl <= 3'b010; // add
                    6'b100010: ALUControl <= 3'b110; // sub
                    6'b100100: ALUControl <= 3'b000; // and
                    6'b100101: ALUControl <= 3'b001; // or
                    6'b101010: ALUControl <= 3'b111; // slt
                    default: ALUControl <= 3'bxxx; // ???
                    endcase 
            end
        s7: begin ns = s0; RegDst = 1'b1; MemtoReg = 1'b0; RegWrite = 1'b1; end
        s8: begin ns = s0; ALUSrcA = 1'b1; ALUSrcB = 2'b00; ALUControl = 3'b110; PCSrc = 2'b01; Branch = 1'b1; end
        s9: begin ns = s10; ALUSrcA = 1'b1; ALUSrcB = 2'b10; ALUControl = 3'b010; end
        s10: begin ns = s0; RegDst = 1'b0; MemtoReg = 1'b0; RegWrite = 1'b1; end
        s11: begin ns = s0; PCSrc = 2'b10; PCWrite = 1'b1; end
        default : begin Branch = 0; PCWrite = 0; IRWrite = 0; RegWrite = 0; MemtoReg = 1'bx; ALUSrcA = 1'bx; PCSrc = 2'bx; MemWrite = 0; IorD = 1'bx;
        ALUSrcB = 2'bx; ALUControl = 3'b0; RegDst = 1'bx; end
        endcase
    end
endmodule