`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 24.05.2026 16:54:15
// Design Name: 
// Module Name: program_counter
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


module program_counter(
    input         clk,
    input         rst,
    input         jump_en,
    input         jz_en,
    input         jn_en,
    input         loop_en,
    input         call_en,
    input         ret_en,
    input         zero,
    input         negative,
    input  [15:0] jump_addr,
    input  [15:0] loop_reg,
    input  [15:0] ret_addr,
    output reg [15:0] pc
);

    reg [15:0] rep_counter;
    reg in_rep;

    always @(posedge clk or posedge rst) begin
        if (rst) begin
            pc <= 16'b0;
            rep_counter <= 16'b0;
            in_rep <= 1'b0;
        end
        else if (in_rep) begin
            if (rep_counter > 1) begin
                rep_counter <= rep_counter - 1;
                pc <= pc; // Freeze PC to repeat instruction
            end else begin
                in_rep <= 1'b0;
                pc <= pc + 1; // Unfreeze PC
            end
        end
        else if (ret_en)
            pc <= ret_addr;            // return from function

        else if (call_en)
            pc <= jump_addr;           // jump to function

        else if (jump_en)
            pc <= jump_addr;           // unconditional jump

        else if (jz_en && zero)
            pc <= jump_addr;           // jump if zero

        else if (jn_en && negative)
            pc <= jump_addr;           // jump if negative

        else if (loop_en && jump_addr == 16'b0) begin
            if (loop_reg > 0) begin
                in_rep <= 1'b1;
                rep_counter <= loop_reg;
                pc <= pc + 1; // Advance to the instruction to be repeated
            end else begin
                pc <= pc + 1; // Skip if loop count is 0
            end
        end

        else if (loop_en && loop_reg != 16'b0)
            pc <= jump_addr;           // loop back if counter != 0

        else
            pc <= pc + 1;              // normal - next instruction
    end

endmodule
