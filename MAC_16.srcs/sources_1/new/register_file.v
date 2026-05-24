`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 24.05.2026 16:41:55
// Design Name: 
// Module Name: register_file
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


module register_file(
    input  clk,
    input  rst,
    input  wr_en,
    input  [3:0]  rd_addr,   // destination register
    input  [3:0]  rs1_addr,  // source 1
    input  [3:0]  rs2_addr,  // source 2
    input  [15:0] wr_data,   // data to write
    output [15:0] rs1_data,  // source 1 output
    output [15:0] rs2_data   // source 2 output
);

    reg [15:0] regs [15:0];  // 16 registers × 16 bits
    integer i;

    // Read (combinational)
    assign rs1_data = (rs1_addr == 4'b0000) ? 16'b0 : regs[rs1_addr];
    assign rs2_data = (rs2_addr == 4'b0000) ? 16'b0 : regs[rs2_addr];

    // Write (sequential)
    always @(posedge clk or posedge rst) begin
        if (rst) begin
            for (i = 0; i < 16; i = i + 1)
                regs[i] <= 16'b0;
        end
        else if (wr_en && rd_addr != 4'b0000)
            regs[rd_addr] <= wr_data;
    end

endmodule
