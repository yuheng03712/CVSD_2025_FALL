// Author: Tony Lan
// Data: 2025-11-12
// GF(2^6) Adder Module
// p(x) = x^6 + x + 1

module gf_6_add (
    input wire [5:0] a,
    input wire [5:0] b,
    output wire [5:0] c
);
    assign c = a ^ b;
endmodule