`timescale 1ns/1ns
module program_counter_tb;

    reg         clk;
    reg         reset;
    reg         pc_enable;
    reg  [31:0] pc_next;
    wire [31:0] pc_out;

    program_counter uut (
        .clk(clk),
        .reset(reset),
        .pc_enable(pc_enable),
        .pc_next(pc_next),
        .pc_out(pc_out)
    );

    initial clk = 1'b0;
    always #5 clk = ~clk;

    initial begin
        $dumpfile("waves/program_counter_wave.vcd");
        $dumpvars(0, program_counter_tb);

        $monitor("t=%0t | reset=%b en=%b | pc_next=%h | pc_out=%h",
            $time, reset, pc_enable, pc_next, pc_out
        );

        // RESET
        reset = 1; pc_enable = 0; pc_next = 32'h00000000; #10;
        reset = 0;

        // NORMAL INCREMENT (enabled)
        pc_enable = 1; pc_next = 32'h00000004; #10;
        pc_next = 32'h00000008; #10;
        pc_next = 32'h0000000C; #10;

        // DISABLED (pc should hold)
        pc_enable = 0; pc_next = 32'hDEADBEEF; #10;
        pc_enable = 0; pc_next = 32'hDEADBEEF; #10;

        // ENABLED AGAIN
        pc_enable = 1; pc_next = 32'h00000010; #10;

        // BRANCH (jump to address)
        pc_next = 32'h00000040; #10;

        // RESET IN THE MIDDLE
        reset = 1; #10;
        reset = 0;

        // RESUME
        pc_enable = 1; pc_next = 32'h00000004; #10;

        $finish;
    end

endmodule