module register_file( 
    input  [4:0]  read_reg1,   
    input  [4:0]  read_reg2,
    input  [4:0]  write_reg,  
    input  [31:0] write_data,
    input         reg_write,                
    input         clk, 
    output [31:0] read_data1, 
    output [31:0] read_data2
);

    reg [31:0] mem [31:0];

    assign read_data1 = (read_reg1 == 0) ? 32'd0 : mem[read_reg1];
    assign read_data2 = (read_reg2 == 0) ? 32'd0 : mem[read_reg2];

    always @(posedge clk) begin
        if (reg_write)
            mem[write_reg] <= write_data;
    end

endmodule