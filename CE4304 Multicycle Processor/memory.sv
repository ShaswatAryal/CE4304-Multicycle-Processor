`include "parameters.sv"

module instruction_memory(address, instruction);
  input [ADDR_BUS_WIDTH-1:0] address;
  output reg [INSTRUCTION_WIDTH-1:0] instruction;
  
  reg [INSTRUCTION_WIDTH-1:0] mem [(1<<ADDR_BUS_WIDTH)-1:0];
  
  always @(*) begin
    instruction = mem[address];
  end
  
endmodule

module data_memory(clk, MemRead, MemWrite, address, write_data, read_data);
  input clk;
  input MemRead, MemWrite;
  
  input [DATABUS_SIZE-1:0] write_data;
  output reg [DATABUS_SIZE-1:0] read_data;
  
  input [ADDR_BUS_WIDTH-1:0] address;
  
  reg [DATABUS_SIZE-1:0] mem [(1<<ADDR_BUS_WIDTH)-1:0];
  
  always @(*) begin
    if(MemRead)
      read_data = mem[address];
    else
      read_data = 0;
  end
  
  always @(posedge clk) begin
    if(MemWrite)
      mem[address] <= write_data;
    
  end
  
endmodule