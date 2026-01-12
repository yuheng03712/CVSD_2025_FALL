// Author: Tony Lan
// Data: 2025-11-16
// GF(2^10) Adder Module
// p(x) = x^10 + x^3 + 1

module gf_10_add (
    input wire [9:0] a,
    input wire [9:0] b,
    output wire [9:0] c
);
    assign c = a ^ b;
endmodule