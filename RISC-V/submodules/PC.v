module PC (
    next_instruction,
    instruction,
    clk,
    rst_n
);
input [31:0] next_instruction;
input clk;
input rst_n;
output reg [31:0] instruction;

always @ (posedge clk) begin
        if(!rst_n)begin
            instruction <= 32'b0;
        end
        else begin
            instruction <= next_instruction;
        end
end

    
endmodule