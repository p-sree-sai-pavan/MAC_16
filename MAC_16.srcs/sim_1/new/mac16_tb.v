`timescale 1ns/1ps

module mac16_tb;

    reg clk, rst;
    integer cycle_count;
    integer start_cycle, end_cycle;

    mac16_top uut(.clk(clk), .rst(rst));

    always #5 clk = ~clk;

    always @(posedge clk)
        if (!rst) cycle_count = cycle_count + 1;

    initial begin
        clk = 0; rst = 1;
        cycle_count = 0;
        start_cycle = 0;
        end_cycle   = 0;
        #20 rst = 0;

        // Wait for first result to appear
        wait(uut.RF.regs[9] != 0);
        start_cycle = cycle_count;

        // Wait for final result
        wait(uut.RF.regs[9] == 108);
        end_cycle = cycle_count;

        $display("=========================================");
        $display("        MAC-16 BENCHMARK RESULTS        ");
        $display("=========================================");
        $display("Clock period     : 10 ns");
        $display("Start cycle      : %0d", start_cycle);
        $display("End cycle        : %0d", end_cycle);
        $display("Total cycles     : %0d", end_cycle - start_cycle);
        $display("Total time       : %0d ns", (end_cycle - start_cycle) * 10);
        $display("Result (R9)      : %0d", uut.RF.regs[9]);
        $display("=========================================");
        $finish;
    end

endmodule