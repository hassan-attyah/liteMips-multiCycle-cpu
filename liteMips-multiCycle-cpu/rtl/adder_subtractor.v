module adder_subtractor (
    input  [31:0] a,
    input  [31:0] b,
    input         sub,   // 0 = add, 1 = subtract
    output [31:0] sum,
    output        cout
);

    wire [31:0] b_mod;
    wire [32:0] carry;

    // Modify B (invert if subtract)
    assign b_mod = b ^ {32{sub}};

    // Initial carry
    assign carry[0] = sub;

    genvar i;
    generate
        for (i = 0; i < 32; i = i + 1) begin : addsub
            full_adder FA (
                .a(a[i]),
                .b(b_mod[i]),
                .cin(carry[i]),
                .sum(sum[i]),
                .cout(carry[i+1])
            );
        end
    endgenerate

    assign cout = carry[32];

endmodule