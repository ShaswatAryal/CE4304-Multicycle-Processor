`ifndef PARAMETERS_SV
`define PARAMETERS_SV

parameter DATABUS_SIZE = 24;
parameter DATABUS_MSB = DATABUS_SIZE - 1;
parameter REGFILE_ADDR_SIZE = 5;
parameter REGFILE_NUM_REGS = (1 << REGFILE_ADDR_SIZE);
parameter ADDR_BUS_WIDTH = 10;
parameter INSTRUCTION_WIDTH = 32;
parameter IMMEDIATE_WIDTH = 12;
parameter OPCODE_WIDTH = 5;
parameter LOAD_ADDR = 'h200;

// ALU definitions
parameter ALU_BITS = 4;

parameter ADD = 0;
parameter SUB = 1;
parameter MULT = 2;
parameter DIV = 3;
parameter SLT = 4;

// Opcodes
parameter OPCODE_DATA = 0;
parameter OPCODE_LW = 1;
parameter OPCODE_SW = 2;
parameter OPCODE_JUMP = 3;
parameter OPCODE_BRANCH = 4;

// Controller states
parameter STATE_IF = 0;
parameter STATE_ID = 1;
parameter STATE_MAC = 2;
parameter STATE_MEMACCR = 3;
parameter STATE_WRITE_BACK = 4;
parameter STATE_MEMACCW = 5;
parameter STATE_EXEC = 6;
parameter STATE_R_TYPE = 7;
parameter STATE_BRANCH_COMPLETION = 8;
parameter STATE_JUMP_COMPLETION = 9;

`endif