module Control (
    Instruction_6_0,
    Jalr,
    Jal,
    Branch,
    MemRead_Write,
    MemtoReg,
    ALUSrc,
    RegWrite
);
input [6:0] Instruction_6_0;

output  Jalr, Jal, Branch, MemRead_Write, MemtoReg, ALUSrc, RegWrite;

assign Jalr = (Instruction_6_0 == 7'b1100111) ? 1'b1 : 1'b0;
assign Jal = (Instruction_6_0 == 7'b1101111) ? 1'b1 : 1'b0;
assign Branch = (Instruction_6_0 == 7'b1100011) ? 1'b1 : 1'b0;
assign MemRead_Write = (Instruction_6_0 == 7'b0100011) ? 1'b1 : 1'b0; // Write:1(Only SW) / Read:0(the rest and don't care)
assign MemtoReg = (Instruction_6_0 == 7'b0000011) ? 1'b1 : 1'b0; // 0: R-type /1: lw/ the rest don't care
//assign ALUOp = (Instruction_6_0 != 7'b1100111 && Instruction_6_0 != 7'b1101111) ? 1'b1 : 1'b0; //Only Jalr and Jal gets 0
assign ALUSrc = (Instruction_6_0 == 7'b0000011 || Instruction_6_0 == 7'b1100111 || Instruction_6_0 == 7'b0100011) ? 1'b1 : 1'b0; // 1: lw, jalr, sw / 0: R-type, beq / the rest don't care
assign RegWrite = (Instruction_6_0 == 7'b0110011 || Instruction_6_0 == 7'b0000011 || Instruction_6_0 == 7'b1100111 || Instruction_6_0 == 7'b1101111) ? 1'b1 : 1'b0;//R-type, lw, jalr, jal : 1/ the rest : 0
    
endmodule