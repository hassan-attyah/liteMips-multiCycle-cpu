module program_counter (
    input             clk,
    input             reset,
    input             pc_enable,
    input      [31:0] pc_next,
    output reg [31:0] pc_out
);

    always @(posedge clk) begin
        if (reset)
            pc_out <= 32'h00000000;
        else if (pc_enable)
            pc_out <= pc_next;
    end

endmodule