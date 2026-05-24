`timescale 1ns / 1ps
module mac16_top(
    input clk,
    input rst
);
    wire [15:0] pc, instruction;
    wire [3:0]  opcode, rd_addr, rs1_addr, rs2_addr;
    wire [7:0]  imm;
    wire [15:0] rs1_data, rs2_data;
    wire [15:0] alu_result, mac_result, relu_result, mem_rd_data, wr_data;
    wire        zero, negative, carry;
    wire        wr_en, mac_en, mac2_en, relu_en, loop_en;
    wire        jump_en, jz_en, jn_en, call_en, ret_en;
    wire        mem_rd, mem_wr, alu_en;
    wire [3:0]  alu_op;

    reg  [15:0] stack [15:0];
    reg  [3:0]  sp;
    wire [15:0] ret_addr;
    wire [15:0] acc_current;
    wire [15:0] loop_reg;

    assign opcode   = instruction[15:12];
    assign rd_addr  = instruction[11:8];
    assign rs1_addr = instruction[7:4];
    assign rs2_addr = instruction[3:0];
    assign imm      = instruction[7:0];

    instruction_memory IMEM(.pc(pc), .instruction(instruction));

    control_unit CU(
        .opcode(opcode), .wr_en(wr_en),
        .mac_en(mac_en), .mac2_en(mac2_en),
        .relu_en(relu_en), .loop_en(loop_en),
        .jump_en(jump_en), .jz_en(jz_en), .jn_en(jn_en),
        .call_en(call_en), .ret_en(ret_en),
        .mem_rd(mem_rd), .mem_wr(mem_wr),
        .alu_en(alu_en), .alu_op(alu_op)
    );

    register_file RF(
        .clk(clk), .rst(rst), .wr_en(wr_en),
        .rd_addr(rd_addr),
        .rs1_addr(rs1_addr), .rs2_addr(rs2_addr),
        .wr_data(wr_data),
        .rs1_data(rs1_data), .rs2_data(rs2_data)
    );

    alu ALU(
        .a(rs1_data), .b(rs2_data), .op(alu_op),
        .result(alu_result),
        .zero(zero), .negative(negative), .carry(carry)
    );

    assign acc_current = RF.regs[9];
    assign loop_reg    = RF.regs[10];

    mac_unit MAC(
        .a(rs1_data), .b(rs2_data),
        .acc_in(acc_current),
        .mac_en(mac_en), .mac2_en(mac2_en),
        .acc_out(mac_result)
    );

    relu_unit RELU(.a(rs1_data), .result(relu_result));

    data_memory DMEM(
        .clk(clk), .mem_rd(mem_rd), .mem_wr(mem_wr),
        .addr(rs1_data), .wr_data(rs2_data),
        .rd_data(mem_rd_data)
    );

    // Stack logic
    assign ret_addr = stack[sp];
    always @(posedge clk or posedge rst) begin
        if (rst) sp <= 0;
        else if (call_en) begin
            stack[sp] <= pc + 1;
            sp <= sp + 1;
        end
        else if (ret_en)
            sp <= sp - 1;
    end

    // LOOP counter decrement
    always @(posedge clk or posedge rst) begin
        if (rst) begin end
        else if (loop_en && RF.regs[10] != 16'b0)
            RF.regs[10] <= RF.regs[10] - 1;
    end

    // Writeback mux
    assign wr_data = mem_rd           ? mem_rd_data  :
                     (mac_en|mac2_en) ? mac_result   :
                     relu_en          ? relu_result  :
                     alu_en           ? alu_result   :
                     (opcode==4'h1)   ? {8'b0, imm} :
                     rs1_data;

    program_counter PC_inst(
        .clk(clk), .rst(rst),
        .jump_en(jump_en), .jz_en(jz_en), .jn_en(jn_en),
        .loop_en(loop_en), .call_en(call_en), .ret_en(ret_en),
        .zero(zero), .negative(negative),
        .jump_addr({8'b0, imm}),
        .loop_reg(loop_reg),
        .ret_addr(ret_addr),
        .pc(pc)
    );

endmodule