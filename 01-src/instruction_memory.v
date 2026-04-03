// The code below demonstrates how instructions are fetched from instruction memory
// and how program counters increment after the execution of instructions

module i_mem(
    input clk, reset,
    output reg [15:0] inst
);

    reg [3:0] pc;
    integer i; // integer used to initialise the instruction memory

    reg [15:0] inst_mem [0:15];

    always @(posedge clk) begin
        if (reset) begin // reset condition
            pc <= 0;
            inst <= 0;
        end 
        else begin // instruction fetch and incrementing the program counter
            inst <= inst_mem[pc];
            pc <= pc + 1;
        end
    end

    initial begin // Initialising the instruction memory
        for (i = 0; i < 16; i = i + 1)
            inst_mem[i] = 16'b0;
        // a trial code that will be used to test the system
   
        // Loading initial values
        inst_mem[0]  = 16'b111_001_0000000101; // R1 = 5
        inst_mem[1]  = 16'b111_010_0000001010; // R2 = 10
        inst_mem[2]  = 16'b111_011_0000010100; // R3 = 20
        inst_mem[3]  = 16'b111_100_0000000011; // R4 = 3

        // Arithmetic operations
        inst_mem[4]  = 16'b000_101_001_010_0000; // R5 = R1 + R2 = 15
        inst_mem[5]  = 16'b000_110_101_011_0000; // R6 = R5 + R3 = 35
        inst_mem[6]  = 16'b001_111_110_100_0000; // R7 = R6 - R4 = 32

        // Logical operations
        inst_mem[7]  = 16'b010_001_010_011_0000; // R1 = R2 & R3
        inst_mem[8]  = 16'b011_010_010_011_0000; // R2 = R2 | R3
        inst_mem[9]  = 16'b100_011_001_001_0000; // R3 = R1 ^ R1 -> 0

        // Shifting operations
        inst_mem[10] = 16'b101_100_001_000_0000; // R4 = R1 << 1
        inst_mem[11] = 16'b110_101_010_000_0000; // R5 = R2 >> 1
        

        inst_mem[12] = 16'b111_001_1111111111; // R1 = 1023
        inst_mem[13] = 16'b111_010_0000000001; // R2 = 1
        inst_mem[14] = 16'b000_011_001_010_0000; // R3 = R1 + R2 (wraps lower bits)

        // End (NOP-like)
        inst_mem[15] = 16'b000_000_000_000_0000;
    end

endmodule