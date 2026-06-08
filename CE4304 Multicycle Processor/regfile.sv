`include "parameters.sv"

module regfile(clk, read_data1, read_data2, write_data, read_addr1, read_addr2,
                write_enable, write_addr);
               
  output reg [DATABUS_SIZE-1:0] read_data1;
  output reg [DATABUS_SIZE-1:0] read_data2;
  input clk;
  input [DATABUS_SIZE-1:0] write_data;
  input [REGFILE_ADDR_SIZE-1:0] read_addr1; 
  input [REGFILE_ADDR_SIZE-1:0] read_addr2;
  input [REGFILE_ADDR_SIZE-1:0] write_addr;
  input write_enable;
 
  reg [DATABUS_SIZE-1:0] regfile_mem [REGFILE_NUM_REGS-1:0]; // totally LE
  
  always @(posedge clk)
      if (write_enable)
        regfile_mem[write_addr] <= write_data;
  
  always @(*) begin
    if(read_addr1 == 0)
      read_data1 = 0 ;
    else 
      read_data1 = regfile_mem[read_addr1];


    if(read_addr2 == 0)
      read_data2 = 0 ;
    else 
      read_data2 = regfile_mem[read_addr2];
  end

endmodule