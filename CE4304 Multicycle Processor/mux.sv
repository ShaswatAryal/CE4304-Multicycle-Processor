`include "parameters.sv"

module mux2to1 #(parameter W1 = DATABUS_SIZE, parameter W2 = DATABUS_SIZE, parameter WO = DATABUS_SIZE)(input0, input1, select, out);
  input [W1-1:0] input0;
  input [W2-1:0] input1;
  input select;
  output reg [WO-1:0] out;
  
  always @(*) begin
    
    if (select == 0)
      out <= input0;
    else 
      out <= input1;
    
  end
  
endmodule

module mux4to1 #(parameter W = DATABUS_SIZE)(input0, input1, input2, input3, select, out);
  input [W-1:0] input0;
  input [W-1:0] input1;
  input [W-1:0] input2;
  input [W-1:0] input3;
  input [1:0] select;
  output reg [W-1:0] out;
  
  always @(*) begin
    if(select == 0)
      out <= input0;
    else if(select == 1)
      out <= input1;
    else if(select == 2)
      out <= input2;
    else
      out <= input3;
    
  end
  
endmodule

module flop(clk, d, q);
  input clk;
  input [DATABUS_SIZE-1:0] d;
  output reg [DATABUS_SIZE-1:0] q;
  
  always @(posedge clk)
    q <= d;
  
endmodule

module flopen #(parameter WIDTH = DATABUS_SIZE)(clk, en, d, q);
  input clk, en;
  input [WIDTH-1:0] d;
  output reg [WIDTH-1:0] q;
  
  always @(posedge clk)
    if(en)
      q <= d;
  
endmodule

module flopenr #(parameter WIDTH = DATABUS_SIZE)(clk, en, reset, d, q);
  input clk, en, reset;
  input [WIDTH-1:0] d;
  output reg [WIDTH-1:0] q;

  always @(posedge clk)
    if(reset)
      q <= 0;
    else if(en)
      q <= d;
  
endmodule