/* Five-stage implementation of the RISC-V CPU * 
* Supported instructions: 
* R-format: add, sub, and, or, slt, sll, srl, sra
* I-format: addi, lw, slli, srli, srai
* S-format: sw 
* 
* The CPU contains the datapath and instantiates the control unit. */

`default_nettype none //to show the unitialized connections
`include "constants.h"    // Header file with opcodes
`timescale 1ns/1ps

/******************************************************************************
*  Five stage RISCV implementation with Forwarding and Hazard Detection Units
*******************************************************************************/
module CPU #(parameter N = 32) (
      input wire clock, 
      input wire reset);

// Separate Each Stage of the Pipeline for Extra Readability
// 
// ------------------------------------------------------------
// Instruction Fetch (IF) Stage 
// ------------------------------------------------------------

// IF/ID
reg [31:0]  PC;
wire [31:0] instr;

reg [31:0]  IFID_PC;
reg [31:0]  IFID_instr;

//  Program Counter
//
 always @(posedge clock or negedge reset)
  begin 
    //na prosthesw to pc kai to reset. To pc einai mono me +4
    if(reset == 1'b0)begin
      PC <= 32'h00000000;
    end   
    else if(write_pc == 1'b1) begin 
      PC <= PC + 4;
    end
  end

  // Instruction Memory
  //
  // Assumption:
  // Memory is word-addressed internally, so we use PC[11:2]
  // to select one of 1024 32-bit words.
  // 
    Memory cpu_IMem (
      .clock(clock),
      .ren(1'b1),
      .wen(1'b0),
      .addr(PC),
      .din(32'bx),
      .dout(instr) 
    );

  
  // IFID pipeline register
  // 
 always @(posedge clock or negedge reset)
  begin 
    if (reset == 1'b0)     
      begin  
         IFID_PC <= 32'b0; 
         IFID_instr <= 32'b0;
      end 
    else if (write_ifid == 1'b1)
      begin
         IFID_PC <= PC;
         IFID_instr <= instr;
    end
  end

  

/***************************************************************
* Instruction Decode (ID) Stage - Includes the Hazard Detection Unit
***************************************************************/
// ID/EX
reg [31:0] IDEX_rdA;
reg [31:0] IDEX_rdB;
reg [31:0] IDEX_immediate;
reg [4:0]  IDEX_rs1;
reg [4:0]  IDEX_rs2;
reg [4:0]  IDEX_rd;
reg        IDEX_BranchEQ;
reg        IDEX_BranchNEQ;
reg [3:0]  IDEX_ALUControl;
reg        IDEX_ALUSrc;
reg        IDEX_MemRead;
reg        IDEX_MemWrite;
reg        IDEX_MemToReg;
reg        IDEX_RegWrite;

// Wires
wire [31:0] rdA;
wire [31:0] rdB;
wire [31:0] immediate;

wire RegWrite;
wire MemRead;
wire MemWrite;
wire MemToReg;
wire BranchEQ;
wire BranchNEQ;
wire ALUSrc;
wire [3:0] ALUControl;

wire enable_bubble;
wire write_ifid;
wire write_pc;


// Instruction fields
// 
  wire [6:0] opcode = IFID_instr[6:0];
  wire [4:0] rd = IFID_instr[11:7];
  wire [2:0] funct3 = IFID_instr[14:12];
  wire [4:0] rs1 = IFID_instr[19:15];
  wire [4:0] rs2 = IFID_instr[24:20];
  wire [6:0] funct7 = IFID_instr[31:25];


// Register File
//
// Read:
//   rdA = Register[rs1]
//   rdB = Register[rs2]
//
// Write:
//   Register[rd] = wRegData, if RegWrite = 1
// 
  RegFile #(.N(N)) cpu_regs (
        // Code goes here 
        /*###############-Na enimerwsw tis eisodous!!!!!!!-########################*/
      .rdA(rdA),
      .rdB(rdB), 
      .wen(MEMWB_RegWrite), 
      .wd(IFID_instr), 
      .wa(MEMWB_rd), 
      .clock(clock), 
      .reset(reset), 
      .raA(rs1), 
      .raB(rs2)
    );


// Image Generator 
//
    ImmediateGenerator #(.N(N)) cpu_immed_gen (
       // Code goes here 
       .instr(IDEX_immediate),
       .immediate(immediate)
    );


// Main Control Unit 
//
Control control_unit(
     // Code goes here 
     .RegWrite(RegWrite),  
     .MemRead(MemRead),
     .MemWrite(MemWrite),
     .MemToReg(MemToReg),
     .BranchEQ(BranchEQ),
     .BranchNEQ(BranchNEQ),
     .Jump(),
     .ALUSrc(ALUSrc),
     .ALUControl(ALUControl),  
     .opcode(opcode), 
     .funct3(funct3),    
     .funct7(funct7)
);  

// Hazard detection unit used to generate LW stalls
//
Control_Stall_ID control_stall_id  (
      // Code goes here 
      .enable_bubble(enable_bubble),  
      .write_ifid(write_ifid),
      .write_pc(write_pc),
      .ifid_rs1(rs1),
      .ifid_rs2(rs2),
      .idex_rd(IDEX_rd),
      .idex_memread(IDEX_MemRead)
  );
                  

// IDEX pipeline register
//
 always @(posedge clock or negedge reset)
  begin 
    if ((reset == 1'b0) || (enable_bubble == 1'b1))
      begin
         IDEX_rdA <= 32'b0;    
         IDEX_rdB <= 32'b0;
         IDEX_immediate <= 32'b0;
         IDEX_rs1 <= 5'b0;
         IDEX_rs2 <= 5'b0;
         IDEX_rd <= 5'b0;
         IDEX_ALUControl <= `ALU_NOP;
         IDEX_ALUSrc <= 1'b0;
         IDEX_BranchEQ <= 1'b0;
         IDEX_BranchNEQ <= 1'b0;
         IDEX_MemRead <= 1'b0;
         IDEX_MemWrite <= 1'b0;
         IDEX_MemToReg <= 1'b0;                  
         IDEX_RegWrite <= 1'b0;
    end 
    else 
      begin
         // Code goes here 
          IDEX_rdA <= rdA;    
         IDEX_rdB <= rdB;
         IDEX_immediate <= immediate;
         IDEX_rs1 <= rs1;
         IDEX_rs2 <= rs2;
         IDEX_rd <= rd;
         IDEX_ALUControl <= ALUControl;
         IDEX_ALUSrc <= ALUSrc;
         IDEX_BranchEQ <= BranchEQ;
         IDEX_BranchNEQ <= BranchNEQ;
         IDEX_MemRead <= MemRead;
         IDEX_MemWrite <= MemWrite;
         IDEX_MemToReg <= MemToReg;                  
         IDEX_RegWrite <= RegWrite;
     end
  end


