module Register_File(
    clk  ,
    WEN  ,
    Write_register   ,
    Write_data ,
    Read_register_1   ,
    Read_register_2   ,
    Read_data_1 ,
    Read_data_2 ,
    rst_n
);
input        clk, WEN, rst_n;
input  [4:0] Write_register, Read_register_1, Read_register_2;
input  [31:0] Write_data;
output [31:0] Read_data_1, Read_data_2;
    
// write your design here, you can delcare your own wires and regs. 
// The code below is just an example template
reg [31:0] register_read[0:31];

assign Read_data_1 = register_read[Read_register_1];
assign Read_data_2 = register_read[Read_register_2];    
integer i;

always @ (posedge clk)
begin
    if(!rst_n)begin
        for(i = 0; i < 32; i = i + 1)begin
            register_read[i] <= 32'b0;
    end
    end
    else if (WEN && (Write_register != 5'b0))begin
        register_read[Write_register] <= Write_data;
    end

end
endmodule