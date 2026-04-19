module alu (
    input  [31:0] a,
    input  [31:0] b,
    input  [1:0]  alu_op,
    output reg [31:0] result,
    output            zero
);

    localparam ADD = 2'b00;
    localparam SUB = 2'b01;
    localparam OR  = 2'b10;
    localparam AND = 2'b11;

    wire sub_control = (alu_op == SUB);

    wire [31:0] addsub_result;
    wire        addsub_cout;

    adder_subtractor addsub_unit (
        .a(a),
        .b(b),
        .sub(sub_control),
        .sum(addsub_result),
        .cout(addsub_cout)
    );

    always @(*) begin
        case (alu_op)
            ADD: result = addsub_result;
            SUB: result = addsub_result;
            OR:  result = a | b;
            AND: result = a & b;
        endcase
    end

    assign zero = (result == 32'b0);

endmodule