/***************************************************************
* Execution (EX) Stage - Includes the Bypass/Forwarding Unit
***************************************************************/

// EX/MEM
reg [31:0] EXMEM_ALUOut;
reg        EXMEM_Zero;
reg [31:0] EXMEM_MemWriteData;
reg [4:0]  EXMEM_rd;
reg        EXMEM_BranchEQ;
reg        EXMEM_BranchNEQ;
reg        EXMEM_MemRead;
reg        EXMEM_MemWrite;
reg        EXMEM_MemToReg;
reg        EXMEM_RegWrite;

wire [1:0]  bypassA;
wire [1:0]  bypassB;
wire [31:0] ALUInA;
wire [31:0] ALUInB;
wire [31:0] bypassOutB;
wire [31:0] ALUOut;
wire        Zero;


// MUXES at ALU inputs
//
// Code goes here       
assign ALUInA = (bypassA == 0) ? IDEX_rdA:
  (bypassA == 1) ? EXMEM_ALUOut:
  MEMWB_wRegData;

assign bypassOutB = (bypassB == 0) ? IDEX_rdB:
  (bypassB == 1) ? EXMEM_ALUOut:
  MEMWB_wRegData;

assign ALUInB = (IDEX_ALUSrc == 1'b1) ? IDEX_immediate:
  bypassOutB;


// ALU
//
ALU #(.N(N)) cpu_alu (
   // Code goes here 
   .out(ALUOut),
   .zero(Zero),
   .inA(ALUInA),
   .inB(ALUInB),
   .ALUControl(IDEX_ALUControl)
  );

  
