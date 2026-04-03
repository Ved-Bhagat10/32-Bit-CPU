// Combines the execution core (core.v) and instruction memory, instruction register and program counter (instruction_memory.v) files

module cpu(
    input reset, clk,
    output zero, carry, overflow,
    output [31:0] result
);

    wire [15:0] inst;

    i_mem imem_inst (
        .clk(clk),
        .reset(reset),
        .inst(inst)
    );

    cpu_core core_inst (
        .clk(clk),
        .inst(inst),
        .zero(zero),
        .carry(carry),
        .overflow(overflow),
        .result(result)
    );

endmodule