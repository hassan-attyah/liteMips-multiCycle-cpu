`timescale 1ns/1ns
module adder_subtractor_tb;
    reg  [31:0] a;
    reg  [31:0] b;
    reg         sub;

    wire [31:0] sum;
    wire        cout;

    // DUT
    adder_subtractor uut (
        .a(a),
        .b(b),
        .sub(sub),
        .sum(sum),
        .cout(cout)
    );

    initial begin
        // Wave dump
        $dumpfile("waves/adder_subtractor_wave.vcd");
        $dumpvars(0, adder_subtractor_tb);

        // Monitor
        $monitor("t=%0t | sub=%b | a=%h b=%h | sum=%h cout=%b",
            $time, sub, a, b, sum, cout);
        // ADD
        a = 5; b = 3; sub = 0; #10;
        // SUB
        a = 5; b = 3; sub = 1; #10;
        // NEGATIVE RESULT
        a = 3; b = 5; sub = 1; #10;
        // OVERFLOW CASE
        a = 32'hFFFFFFFF; b = 1; sub = 0; #10;
        // ZERO CASE (sub)
        a = 5; b = 5; sub = 1; #10;
        // ZERO CASE (add)
        a = 0; b = 0; sub = 0; #10;
        $finish;
    end

endmodule