// Forwarding/Bypass module
//
Control_Bypass_EX control_bypass (
    // Code goes here 
    .bypassA(bypassA),
    .bypassB(bypassB),
    .idex_rs1(IDEX_rs1),
    .idex_rs2(IDEX_rs2),
    .exmem_rd(EXMEM_rd),
    .memwb_rd(MEMWB_rd),
    .exmem_regwrite(EXMEM_RegWrite),
    .memwb_regwrite(MEMWB_RegWrite)
);


// EXMEM pipeline register
//
 always @(posedge clock or negedge reset)
  begin 
    if (reset == 1'b0)     
      begin
       EXMEM_ALUOut <= 32'b0;    
       EXMEM_rd <= 5'b0;
       EXMEM_MemWriteData <= 32'b0;
       EXMEM_Zero <= 1'b0;
       EXMEM_BranchEQ <= 1'b0;
       EXMEM_BranchNEQ <= 1'b0;
       EXMEM_MemRead <= 1'b0;
       EXMEM_MemWrite <= 1'b0;
       EXMEM_MemToReg <= 1'b0;                  
       EXMEM_RegWrite <= 1'b0;
      end 
    else 
      begin
       EXMEM_ALUOut <= ALUOut;    
       EXMEM_rd <= IDEX_rd;
       EXMEM_MemWriteData <= bypassOutB;
       EXMEM_Zero <= Zero;
       EXMEM_BranchEQ <= IDEX_BranchEQ;
       EXMEM_BranchNEQ <= IDEX_BranchNEQ;
       EXMEM_MemRead <= IDEX_MemRead;
       EXMEM_MemWrite <= IDEX_MemWrite;
       EXMEM_MemToReg <= IDEX_MemToReg;                  
       EXMEM_RegWrite <= IDEX_RegWrite;
      end
  end 
      
/***************************************************************
* Memory (MEM) Stage
***************************************************************/


// MEM/WB
reg [31:0] MEMWB_DMemOut;
reg [31:0] MEMWB_ALUOut;
reg [4:0]  MEMWB_rd;
reg        MEMWB_MemToReg;
reg        MEMWB_RegWrite;

wire [31:0] DMemOut;
wire [31:0] MEMWB_wRegData;



// Data Memory
//
// Assumption:
// Memory is word-addressed internally, so we use addr[11:2]
// to select one of 1024 32-bit words.
// 
  Memory cpu_DMem (
    // Code goes here 
    /*###############-Na tsekarw ta connections-##################*/
    .clock(clock),
    .ren(EXMEM_MemRead),
    .wen(EXMEM_MemWrite),
    .dout(DMemOut),
    .din(EXMEM_MemWriteData),
    .addr(EXMEM_ALUOut) //not sure about that 
  );


// MEMWB pipeline register
//
 always @(posedge clock or negedge reset)
  begin 
    if (reset == 1'b0)     
      begin
       MEMWB_DMemOut <= 32'b0;    
       MEMWB_ALUOut <= 32'b0;
       MEMWB_rd <= 5'b0;
       MEMWB_MemToReg <= 1'b0;                  
       MEMWB_RegWrite <= 1'b0;
      end 
    else 
      begin
      // Code goes here 
      MEMWB_DMemOut <= DMemOut;    
      MEMWB_ALUOut <= EXMEM_ALUOut;
      MEMWB_rd <= EXMEM_rd;
      MEMWB_MemToReg <= EXMEM_MemToReg;                  
      MEMWB_RegWrite <= EXMEM_RegWrite;
      end
  end


/***************************************************************
* Write Back(WB) Stage
***************************************************************/

 // MUX of WB stage
 //
 
 // Code goes here 
assign MEMWB_wRegData = (MEMWB_MemToReg == 1) ?  MEMWB_DMemOut: MEMWB_ALUOut;


endmodule
