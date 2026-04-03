// The code below demonstrates the behaviour of the ALU and the operations that it can perform

module alu(
    input [31:0] a,b,
    input [2:0] sel,
    output reg [31:0] out,
    output zero, carry, overflow
);

reg [32:0] outn;

always @(*) begin
    outn=33'b0;
    case(sel)
    3'b000:outn={1'b0,a}+{1'b0,b}; // ADD
    3'b001:outn={1'b0,a}-{1'b0,b}; // SUBTRACT
    3'b010:outn={1'b0,a&b}; // BITWISE AND
    3'b011:outn={1'b0,a|b}; // BITWISE OR
    3'b100:outn={1'b0,a^b}; // BITWISE XOR
    3'b101:outn={1'b0,a<<1}; // LEFT SHIFT
    3'b110:outn={1'b0,a>>1}; // RIGHT SHIFT
    default:outn=33'b0;
    endcase

    out=outn[31:0];
end

assign carry = (sel == 3'b000) ? outn[32] : // CARRY FLAG
               (sel == 3'b001) ? ~outn[32] : 1'b0;
assign zero = (outn[31:0] == 32'b0); // ZERO FLAG
assign overflow = (sel == 3'b000)? // OVERFLOW FLAG
                  ((a[31] == b[31]) && (a[31] != outn[31])):
                  ((sel == 3'b001)?
                  (a[31] != b[31]) && (a[31] != outn[31]):
                  1'b0);

endmodule