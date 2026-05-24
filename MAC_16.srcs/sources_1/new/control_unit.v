`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 24.05.2026 16:53:11
// Design Name: 
// Module Name: control_unit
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


module control_unit(
    input  [3:0] opcode,
    output reg wr_en,        // register write enable
    output reg mac_en,       // MAC instruction
    output reg mac2_en,      // MAC2 instruction
    output reg relu_en,      // RELU instruction
    output reg loop_en,      // LOOP instruction
    output reg jump_en,      // JMP instruction
    output reg jz_en,        // JZ instruction
    output reg jn_en,        // JN instruction
    output reg call_en,      // CALL instruction
    output reg ret_en,       // RET instruction
    output reg mem_rd,       // memory read (LD)
    output reg mem_wr,       // memory write (ST)
    output reg alu_en,       // ALU operation
    output reg [3:0] alu_op  // which ALU op
);

    always @(*) begin
        // default all signals off
        wr_en   = 0; mac_en  = 0; mac2_en = 0;
        relu_en = 0; loop_en = 0; jump_en = 0;
        jz_en   = 0; jn_en   = 0; call_en = 0;
        ret_en  = 0; mem_rd  = 0; mem_wr  = 0;
        alu_en  = 0; alu_op  = 4'b0;

        case(opcode)
            4'h0: begin wr_en  = 1; end                      // MOV
            4'h1: begin wr_en  = 1; end                      // LDI
            4'h2: begin wr_en  = 1; alu_en = 1; alu_op = 4'h2; end  // ADD
            4'h3: begin wr_en  = 1; alu_en = 1; alu_op = 4'h3; end  // SUB
            4'h4: begin wr_en  = 1; alu_en = 1; alu_op = 4'h4; end  // MUL
            4'h5: begin wr_en  = 1; mac_en  = 1; end         // MAC
            4'h6: begin wr_en  = 1; mac2_en = 1; end         // MAC2
            4'h7: begin wr_en  = 1; relu_en = 1; end         // RELU
            4'h8: begin loop_en = 1; end                     // LOOP
            4'h9: begin jump_en = 1; end                     // JMP
            4'hA: begin jz_en   = 1; end                     // JZ
            4'hB: begin jn_en   = 1; end                     // JN
            4'hC: begin call_en = 1; end                     // CALL
            4'hD: begin ret_en  = 1; end                     // RET
            4'hE: begin wr_en  = 1; mem_rd  = 1; end         // LD
            4'hF: begin mem_wr  = 1; end                     // ST
        endcase
    end

endmodule
