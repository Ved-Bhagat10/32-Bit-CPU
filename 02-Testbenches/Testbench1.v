// Testbench for observing the operations

`timescale 1ns/1ps

module process2_tb();

reg clk;
reg reset;

wire [31:0] result;
wire zero, carry, overflow;

cpu uut (
    .clk(clk),
    .reset(reset),
    .zero(zero),
    .carry(carry),
    .overflow(overflow),
    .result(result)
);

wire [15:0] inst = uut.imem_inst.inst;

wire [2:0] opcode = inst[15:13];
wire [2:0] rd     = inst[12:10];
wire [2:0] rs1    = inst[9:7];
wire [2:0] rs2    = inst[6:4];
wire [9:0] imm    = inst[9:0];

wire we       = uut.core_inst.cu_unit.we;
wire imm_sel  = uut.core_inst.cu_unit.imm;
wire [2:0] alu_sel = uut.core_inst.cu_unit.alu_sel;

wire [3:0] pc = uut.imem_inst.pc;


always #5 clk = ~clk;


initial begin
    $display("Time | PC | OP | rd rs1 rs2 | we imm | ALU | result | Z C V");
    $monitor("%4t | %2d | %3b | %d  %d  %d |  %b   %b  | %3b | %h | %b %b %b",
              $time,
              pc,
              opcode,
              rd, rs1, rs2,
              we, imm_sel,
              alu_sel,
              result,
              zero, carry, overflow);
end


initial begin
    clk = 0;
    reset = 1;

    #10;
    reset = 0;

    #200;

    $finish;
end

endmodule