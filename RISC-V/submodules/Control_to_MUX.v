module Control_to_MUX (
    Jal,
    Branch,
    Zero,
    Ctrl_signal
);
input Jal, Branch, Zero;
output Ctrl_signal;

assign Ctrl_signal = (Zero & Branch) | Jal;
    
endmodule