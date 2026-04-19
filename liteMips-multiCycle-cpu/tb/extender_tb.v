`timescale 1ns/1ns
module extender_tb;

    reg  [15:0] in;
    wire [31:0] out;

    extender uut (
        .in(in),
        .out(out)
    );

    initial begin
        $dumpfile("waves/extender_wave.vcd");
        $dumpvars(0, extender_tb);

        $monitor("t=%0t | in=%b | out=%b", $time, in, out);

        // POSITIVE NUMBER (MSB=0, upper half should be 0)
        in = 16'b0000_0000_0000_0101; #10;

        // NEGATIVE NUMBER (MSB=1, upper half should be 1s)
        in = 16'b1000_0000_0000_0101; #10;

        // MAX POSITIVE (0x7FFF)
        in = 16'h7FFF; #10;

        // MAX NEGATIVE (0x8000)
        in = 16'h8000; #10;

        // ALL ONES (0xFFFF)
        in = 16'hFFFF; #10;

        // ZERO
        in = 16'h0000; #10;

        $finish;
    end

endmodule