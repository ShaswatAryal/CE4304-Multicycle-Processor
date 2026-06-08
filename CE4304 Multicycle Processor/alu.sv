`include "parameters.sv"

module ALU (input1, input2, result, alucode, C, N, V, Z);
  input [DATABUS_SIZE-1:0] input1;
  input [DATABUS_SIZE-1:0] input2;
  output reg [DATABUS_SIZE-1:0] result;
  output reg C, N, V, Z;
  input [ALU_BITS-1:0] alucode;
  
  always @(*)
    case (alucode)
      
      ADD: {C, result} <= input1 + input2;
      SUB: {C, result} <= input1 - input2;
      MULT: {C, result} <= input1 * input2;
      DIV: {C, result} <= input1 / input2;
      SLT: {C, result} <= input1 <= input2;
      
    endcase
  
  always @ (result)
    begin
      if(result == 0)
        Z = 1;
      else
        Z = 0;
      if(result < 0)
        N = 1;
      else
        N = 0;
    end
endmodule

module ALU_control(ALUOp, instruction, alucode);
  input [1:0] ALUOp;
  input [INSTRUCTION_WIDTH-1:0] instruction;
  output reg [ALU_BITS-1:0] alucode;

  wire [5:0] funct = instruction[5:0];

  always @(*) begin
    case (ALUOp)
      2'b00: alucode <= ADD;
      2'b01: alucode <= SUB;
      2'b10:
        case (funct) // R-type
          6'h20: alucode <= ADD;   // funct = 100000
          6'h10: alucode <= SUB;   // funct = 010000
          6'h08: alucode <= MULT;  // funct = 001000
          6'h04: alucode <= DIV;   // funct = 000100
          6'h02: alucode <= SLT;   // funct = 000010
          default: alucode <= ADD;
        endcase
      default:
        alucode <= ADD;
    endcase
  end
endmodule