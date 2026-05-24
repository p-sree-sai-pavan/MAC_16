`timescale 1ns / 1ps
module mac_unit(
    input  [15:0] a,
    input  [15:0] b,
    input  [15:0] acc_in,
    input         mac_en,
    input         mac2_en,
    output reg [15:0] acc_out
);
    wire [7:0] a_hi, a_lo, b_hi, b_lo;
    assign a_hi = a[15:8]; assign a_lo = a[7:0];
    assign b_hi = b[15:8]; assign b_lo = b[7:0];

    always @(*) begin
        if (mac_en)
            acc_out = acc_in + (a * b);
        else if (mac2_en)
            acc_out = acc_in + (a_hi * b_hi) + (a_lo * b_lo);
        else
            acc_out = acc_in;
    end
endmodule