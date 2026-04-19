`timescale 1ns/1ns
module memory_tb;

    reg        clk;
    reg        memWrite;
    reg        memRead;
    reg [31:0] address;
    reg [31:0] write_data;

    wire [31:0] read_data;

    // UUT
    memory uut (
        .clk(clk),
        .mem_write(memWrite),
        .mem_read(memRead),
        .address(address),
        .write_data(write_data),
        .read_data(read_data)
    );

    // Clock generation
    initial clk = 1'b0;
    always #5 clk = ~clk;

    initial begin
        // Waveform dump
        $dumpfile("waves/memory_wave.vcd");
        $dumpvars(0, memory_tb);

        // Monitor
        $monitor("t=%0t | clk=%0d | mw=%b mr=%b | addr=%h wdata=%h | rdata=%h",
            $time, clk, memWrite, memRead, address, write_data, read_data
        );

        // WRITE TO ADDRESS 0x00
        address    = 32'h00000000;
        write_data = 32'hDEAD_BEEF;
        memWrite  = 1;
        memRead   = 0;
        #10;

        // WRITE TO ADDRESS 0x04
        address    = 32'h00000004;
        write_data = 32'h1234_5678;
        memWrite  = 1;
        memRead   = 0;
        #10;

        // READ FROM ADDRESS 0x00
        address   = 32'h00000000;
        memWrite = 0;
        memRead  = 1;
        #10;

        // READ FROM ADDRESS 0x04
        address   = 32'h00000004;
        memWrite = 0;
        memRead  = 1;
        #10;

        // WRITE DISABLED (HOLD VALUE)
        address    = 32'h00000008;
        write_data = 32'hFFFF_FFFF;
        memWrite  = 0;
        memRead   = 0;
        #10;

        // READ FROM ADDRESS 0x08 (SHOULD BE 0)
        address   = 32'h00000008;
        memWrite = 0;
        memRead  = 1;
        #10;

        // OVERWRITE ADDRESS 0x00
        address    = 32'h00000000;
        write_data = 32'hCAFE_BABE;
        memWrite  = 1;
        memRead   = 0;
        #10;

        // READ BACK OVERWRITTEN VALUE
        address   = 32'h00000000;
        memWrite = 0;
        memRead  = 1;
        #10;

        $finish;
    end

endmodule