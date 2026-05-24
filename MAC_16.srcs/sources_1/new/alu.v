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


module alu(
    input  [15:0] a,
    input  [15:0] b,
    input  [3:0]  op,
    output reg [15:0] result,
    output zero,
    output negative,
    output carry
);

    reg [16:0] temp; // 17-bit to catch carry

    always @(*) begin
        temp = 0;
        case(op)
            4'h2: temp = a + b;          // ADD
            4'h3: temp = a - b;          // SUB
            4'h4: temp = a * b;          // MUL (baseline)
            default: temp = 0;
        endcase
        result = temp[15:0];
    end

    assign zero     = (result == 16'b0);
    assign negative = result[15];        // MSB = sign bit
    assign carry    = temp[16];          // overflow bit

endmodule