`timescale 1ns/1ns
module alu_tb;

    reg  [31:0] a;
    reg  [31:0] b;
    reg  [1:0]  alu_op;
    wire [31:0] result;
    wire        zero;

    alu uut (
        .a(a),
        .b(b),
        .alu_op(alu_op),
        .result(result),
        .zero(zero)
    );

    initial begin
        $dumpfile("waves/alu_wave.vcd");
        $dumpvars(0, alu_tb);

        $monitor("t=%0t | op=%b | a=%h b=%h | result=%h zero=%b",
            $time, alu_op, a, b, result, zero
        );

        // ADD
        alu_op = 2'b00; a = 32'd5;  b = 32'd3;  #10; // 8
        alu_op = 2'b00; a = 32'd0;  b = 32'd0;  #10; // 0 (zero=1)

        // SUB
        alu_op = 2'b01; a = 32'd5;  b = 32'd3;  #10; // 2
        alu_op = 2'b01; a = 32'd5;  b = 32'd5;  #10; // 0 (zero=1)

        // OR
        alu_op = 2'b10; a = 32'h0F; b = 32'hF0; #10; // FF
        alu_op = 2'b10; a = 32'h00; b = 32'h00; #10; // 0 (zero=1)

        // AND
        alu_op = 2'b11; a = 32'hFF; b = 32'h0F; #10; // 0F
        alu_op = 2'b11; a = 32'hF0; b = 32'h0F; #10; // 0 (zero=1)

        $finish;
    end

endmodule