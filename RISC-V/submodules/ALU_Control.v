module ALU_Control (
    instruction,
    control_signal
);
input [31:0] instruction;
output [3:0] control_signal;

wire op4    = instruction[4];
wire op3    = instruction[3];
wire f3_2   = instruction[14];
wire f3_1   = instruction[13];
wire f3_0   = instruction[12];
wire f7_5   = instruction[30];

assign control_signal[0] = op4 & f3_2 & f3_1 & (!f3_0); 
assign control_signal[1] = !(op4 & (!op3) & f3_1);
assign control_signal[2] = ((!op4) & (!f3_1)) | (f7_5 & op4);
assign control_signal[3] = op4 & (!f3_2) & f3_1;

    
endmodule