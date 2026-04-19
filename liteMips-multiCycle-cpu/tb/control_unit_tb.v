`timescale 1ns/1ns
module control_unit_tb;

    reg        clk;
    reg        reset;
    reg [5:0]  opcode;
    reg [5:0]  funct;

    wire       i_or_d;
    wire       mem_read;
    wire       mem_write;
    wire       ir_write;
    wire       reg_dst;
    wire       reg_write;
    wire       alu_src_a;
    wire [1:0] alu_src_b;
    wire [1:0] alu_op;
    wire       pc_src;
    wire       pc_write;
    wire       pc_write_cond;
    wire       mem_to_reg;

    control_unit uut (
        .clk(clk),
        .reset(reset),
        .opcode(opcode),
        .funct(funct),
        .i_or_d(i_or_d),
        .mem_read(mem_read),
        .mem_write(mem_write),
        .ir_write(ir_write),
        .reg_dst(reg_dst),
        .reg_write(reg_write),
        .alu_src_a(alu_src_a),
        .alu_src_b(alu_src_b),
        .alu_op(alu_op),
        .pc_src(pc_src),
        .pc_write(pc_write),
        .pc_write_cond(pc_write_cond),
        .mem_to_reg(mem_to_reg)
    );

    initial clk = 0;
    always #5 clk = ~clk;

    task show;
        input [127:0] label;
        begin
            $display("--- %s ---", label);
            $display("  i_or_d=%b mem_read=%b mem_write=%b ir_write=%b",
                i_or_d, mem_read, mem_write, ir_write);
            $display("  reg_dst=%b reg_write=%b mem_to_reg=%b",
                reg_dst, reg_write, mem_to_reg);
            $display("  alu_src_a=%b alu_src_b=%b alu_op=%b",
                alu_src_a, alu_src_b, alu_op);
            $display("  pc_src=%b pc_write=%b pc_write_cond=%b",
                pc_src, pc_write, pc_write_cond);
        end
    endtask

    initial begin
        $dumpfile("waves/control_unit_wave.vcd");
        $dumpvars(0, control_unit_tb);

        // RESET
        reset = 1; opcode = 0; funct = 0; #10;
        reset = 0;

        // ---- TEST ADD ----
        $display("========= ADD =========");
        opcode = 6'b000000; funct = 6'b100000;
        @(negedge clk); show("FETCH");
        @(negedge clk); show("DECODE");
        @(negedge clk); show("EX_RTYPE");
        @(negedge clk); show("WB_RTYPE");

        // ---- TEST OR ----
        $display("========= OR =========");
        opcode = 6'b000000; funct = 6'b100101;
        @(negedge clk); show("FETCH");
        @(negedge clk); show("DECODE");
        @(negedge clk); show("EX_RTYPE");
        @(negedge clk); show("WB_RTYPE");

        // ---- TEST BEQ ----
        $display("========= BEQ =========");
        opcode = 6'b000100; funct = 6'b000000;
        @(negedge clk); show("FETCH");
        @(negedge clk); show("DECODE");
        @(negedge clk); show("EX_BEQ");

        // ---- TEST LW ----
        $display("========= LW =========");
        opcode = 6'b100011; funct = 6'b000000;
        @(negedge clk); show("FETCH");
        @(negedge clk); show("DECODE");
        @(negedge clk); show("EX_LWSW");
        @(negedge clk); show("MEM_READ");
        @(negedge clk); show("WB_LW");

        // ---- TEST SW ----
        $display("========= SW =========");
        opcode = 6'b101011; funct = 6'b000000;
        @(negedge clk); show("FETCH");
        @(negedge clk); show("DECODE");
        @(negedge clk); show("EX_LWSW");
        @(negedge clk); show("MEM_WRITE");

        $finish;
    end

endmodule