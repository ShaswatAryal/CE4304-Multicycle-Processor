module testbench();
  reg clk = 0;
  reg reboot;
  
  always #10 clk = ~clk;
  
  multicycle_cpu uut(.clk(clk), .reboot(reboot));
  
  initial begin
    $dumpfile("dump.vcd"); $dumpvars;
	reboot = 1;
    
    #50;
    reboot = 0;
    uut.dp.dmem.mem[10'h10] = 24'd20; // store 20 in 0x10 = A
    uut.dp.dmem.mem[10'h20] = 24'd22; // store 22 in 0x20 = B
    uut.dp.dmem.mem[10'h30] = 24'd00; // keep 0x30 open for result = C
    
    $display("Initial Data Memory");
    $display("Mem[0x10] = %0d", uut.dp.dmem.mem[10'h10]);
    $display("Mem[0x20] = %0d", uut.dp.dmem.mem[10'h20]);
    $display("Mem[0x30] = %0d", uut.dp.dmem.mem[10'h30]);
    
    uut.dp.imem.mem[10'h204] = 32'b00001_00000_00001_00000_000000_010000; // lw R1, 16(0)
    uut.dp.imem.mem[10'h208] = 32'b00001_00000_00010_00000_000000_100000; // lw R2, 32(0)
    uut.dp.imem.mem[10'h20c] = 32'b00000_00001_00010_00011_000000_100000; // add Rd, R1, R2
    uut.dp.imem.mem[10'h210] = 32'b00010_00000_00011_00000_000000_110000; // sw Rd, 48(0)

    repeat(30) @(posedge clk);
    
    if(uut.dp.dmem.mem[10'h030] == 24'd42) begin
      $display("Program Success!");
      $display("Mem[0x10] = %0d", uut.dp.dmem.mem[10'h10]);
      $display("Mem[0x20] = %0d", uut.dp.dmem.mem[10'h20]);
      $display("Mem[0x30] = %0d", uut.dp.dmem.mem[10'h30]);
    end
    else begin
      $display("Program Failure :(");
      $display("Mem[0x10] = %0d", uut.dp.dmem.mem[10'h10]);
      $display("Mem[0x20] = %0d", uut.dp.dmem.mem[10'h20]);
      $display("Mem[0x30] = %0d", uut.dp.dmem.mem[10'h30]);
    end

    $finish;
   
  end
endmodule
