// Combines register file (register_file.v) and ALU (alu.v) files

module datapath(
    input [2:0] rs1, rs2, rd,
    input [2:0] alu_sel,
    input clk, we, imm,
    input [31:0] imm_data,
    output zero, carry, overflow,
    output [31:0] result
);

wire [31:0] rd1, rd2, wd;

// MUX to either write immediate data or result of ALU to register file
assign wd = imm ? imm_data : result;

regf rf_inst (
    .rs1(rs1),
    .rs2(rs2),
    .rd(rd),
    .clk(clk),
    .wd(wd),
    .rd1(rd1),
    .rd2(rd2),
    .we(we)
);

alu alu_inst (
    .a(rd1),
    .b(rd2),
    .sel(alu_sel),
    .out(result),
    .zero(zero),
    .carry(carry),
    .overflow(overflow)
);

endmodule