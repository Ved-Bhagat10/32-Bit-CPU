// CPU
module cpu(
input reset,clk,
output zero,carry,overflow,
output [31:0] result);

wire [15:0] inst;

i_mem imem_inst(
    .clk(clk),
    .reset(reset),
    .inst(inst)
);
cpu_core core_inst(
    .clk(clk),
    .inst(inst),
    .zero(zero),
    .carry(carry),
    .overflow(overflow),
    .result(result)
);

endmodule


// Instruction Memory
module i_mem(
input clk, reset,
output reg [15:0] inst);

reg [3:0] pc;
integer i;

reg [15:0] inst_mem[0:15];

always @(posedge clk) begin
if(reset) begin
pc<=0;
inst<=0;
end else begin
inst<=inst_mem[pc];
pc<=pc+1;
end
end

initial begin
for(i=0;i<16;i=i+1)
inst_mem[i]=16'b0;
   
    // Load initial values
    inst_mem[0]  = 16'b111_001_0000000101; // R1 = 5
    inst_mem[1]  = 16'b111_010_0000001010; // R2 = 10
    inst_mem[2]  = 16'b111_011_0000010100; // R3 = 20
    inst_mem[3]  = 16'b111_100_0000000011; // R4 = 3


    // Arithmetic chain
    inst_mem[4]  = 16'b000_101_001_010_0000; // R5 = R1 + R2 = 15
    inst_mem[5]  = 16'b000_110_101_011_0000; // R6 = R5 + R3 = 35
    inst_mem[6]  = 16'b001_111_110_100_0000; // R7 = R6 - R4 = 32


    // Logical ops
    inst_mem[7]  = 16'b010_001_010_011_0000; // R1 = R2 & R3
    inst_mem[8]  = 16'b011_010_010_011_0000; // R2 = R2 | R3
    inst_mem[9]  = 16'b100_011_001_001_0000; // R3 = R1 ^ R1 -> 0


    // Shift ops
    inst_mem[10] = 16'b101_100_001_000_0000; // R4 = R1 << 1
    inst_mem[11] = 16'b110_101_010_000_0000; // R5 = R2 >> 1


    inst_mem[12] = 16'b111_001_1111111111; // R1 = 1023
    inst_mem[13] = 16'b111_010_0000000001; // R2 = 1
    inst_mem[14] = 16'b000_011_001_010_0000; // R3 = R1 + R2 (wraps lower bits)


    // End (NOP-like)
    inst_mem[15] = 16'b000_000_000_000_0000;
end

endmodule


// Core
module cpu_core(
input clk,
input [15:0] inst,
output zero,carry,overflow,
output [31:0] result);

wire [2:0] rs1,rs2,rd,alu_sel;
wire we,imm;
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

cu cu_unit(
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


// Control Unit
module cu (
    input [15:0] inst,
    output reg [2:0] rs1, rs2, rd, alu_sel,
    output reg we, imm,
    output reg [31:0] imm_data
);

// Instruction format:
// [15:13] opcode
// [12:10] rd
// [9:7]   rs1
// [6:4]   rs2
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


// Datapath
module datapath(
input [2:0] rs1,rs2,rd,
input [2:0] alu_sel,
input clk,we,imm,
input [31:0] imm_data,
output zero,carry,overflow,
output [31:0] result );

wire [31:0] rd1,rd2,wd;

assign wd=imm?imm_data:result;

regf regf_inst(
    .rs1(rs1),
    .rs2(rs2),
    .rd(rd),
    .clk(clk),
    .wd(wd),
    .rd1(rd1),
    .rd2(rd2),
    .we(we)
);

alu alu_inst(
    .a(rd1),
    .b(rd2),
    .sel(alu_sel),
    .out(result),
    .zero(zero),
    .carry(carry),
    .overflow(overflow)
);

endmodule


// ALU
module alu(a,b,sel,out,zero,carry,overflow);

input [31:0] a,b;
input [2:0] sel;
output reg [31:0] out;
output zero,carry,overflow;

reg [32:0] outn;

always @(*) begin
outn = 33'b0;
case(sel)
3'b000:outn={1'b0,a} + {1'b0,b};
3'b001:outn={1'b0,a} - {1'b0,b};
3'b010:outn={1'b0,a&b};
3'b011:outn={1'b0,a|b};
3'b100:outn={1'b0,a^b};
3'b101:outn={1'b0,a<<1};
3'b110:outn={1'b0,a>>1};
default:outn=33'b0;
endcase

out=outn[31:0];
end

assign zero = (outn[31:0] == 32'b0);
assign carry = (sel == 3'b000) ? outn[32] : 
               (sel == 3'b001) ? ~outn[32] : 1'b0;
assign overflow = (sel == 3'b000)?
                  ((a[31] == b[31]) && (outn[31] != a[31])):
                  (sel == 3'b001)?
                  ((a[31] != b[31]) && (outn[31] != a[31])):
                  1'b0;

endmodule


// Register File
module regf(
input clk,we,
input [2:0] rs1,rs2,rd,
input [31:0] wd,
output [31:0] rd1,rd2);

reg [31:0] regfile [7:0];
integer i;

always @(posedge clk) begin
if(we) begin
regfile[rd] <= wd;
end
end
initial begin
for(i=0;i<8;i=i+1)
regfile[i]=32'b0;
end

assign rd1=regfile[rs1];
assign rd2=regfile[rs2];


endmodule