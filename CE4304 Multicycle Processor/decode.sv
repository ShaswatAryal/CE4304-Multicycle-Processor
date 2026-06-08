`include "parameters.sv"

module decode (
  input [INSTRUCTION_WIDTH-1:0] instruction,
  output [REGFILE_ADDR_SIZE-1:0] Register_R1,
  output [REGFILE_ADDR_SIZE-1:0] Register_R2,
  output [REGFILE_ADDR_SIZE-1:0] Register_Rd,
  output [IMMEDIATE_WIDTH-1:0] immediate,
  output [OPCODE_WIDTH-1:0] opcode);
  
  assign opcode = instruction[31:27];
  assign Register_R1 = instruction[26:22];
  assign Register_R2 = instruction[21:17];
  assign Register_Rd = instruction[16:12];
  assign immediate = instruction[11:0];
  
endmodule
