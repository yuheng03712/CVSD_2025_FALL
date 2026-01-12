// Author: Tony Lan
// Data: 2025-11-16
// GF(2^8) Adder Module
// p(x) = x^8 + x^4 + x^3 + x^2 + 1

module gf_8_add (
    input wire [7:0] a,
    input wire [7:0] b,
    output wire [7:0] c
);
    assign c = a ^ b;
endmodule