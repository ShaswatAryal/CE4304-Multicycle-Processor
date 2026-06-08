`include "parameters.sv"
`include "datapath.sv"
`include "control.sv"

module multicycle_cpu(clk, reboot);

  input clk, reboot;
  
  wire IRWrite, PCWrite, PCWriteCond;
  wire [1:0] PCSource, ALUSrcB, ALUOp;
  wire MemRead, MemWrite;
  wire RegWrite, RegDst, MemtoReg;
  wire ALUSrcA;
  wire [OPCODE_WIDTH-1:0] opcode;

  control_synth_fsm control(
    .clk         (clk),
    .reboot      (reboot),
    .opcode      (opcode),
    .ALUSrcA     (ALUSrcA),
    .IRWrite     (IRWrite),
    .ALUSrcB     (ALUSrcB),
    .ALUOp       (ALUOp),
    .PCWrite     (PCWrite),
    .PCSource    (PCSource),
    .PCWriteCond (PCWriteCond),
    .RegDst      (RegDst),
    .RegWrite    (RegWrite),
    .MemtoReg    (MemtoReg),
    .MemRead     (MemRead),
    .MemWrite    (MemWrite));
  
  datapath dp(
    .clk        (clk),
    .reboot     (reboot),
    .IRWrite    (IRWrite),
    .PCWrite    (PCWrite),
    .PCWriteCond(PCWriteCond),
    .PCSource   (PCSource),
    .MemRead    (MemRead),
    .MemWrite   (MemWrite),
    .RegWrite   (RegWrite),
    .RegDst     (RegDst),
    .MemtoReg   (MemtoReg),
    .ALUSrcA    (ALUSrcA),
    .ALUSrcB    (ALUSrcB),
    .ALUOp      (ALUOp),
    .opcode(opcode));
  
endmodule