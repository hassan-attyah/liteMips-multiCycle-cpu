module top (
    input clk,
    input reset
);

// ============================================================
// WIRES
// ============================================================

    // PC
    wire [31:0] pc_out;
    wire [31:0] pc_next;

    // Memory
    wire [31:0] mem_address;
    wire [31:0] mem_out;

    // Intermediate registers
    reg  [31:0] IR;
    reg  [31:0] MDR;
    reg  [31:0] A;
    reg  [31:0] B;
    reg  [31:0] ALUOut;

    // Instruction fields (from IR)
    wire [5:0]  opcode = IR[31:26];
    wire [4:0]  rs     = IR[25:21];
    wire [4:0]  rt     = IR[20:16];
    wire [4:0]  rd     = IR[15:11];
    wire [5:0]  funct  = IR[5:0];
    wire [15:0] imm    = IR[15:0];

    // Control signals
    wire        i_or_d;
    wire        mem_read;
    wire        mem_write;
    wire        ir_write;
    wire        reg_dst;
    wire        reg_write;
    wire        alu_src_a;
    wire [1:0]  alu_src_b;
    wire [1:0]  alu_op;
    wire        pc_src;
    wire        pc_write;
    wire        pc_write_cond;
    wire        mem_to_reg;

    // Register file
    wire [4:0]  write_reg;
    wire [31:0] write_data;
    wire [31:0] read_data1;
    wire [31:0] read_data2;

    // Extender
    wire [31:0] sign_ext_imm;
    wire [31:0] shifted_imm;

    assign shifted_imm = sign_ext_imm << 2;

    // ALU
    wire [31:0] alu_a;
    wire [31:0] alu_b;
    wire [31:0] alu_result;
    wire        zero;

// ============================================================
// INTERMEDIATE REGISTERS
// ============================================================

    always @(posedge clk) begin
        if (ir_write) IR <= mem_out;
        MDR    <= mem_out;
        A      <= read_data1;
        B      <= read_data2;
        ALUOut <= alu_result;
    end

// ============================================================
// MUXES
// ============================================================

    // Memory address mux
    assign mem_address = i_or_d ? ALUOut : pc_out;

    // Register destination mux
    assign write_reg  = reg_dst ? rd : rt;

    // Write back data mux
    assign write_data = mem_to_reg ? MDR : ALUOut;

    // ALU input A mux
    assign alu_a = alu_src_a ? A : pc_out;

    // ALU input B mux
    assign alu_b = (alu_src_b == 2'b00) ? B            :
                   (alu_src_b == 2'b01) ? 32'd4        :
                   (alu_src_b == 2'b10) ? sign_ext_imm :
                                          shifted_imm;

    // PC next mux
    assign pc_next = pc_src ? ALUOut : alu_result;

// ============================================================
// PC WRITE LOGIC
// ============================================================

    wire pc_enable = pc_write | (pc_write_cond & zero);

// ============================================================
// MODULE INSTANTIATIONS
// ============================================================

    control_unit u_ct (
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

    program_counter u_pc (
        .clk(clk),
        .reset(reset),
        .pc_enable(pc_enable),
        .pc_next(pc_next),
        .pc_out(pc_out)
    );

    memory u_mem (
        .clk(clk),
        .mem_write(mem_write),
        .mem_read(mem_read),
        .address(mem_address),
        .write_data(B),
        .read_data(mem_out)
    );

    register_file u_rf (
        .read_reg1(rs),
        .read_reg2(rt),
        .write_reg(write_reg),
        .write_data(write_data),
        .reg_write(reg_write),
        .clk(clk),
        .read_data1(read_data1),
        .read_data2(read_data2)
    );

    extender u_ext (
        .in(imm),
        .out(sign_ext_imm)
    );

    alu u_alu (
        .a(alu_a),
        .b(alu_b),
        .alu_op(alu_op),
        .result(alu_result),
        .zero(zero)
    );

endmodule