module control_unit (
    input         clk,
    input         reset,
    input  [5:0]  opcode,
    input  [5:0]  funct,
    output reg    i_or_d,
    output reg    mem_read,
    output reg    mem_write,
    output reg    ir_write,
    output reg    reg_dst,
    output reg    reg_write,
    output reg    alu_src_a,
    output reg [1:0] alu_src_b,
    output reg [1:0] alu_op,
    output reg    pc_src,
    output reg    pc_write,
    output reg    pc_write_cond,
    output reg    mem_to_reg
);

    // States
    localparam FETCH     = 3'd0;
    localparam DECODE    = 3'd1;
    localparam EX_LWSW   = 3'd2;
    localparam EX_RTYPE  = 3'd3;
    localparam EX_BEQ    = 3'd4;
    localparam MEM_READ  = 3'd5;
    localparam MEM_WRITE = 3'd6;
    localparam WB_LW     = 3'd7;
    localparam WB_RTYPE  = 4'd8;

    // Opcodes
    localparam R_TYPE = 6'b000000;
    localparam BEQ    = 6'b000100;
    localparam LW     = 6'b100011;
    localparam SW     = 6'b101011;

    // Funct codes
    localparam FUNCT_ADD = 6'b100000;
    localparam FUNCT_SUB = 6'b100010;
    localparam FUNCT_AND = 6'b100100;
    localparam FUNCT_OR  = 6'b100101;

    // ALU ops
    localparam ALU_ADD = 2'b00;
    localparam ALU_SUB = 2'b01;
    localparam ALU_OR  = 2'b10;
    localparam ALU_AND = 2'b11;

    reg [3:0] state, next_state;

    // State register
    always @(posedge clk) begin
        if (reset)
            state <= FETCH;
        else
            state <= next_state;
    end

    // Next state and output logic
    always @(*) begin

        // defaults
        i_or_d        = 0;
        mem_read      = 0;
        mem_write     = 0;
        ir_write      = 0;
        reg_dst       = 0;
        reg_write     = 0;
        alu_src_a     = 0;
        alu_src_b     = 2'b00;
        alu_op        = ALU_ADD;
        pc_src        = 0;
        pc_write      = 0;
        pc_write_cond = 0;
        mem_to_reg    = 0;
        next_state    = FETCH;

        case (state)

            FETCH: begin
                mem_read      = 1;
                ir_write      = 1;
                alu_src_a     = 0;       // PC
                alu_src_b     = 2'b01;   // 4
                alu_op        = ALU_ADD;
                pc_write      = 1;
                pc_src        = 0;       // ALU result
                i_or_d        = 0;
                next_state    = DECODE;
            end

            DECODE: begin
                alu_src_a     = 0;       // PC
                alu_src_b     = 2'b11;   // shifted sign extended imm
                alu_op        = ALU_ADD; // compute branch target
                case (opcode)
                    LW, SW:   next_state = EX_LWSW;
                    R_TYPE:   next_state = EX_RTYPE;
                    BEQ:      next_state = EX_BEQ;
                    default:  next_state = FETCH;
                endcase
            end

            EX_LWSW: begin
                alu_src_a     = 1;       // A
                alu_src_b     = 2'b10;   // sign extended imm
                alu_op        = ALU_ADD; // address = A + imm
                case (opcode)
                    LW:      next_state = MEM_READ;
                    SW:      next_state = MEM_WRITE;
                    default: next_state = FETCH;
                endcase
            end

            EX_RTYPE: begin
                alu_src_a     = 1;       // A
                alu_src_b     = 2'b00;   // B
                case (funct)
                    FUNCT_ADD: alu_op = ALU_ADD;
                    FUNCT_SUB: alu_op = ALU_SUB;
                    FUNCT_OR:  alu_op = ALU_OR;
                    FUNCT_AND: alu_op = ALU_AND;
                    default:   alu_op = ALU_ADD;
                endcase
                next_state    = WB_RTYPE;
            end

            EX_BEQ: begin
                alu_src_a     = 1;       // A
                alu_src_b     = 2'b00;   // B
                alu_op        = ALU_SUB; // compare
                pc_write_cond = 1;
                pc_src        = 1;       // ALUOut (branch target)
                next_state    = FETCH;
            end

            MEM_READ: begin
                mem_read      = 1;
                i_or_d        = 1;       // address = ALUOut
                next_state    = WB_LW;
            end

            MEM_WRITE: begin
                mem_write     = 1;
                i_or_d        = 1;       // address = ALUOut
                next_state    = FETCH;
            end

            WB_RTYPE: begin
                reg_dst       = 1;       // write to rd
                reg_write     = 1;
                mem_to_reg    = 0;       // data = ALUOut
                next_state    = FETCH;
            end

            WB_LW: begin
                reg_dst       = 0;       // write to rt
                reg_write     = 1;
                mem_to_reg    = 1;       // data = MDR
                next_state    = FETCH;
            end

        endcase
    end

endmodule