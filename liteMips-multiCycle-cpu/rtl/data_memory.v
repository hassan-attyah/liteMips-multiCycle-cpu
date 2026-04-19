module memory (
    input         clk,
    input         mem_write,
    input         mem_read,
    input  [31:0] address,
    input  [31:0] write_data,
    output [31:0] read_data
);

    reg [7:0] mem [0:1023];

    initial begin
    $readmemh("programs/program.hex", mem);
    // value 5 at address 0x100
    mem[256] = 8'h05; mem[257] = 8'h00; mem[258] = 8'h00; mem[259] = 8'h00;
    // value 3 at address 0x104
    mem[260] = 8'h03; mem[261] = 8'h00; mem[262] = 8'h00; mem[263] = 8'h00;
    end

    always @(posedge clk) begin
        if (mem_write) begin
            mem[address]   <= write_data[7:0];
            mem[address+1] <= write_data[15:8];
            mem[address+2] <= write_data[23:16];
            mem[address+3] <= write_data[31:24];
        end
    end

    assign read_data = mem_read ? {mem[address+3], mem[address+2],
                                   mem[address+1], mem[address]}  : 32'b0;

endmodule