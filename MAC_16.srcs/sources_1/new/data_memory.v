`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 24.05.2026 16:56:46
// Design Name: 
// Module Name: data_memory
// Project Name: 
// Target Devices: 
// Tool Versions: 
// Description: 
// 
// Dependencies: 
// 
// Revision:
// Revision 0.01 - File Created
// Additional Comments:
// 
//////////////////////////////////////////////////////////////////////////////////


module data_memory(
    input         clk,
    input         mem_rd,
    input         mem_wr,
    input  [15:0] addr,
    input  [15:0] wr_data,
    output reg [15:0] rd_data
);

    reg [15:0] mem [255:0];  // 256 words of data memory

    // Load initial data (weights, inputs)
    initial begin
        $readmemh("data.hex", mem);
    end

    // Read (combinational)
    always @(*) begin
        if (mem_rd)
            rd_data = mem[addr];
        else
            rd_data = 16'b0;
    end

    // Write (sequential)
    always @(posedge clk) begin
        if (mem_wr)
            mem[addr] <= wr_data;
    end

endmodule
