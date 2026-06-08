`include "parameters.sv"
`include "alu.sv"
`include "mux.sv"
`include "decode.sv"
`include "regfile.sv"
`include "memory.sv"

module datapath(clk, reboot, IRWrite, PCWrite, PCWriteCond, PCSource, MemRead, MemWrite, RegWrite, RegDst, MemtoReg, ALUSrcA, ALUSrcB,
                ALUOp, opcode);
  
  reg [INSTRUCTION_WIDTH-1:0] instruction;
  reg [ADDR_BUS_WIDTH-1:0] PC, mem_addr;
  reg [DATABUS_SIZE-1:0] Areg, Breg, ALUOut, MDR;
  
  wire [REGFILE_ADDR_SIZE-1:0] Register_R1;
  wire [REGFILE_ADDR_SIZE-1:0] Register_R2;
  wire [REGFILE_ADDR_SIZE-1:0] Register_Rd;
  output [OPCODE_WIDTH-1:0] opcode;
  
  wire [ADDR_BUS_WIDTH-1:0] NextPC;
  wire [DATABUS_SIZE-1:0] d_mem, write_data, Aout, Bout, ALUresult;
  wire [INSTRUCTION_WIDTH-1:0] i_mem;
  wire [REGFILE_ADDR_SIZE-1:0] read_addr1, read_addr2, write_addr;
  
  wire [ALU_BITS-1:0] alucode;
  
  wire [IMMEDIATE_WIDTH-1:0] imm;
  wire [DATABUS_SIZE-1:0] BusA;
  wire [DATABUS_SIZE-1:0] BusB;

  wire Z;
  
  input [1:0] ALUOp, ALUSrcB, PCSource;
  input clk, reboot, ALUSrcA, IRWrite, PCWrite, PCWriteCond, RegDst, RegWrite, MemtoReg, MemRead, MemWrite;
  
  always @(posedge clk or posedge reboot) begin
    if(reboot)
      PC <= 10'h200;
    else if (PCWrite | (PCWriteCond & Z))
      PC <= NextPC;
  end

  instruction_memory imem(.address(PC), .instruction(i_mem));
  
  flopenr #(.WIDTH(INSTRUCTION_WIDTH)) ir_reg(.clk(clk), .en(IRWrite), .reset(reboot), .d(i_mem), .q(instruction));
  
  decode dec(.instruction(instruction), .Register_R1(Register_R1), .Register_R2(Register_R2), .Register_Rd(Register_Rd), .immediate(imm),
             .opcode(opcode));
  
  mux2to1 #(.W1(REGFILE_ADDR_SIZE), .W2(REGFILE_ADDR_SIZE), .WO(REGFILE_ADDR_SIZE)) regmux(.input0(Register_R2), .input1(Register_Rd),
                                                                                           .out(write_addr), .select(RegDst));
  
  mux2to1 d_mux(.input0(ALUOut), .input1(MDR), .out(write_data), .select(MemtoReg));
  
  regfile regfile1(.clk(clk), .read_data1(BusA), .read_data2(BusB), .write_data(write_data), .read_addr1(Register_R1), .read_addr2(Register_R2),
                   .write_enable(RegWrite), .write_addr(write_addr));
  
  flop a_reg(.clk(clk), .d(BusA), .q(Areg));
  flop b_reg(.clk(clk), .d(BusB), .q(Breg));
  
  mux2to1 #(.W1(ADDR_BUS_WIDTH)) a_mux(.input0(PC), .input1(Areg), .out(Aout), .select(ALUSrcA));
  
  wire [DATABUS_SIZE-1:0] imm_signext = {{(DATABUS_SIZE-IMMEDIATE_WIDTH){instruction[IMMEDIATE_WIDTH-1]}}, instruction[IMMEDIATE_WIDTH-1:0]};
  mux4to1 b_mux(.input0(Breg), .input1(24'd4), .input2(imm_signext),
                .input3(imm_signext << 2), .out(Bout), .select(ALUSrcB));
  
  ALU_control alucont(.ALUOp(ALUOp), .instruction(instruction), .alucode(alucode));
  
  ALU alu(.input1(Aout), .input2(Bout), .result(ALUresult), .alucode(alucode), .Z(Z));
  
  flop alu_reg(.clk(clk), .d(ALUresult), .q(ALUOut));
  
  wire [ADDR_BUS_WIDTH-1:0] data_addr = ALUOut[ADDR_BUS_WIDTH-1:0];
  
  data_memory dmem(.clk(clk), .MemRead(MemRead), .MemWrite(MemWrite), .address(data_addr), .write_data(Breg), .read_data(d_mem));
  flopenr mdr_reg(.clk(clk), .en(MemRead), .reset(reboot), .d(d_mem), .q(MDR));
  
  wire [ADDR_BUS_WIDTH-1:0] PC_1 = PC + 4;
  wire [ADDR_BUS_WIDTH-1:0] jump_addr = {PC[ADDR_BUS_WIDTH-1:ADDR_BUS_WIDTH-2], instruction[7:0]};  
  
  mux4to1 #(.W(ADDR_BUS_WIDTH)) pc_mux(.input0(PC_1), .input1(ALUOut[9:0]), .input2(jump_addr), .input3(10'd0), .out(NextPC), .select(PCSource));
  
endmodule