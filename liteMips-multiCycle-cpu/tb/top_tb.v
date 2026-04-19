`timescale 1ns/1ns
module top_tb;

    reg clk;
    reg reset;

    top uut (
        .clk(clk),
        .reset(reset)
    );

    // Clock generation
    initial clk = 1'b0;
    always #5 clk = ~clk;

    initial begin
        $dumpfile("waves/top_wave.vcd");
        $dumpvars(0, top_tb);

        // RESET
        reset = 1; #10;
        reset = 0;

        // 9 instructions x 5 cycles max x 10ns = 450ns, run a bit more
        #500;

        // PRINT RESULTS
        $display("=== REGISTER FILE ===");
        $display("reg 8  (should be 5) = %0d", uut.u_rf.mem[8]);
        $display("reg 9  (should be 3) = %0d", uut.u_rf.mem[9]);
        $display("reg 10 (should be 8) = %0d", uut.u_rf.mem[10]);
        $display("reg 11 (should be 7) = %0d", uut.u_rf.mem[11]);
        $display("reg 12 (should be 8) = %0d", uut.u_rf.mem[12]);
        $display("reg 13 (should be 7) = %0d", uut.u_rf.mem[13]);

        $display("=== MEMORY ===");
        $display("mem[40] (should be 8) = %0d", {uut.u_mem.mem[43], uut.u_mem.mem[42],
                                                 uut.u_mem.mem[41], uut.u_mem.mem[40]});

        $display("final pc = %h", uut.pc_out);
        $display("final IR = %h", uut.IR);

        $finish;
    end

endmodule