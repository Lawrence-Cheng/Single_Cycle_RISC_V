module Imm_Gen (
    Instruction, 
    Immediate
);
input [31:0] Instruction;
output reg [31:0] Immediate;

wire [6:0] opcode;
assign opcode = Instruction[6:0];

always @ (*) begin
    case(opcode) 
    7'b0000011, 7'b1100111: Immediate = {{20{Instruction[31]}},Instruction[31:20]}; // I-type: lw (0000011), jalr (1100111)
    7'b0100011: Immediate = {{20{Instruction[31]}},Instruction[31:25], Instruction[11:7]};// S-type: sw (0100011)
    7'b1100011: Immediate = {{20{Instruction[31]}}, Instruction[7],Instruction[30:25], Instruction[11:8], 1'b0};// B-type: beq (1100011)
    7'b1101111: Immediate = {{12{Instruction[31]}},Instruction[19:12],Instruction[20],Instruction[30:21],1'b0};// J-type: jal (1101111)
    default Immediate = 32'b0;
    endcase
end

endmodule


 
