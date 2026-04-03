// Testbench for observing carry and overflow cases

`timescale 1ns/1ps

module cpu_flags_tb();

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

always #5 clk = ~clk;

initial begin
    $display("Time | PC | Result | Carry Overflow");
    $monitor("%4t | %2d | %h |   %b      %b",
              $time,
              uut.imem_inst.pc,
              result,
              carry,
              overflow);
end

initial begin
    clk = 0;
    reset = 1;

    #10;
    reset = 0;

    // Test 1: Carry
    uut.core_inst.dp_unit.regf_inst.regfile[1] = 32'hFFFFFFFF;
    uut.core_inst.dp_unit.regf_inst.regfile[2] = 32'h00000001;

    uut.imem_inst.inst_mem[0] = 16'b000_011_001_010_0000;

    #20;

    // Test 2: Overflow
    uut.core_inst.dp_unit.regf_inst.regfile[1] = 32'h7FFFFFFF;
    uut.core_inst.dp_unit.regf_inst.regfile[2] = 32'h00000001;

    uut.imem_inst.inst_mem[1] = 16'b000_011_001_010_0000;

    #40;

    $finish;
end

endmodule