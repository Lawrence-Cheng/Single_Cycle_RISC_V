module MUX (
    sel,
    in_1,
    in_0,
    out
);
input sel;
input[31:0] in_1, in_0;
output[31:0] out;

assign out = sel ? in_1 : in_0;

    
endmodule