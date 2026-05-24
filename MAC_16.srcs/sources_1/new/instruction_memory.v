`timescale 1ns / 1ps
module instruction_memory(
    input  [15:0] pc,
    output [15:0] instruction
);
    reg [15:0] mem [255:0];
    initial $readmemh("program.hex", mem);
    assign instruction = mem[pc[7:0]];
endmodule