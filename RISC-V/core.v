// Your single-cycle RISC-V code
`include "submodules/Adder.v"
`include "submodules/ALU_Control.v"
`include "submodules/ALU.v"
`include "submodules/Control_to_MUX.v"
`include "submodules/Control.v"
`include "submodules/endian_converter.v"
`include "submodules/Imm_Gen.v"
`include "submodules/MUX.v"
`include "submodules/Operator_for_Jalr.v"
`include "submodules/PC.v"
`include "submodules/Register_File.v"
module core (
    input clk,
    input rst_n,

    // for mem_D
    output mem_wen_D,          // high: writes data to D-mem, low: reads data from D-mem
    output [31:0] mem_addr_D,  // the specific address to fetch/store data
    output [31:0] mem_wdata_D, // data writing to D-mem
    input  [31:0] mem_rdata_D, // data reading from D-mem

    // for mem_I
    output [31:0] mem_addr_I,  // the fetching address of next instruction
    input  [31:0] mem_rdata_I  // instruction reading from I-mem
);

//PC related
wire [31:0] PC_to_Instruction_Mem;
//instruction memory related
wire [31:0] instruction_after_conversion;
//register file outputs
wire [31:0] Read_data_1;
wire [31:0] Read_data_2;
//immediate
wire [31:0] the_immediate;
//ALU control signal
wire [3:0] ALU_control_signal;
//ALU results
wire [31:0] the_ALU_result;
wire Zero_signal;
//the second input of ALU
wire [31:0] the_2nd_input_to_ALU;

wire [31:0] MUX_beside_D_Mem_to_MUX_RegisterFile_WriteDecide;
wire [31:0] MUX_to_RegisterFile_Write_data;

//Control
wire Jalr, Jal, Branch, MemRead_Write, MemtoReg, ALUSrc, RegWrite;

//Jalr calculation
wire [31:0] Jalr_next_PC;

//sum of the second adder
wire [31:0] sum;

wire Control_to_MUX_signal;
wire [31:0] MUX_after_adder_result;
wire [31:0] the_result_of_PC_plus_four;
wire [31:0] from_MUX_to_PC;
wire [31:0] flipped_rdata_D;
//PC to Instruction memory
PC Program_Counter(.next_instruction(from_MUX_to_PC), .instruction(PC_to_Instruction_Mem), .clk(clk), .rst_n(rst_n));
assign mem_addr_I = PC_to_Instruction_Mem; 
////
//Instruction memory's output 
endian_converter the_Endian_Converter_I_out(.in_32bit(mem_rdata_I), .out_32bit(instruction_after_conversion));
///
//Register_File
Register_File the_Register_File(.clk(clk), .WEN(RegWrite), .Write_register(instruction_after_conversion[11:7]), .Write_data(MUX_to_RegisterFile_Write_data), .Read_register_1(instruction_after_conversion[19:15]), .Read_register_2(instruction_after_conversion[24:20]), .Read_data_1(Read_data_1), .Read_data_2(Read_data_2), .rst_n(rst_n));
//Immediate Generator
Imm_Gen the_Immediate_Generator(.Instruction(instruction_after_conversion), .Immediate(the_immediate));
//ALU Control
ALU_Control the_ALU_Control(.instruction(instruction_after_conversion), .control_signal(ALU_control_signal));
//ALU 
MUX mux_btw_RegisterFile_and_ALU(.sel(ALUSrc), .in_1(the_immediate), .in_0(Read_data_2), .out(the_2nd_input_to_ALU));
ALU the_ALU(.control_signal(ALU_control_signal), .data_1(Read_data_1), .data_2(the_2nd_input_to_ALU), .ALU_result(the_ALU_result), .Zero(Zero_signal));
//endian_converter the_Endian_Converter_D_in_addr(.in_32bit(the_ALU_result), .out_32bit(mem_addr_D));
assign mem_addr_D = the_ALU_result;
endian_converter the_Endian_Converter_D_in_Write_Data(.in_32bit(Read_data_2), .out_32bit(mem_wdata_D));
endian_converter input_D_converter(.in_32bit(mem_rdata_D), .out_32bit(flipped_rdata_D));
MUX mux_beside_Data_Mem(.sel(MemtoReg), .in_1(flipped_rdata_D), .in_0(the_ALU_result), .out(MUX_beside_D_Mem_to_MUX_RegisterFile_WriteDecide));
MUX mux_RegisterFile_WriteDecide(.sel(Jal || Jalr), .in_1(the_result_of_PC_plus_four), .in_0(MUX_beside_D_Mem_to_MUX_RegisterFile_WriteDecide), .out(MUX_to_RegisterFile_Write_data));

//Control
Control the_Control(.Instruction_6_0(instruction_after_conversion[6:0]), .Jalr(Jalr), .Jal(Jal), .Branch(Branch), .MemRead_Write(MemRead_Write), .MemtoReg(MemtoReg), .ALUSrc(ALUSrc), .RegWrite(RegWrite));
assign mem_wen_D = MemRead_Write;

Operator_for_Jalr the_Operator_for_Jalr(.data_from_register_file(Read_data_1), .immediate(the_immediate), .next_PC(Jalr_next_PC));

//Adder
Adder Adder_for_PC_and_immediate(.in_1(PC_to_Instruction_Mem), .in_2(the_immediate), .out(sum));
Control_to_MUX the_Control_to_MUX(.Jal(Jal), .Branch(Branch), .Zero(Zero_signal), .Ctrl_signal(Control_to_MUX_signal));
MUX MUX_after_adder(.sel(Control_to_MUX_signal), .in_1(sum), .in_0(the_result_of_PC_plus_four), .out(MUX_after_adder_result));
Adder Adder_add_four(.in_1(PC_to_Instruction_Mem),.in_2(32'd4),.out(the_result_of_PC_plus_four));
MUX MUX_to_PC(.sel(Jalr), .in_1(Jalr_next_PC), .in_0(MUX_after_adder_result), .out(from_MUX_to_PC));


endmodule