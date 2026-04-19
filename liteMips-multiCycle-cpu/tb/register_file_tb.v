`timescale 1ns/1ns
module register_file_tb ;

    reg [4:0]  read_reg1;
    reg [4:0]  read_reg2;
    reg [4:0]  write_reg;
    reg [31:0] write_data;
    reg        reg_write;
    reg        clk;
    
    wire [31:0] read_data1;
    wire [31:0] read_data2;

    //UUT
    register_file uut (
        .read_reg1(read_reg1),
        .read_reg2(read_reg2),
        .write_reg(write_reg),
        .write_data(write_data),
        .reg_write(reg_write),
        .clk(clk),
        .read_data1(read_data1),
        .read_data2(read_data2)
    );

    // Clock generation
    initial clk = 1'b0;
    always #5 clk = ~clk;

    initial begin
        // Waveform dump
        $dumpfile("waves/register_file_wave.vcd");
        $dumpvars(0, register_file_tb);

        // Monitor
        $monitor("t=%0t | clk=%0d | we=%b | wreg=%d wdata=%h | r1=%d r2=%d | d1=%h d2=%h",
            $time, clk, reg_write, write_reg, write_data,
            read_reg1, read_reg2, read_data1, read_data2
        );

        // WRITE REG 1
        write_reg  = 5'd1;
        write_data = 32'hAAAA_BBBB;
        reg_write   = 1;
        read_reg1  = 5'd1;
        read_reg2  = 5'd2;
        #10;
        // WRITE REG 2
        write_reg  = 5'd2;
        write_data = 32'h1234_5678;
        reg_write   = 1;
        read_reg1  = 5'd1;
        read_reg2  = 5'd2;
        #10;
        // DISABLE WRITE (HOLD VALUE)
        reg_write   = 0;
        write_reg  = 5'd3;
        write_data = 32'hFFFF_FFFF;
        read_reg1  = 5'd3;
        read_reg2  = 5'd2;
        #10;
        // READ REGISTER 0 (HARDWIRED ZERO)
        read_reg1 = 5'd0;
        read_reg2 = 5'd0;
        #10;
        // OVERWRITE REG 1
        reg_write   = 1;
        write_reg  = 5'd1;
        write_data = 32'h0000_DEAD;
        read_reg1  = 5'd1;
        read_reg2  = 5'd2;
        #10;
        $finish;
    end

endmodule