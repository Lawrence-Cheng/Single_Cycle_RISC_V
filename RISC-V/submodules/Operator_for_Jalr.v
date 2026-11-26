module Operator_for_Jalr (
    data_from_register_file,
    immediate,
    next_PC
);

input [31:0] data_from_register_file, immediate;
output [31:0] next_PC;

wire [31:0] Add_result;
assign Add_result = data_from_register_file + immediate;
assign next_PC = {Add_result[31:1] ,1'b0};
    
endmodule