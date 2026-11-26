module ALU (
    control_signal,
    data_1,
    data_2,
    ALU_result,
    Zero
);
input [3:0] control_signal;
input [31:0] data_1, data_2;
output reg [31:0] ALU_result;
output Zero;

always @ (*) begin
    case(control_signal) 
        4'b0000: ALU_result = data_1 & data_2;
        4'b0001: ALU_result = data_1 | data_2;
        4'b0010: ALU_result = data_1 + data_2;
        4'b0110: ALU_result = data_1 - data_2;
        4'b1000: ALU_result = ($signed(data_1) < $signed(data_2)) ? 32'b1: 32'b0;
        default: ALU_result = 32'b0;
    endcase
end

assign Zero = (ALU_result == 32'b0);

endmodule