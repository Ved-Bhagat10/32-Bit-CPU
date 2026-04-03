// The code below demonstrates the decoding process of fetched instructions and
// generation of conrol signals

module cu (
    input [15:0] inst,
    output reg [2:0] rs1, rs2, rd, alu_sel,
    output reg we, imm,
    output reg [31:0] imm_data
);

// Instruction format:
// [15:13] opcode
// [12:10] rd
// when opcode is between 3'b000 - 3'b110:
// [9:7]   rs1
// [6:4]   rs2
// when opcode is 3'b111:
// [9:0]   immediate

always @(*) begin
    // default values
    rd       = inst[12:10];
    rs1      = 3'b000;
    rs2      = 3'b000;
    imm_data = 32'b0;
    imm      = 0;
    we       = 0;
    alu_sel  = 3'b000;

    case(inst[15:13])
        3'b000, 3'b001, 3'b010, 3'b011,
        3'b100, 3'b101, 3'b110: begin
            rs1 = inst[9:7];
            rs2 = inst[6:4];
            alu_sel = inst[15:13];
            we = 1;
        end

        3'b111: begin
            imm = 1;
            we  = 1;
            imm_data = {22'b0, inst[9:0]};
        end
    endcase
end

endmodule