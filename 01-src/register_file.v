// The code below shows the register file i.e. the group of registers from where the data will be fetched and store to.

module regf(
    input clk,we,
    input [2:0] rs1,rs2,rd,
    input [31:0] wd,
    output [31:0] rd1,rd2
);

reg [31:0] regfile [7:0];
integer i; // integer defined to initialize registers

always @(posedge clk) begin
    if(we) begin
        regfile[rd] <= wd;
    end
end

initial begin // initialising the registers
    for(i=0;i<8;i=i+1)
    regfile[i] = 32'b0;
end

// asynchronous write to ALU
assign rd1 = regfile[rs1];
assign rd2 = regfile[rs2];

endmodule

