`include "constants.h"
`timescale 1ns/1ps

/********************* Control Module *****************/
module Control (
      output reg RegWrite,  
      output reg MemRead,
      output reg MemWrite,
      output reg MemToReg,
      output reg BranchEQ,
      output reg BranchNEQ,
      output reg Jump,
      output reg ALUSrc,
      output reg [3:0] ALUControl,  

      input [6:0] opcode, 
      input [2:0] funct3,    
      input [6:0] funct7);

always @(*) begin
    
    case (opcode)

//  Code goes here...

        default: begin      
           RegWrite = 1'b0; 
           MemRead = 1'b0;
           MemWrite = 1'b0;
           MemToReg = 1'b0;
           BranchEQ = 1'b0;
           BranchNEQ = 1'b0;
           Jump =1'b0;
           ALUSrc = 1'b0;
           ALUControl = `ALU_NOP;
        end
 
    endcase
end

endmodule

/**************** Check for Bypass Detection in EX pipe stage  *********/
 module Control_Bypass_EX(output reg [1:0] bypassA,
                           output reg [1:0] bypassB,
                           input [4:0] idex_rs1,
                           input [4:0] idex_rs2,
                           input [4:0] exmem_rd,
                           input [4:0] memwb_rd,
                           input       exmem_regwrite,
                           input       memwb_regwrite);
       
// Code goes here     
                       

/**************** Check for Stalls in ID pipe stage  *********/
 module Control_Stall_ID(output reg enable_bubble,  
                         output reg write_ifid,
                         output reg write_pc,
                         input [4:0] ifid_rs1,
                         input [4:0] ifid_rs2,
                         input [4:0] idex_rd,
                         input idex_memread);                    
      
// Code goes here

endmodule                    