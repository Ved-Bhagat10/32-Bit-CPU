// Combines Control Unit (control_unit.v) and Datapath (datapath.v) files

module cpu_core(
    input clk,
    input [15:0] inst,
    output zero, carry, overflow,
    output [31:0] result
);

wire [2:0] rs1, rs2, rd, alu_sel;
wire we, imm;
wire [31:0] imm_data;

datapath dp_unit (
    .rs1(rs1),
    .rs2(rs2),
    .rd(rd),
    .alu_sel(alu_sel),
    .clk(clk),
    .we(we),
    .imm(imm),
    .imm_data(imm_data),
    .zero(zero),
    .carry(carry),
    .overflow(overflow),
    .result(result)
);

cu cu_unit (
    .inst(inst),
    .rs1(rs1),
    .rs2(rs2),
    .rd(rd),
    .alu_sel(alu_sel),
    .we(we),
    .imm(imm),
    .imm_data(imm_data)
);

endmodule