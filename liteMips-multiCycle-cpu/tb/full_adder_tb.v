`timescale 1ns/1ns
module full_adder_tb;

    reg a;
    reg b;
    reg cin;

    wire sum;
    wire cout;

    // Instantiate DUT
    full_adder uut (
        .a(a),
        .b(b),
        .cin(cin),
        .sum(sum),
        .cout(cout)
    );

    initial begin
        // Waveform dump
        $dumpfile("waves/full_adder_wave.vcd");
        $dumpvars(0, full_adder_tb);

        // Monitor
        $monitor("t=%0t | a=%b b=%b cin=%b | sum=%b cout=%b",
            $time, a, b, cin, sum, cout);

        // Test all 8 combinations
        a=0; b=0; cin=0; #10;
        a=0; b=0; cin=1; #10;
        a=0; b=1; cin=0; #10;
        a=0; b=1; cin=1; #10;
        a=1; b=0; cin=0; #10;
        a=1; b=0; cin=1; #10;
        a=1; b=1; cin=0; #10;
        a=1; b=1; cin=1; #10;

        $finish;
    end

endmodule