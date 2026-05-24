`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 24.05.2026 16:52:01
// Design Name: 
// Module Name: relu_unit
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


module relu_unit(
    input  [15:0] a,
    output [15:0] result
);

    // If MSB (sign bit) is 1 → negative → output 0
    // Else output a as is
    assign result = a[15] ? 16'b0 : a;

endmodule
