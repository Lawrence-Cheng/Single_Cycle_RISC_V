module endian_converter(
    in_32bit,
    out_32bit
);
input [31:0] in_32bit;
output [31:0] out_32bit;

assign out_32bit = { in_32bit[7:0], in_32bit[15:8], in_32bit[23:16], in_32bit[31:24]};
    
endmodule