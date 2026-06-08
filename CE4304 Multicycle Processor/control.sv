// Code your design here
`include "parameters.sv"

module control_synth_fsm(clk, reboot, opcode,
               ALUSrcA,
               IRWrite,
               ALUSrcB,
               ALUOp,
               PCWrite,
               PCSource,
               PCWriteCond,
               RegDst,
               RegWrite,
               MemtoReg,
               MemRead,
               MemWrite);
  input clk;
  input reboot;
  input [OPCODE_WIDTH-1:0] opcode;
  
  output reg [1:0] ALUOp, ALUSrcB, PCSource;
  output reg ALUSrcA, IRWrite, PCWrite, PCWriteCond, RegDst, RegWrite, MemtoReg, MemRead, MemWrite;
  
  reg [0:3] present_state;
  reg [0:3] next_state;
  
  always @ (reboot or posedge clk) begin
    if(reboot)   
       present_state <= STATE_IF;
    else 
      present_state <= next_state;
  end
  
  // Calculate the output and next state.
  always @ (opcode or present_state) begin
    case (present_state)
      STATE_IF: begin
        MemRead <= 1;
        ALUSrcA <= 0;
        IRWrite <= 1;
        ALUSrcB <= 2'b01;
        ALUOp <= 00;
        PCWrite <= 1;
        PCSource <= 2'b00;
        next_state <= STATE_ID;
      end
      STATE_ID: begin
        ALUSrcA <= 0;
        ALUSrcB <= 2'b11;
        ALUOp <= 2'b00;
        case (opcode)
          OPCODE_DATA: next_state <= STATE_EXEC;
          OPCODE_LW: next_state <= STATE_MAC;
          OPCODE_SW: next_state <= STATE_MAC;
          OPCODE_BRANCH: next_state <= STATE_BRANCH_COMPLETION;
          OPCODE_JUMP: next_state <= STATE_JUMP_COMPLETION;
        endcase
      end
      STATE_MAC: begin
        ALUSrcA <= 1;
        ALUSrcB <= 2'b10;
        ALUOp <= 2'b00;
        case(opcode)
          OPCODE_LW: next_state <= STATE_MEMACCR;
          OPCODE_SW: next_state <= STATE_MEMACCW;
        endcase
      end
      STATE_MEMACCR: begin
        MemRead <= 1;
        next_state <= STATE_WRITE_BACK;
      end
      STATE_MEMACCW: begin
        MemWrite <= 1;
        next_state <= STATE_IF;
      end
      STATE_WRITE_BACK: begin
        RegDst <= 0;
        RegWrite <= 1;
        MemtoReg <= 1;
        next_state <= STATE_IF;
      end
      STATE_EXEC: begin
        ALUSrcA <= 1;
        ALUSrcB <= 2'b00;
        ALUOp <= 2'b10;
        next_state <= STATE_R_TYPE;
      end
      STATE_R_TYPE: begin
        RegDst <= 1;
        RegWrite <= 1;
        MemtoReg <= 0;
        next_state <= STATE_IF;
      end
      STATE_BRANCH_COMPLETION: begin
        ALUSrcA <= 1;
        ALUSrcB <= 2'b00;
        ALUOp <= 2'b01;
        PCWrite <= 1;
        PCWriteCond <= 1;
        PCSource <= 2'b01;
        next_state <= STATE_IF;
      end
      STATE_JUMP_COMPLETION: begin
        PCWrite <= 1;
        PCSource <= 2'b10;
        next_state <= STATE_IF;
      end
    endcase
  end
  
endmodule