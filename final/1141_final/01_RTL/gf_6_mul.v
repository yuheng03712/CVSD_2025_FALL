// Author: Tony Lan
// Data: 2025-11-12
// GF(2^6) Multiplier Module
// p(x) = x^6 + x + 1

module gf_6_mul (
    input wire [5:0] a,
    input wire [5:0] b,
    output wire [5:0] c
);
    wire s0 = a[0] & b[0];
    wire s1 = (a[1] & b[0]) ^ (a[0] & b[1]);
    wire s2 = (a[2] & b[0]) ^ (a[1] & b[1]) ^ (a[0] & b[2]);
    wire s3 = (a[3] & b[0]) ^ (a[2] & b[1]) ^ (a[1] & b[2]) ^ (a[0] & b[3]);
    wire s4 = (a[4] & b[0]) ^ (a[3] & b[1]) ^ (a[2] & b[2]) ^ (a[1] & b[3]) ^ (a[0] & b[4]);
    wire s5 = (a[5] & b[0]) ^ (a[4] & b[1]) ^ (a[3] & b[2]) ^ (a[2] & b[3]) ^ (a[1] & b[4]) ^ (a[0] & b[5]);
    wire s6 = (a[5] & b[1]) ^ (a[4] & b[2]) ^ (a[3] & b[3]) ^ (a[2] & b[4]) ^ (a[1] & b[5]);
    wire s7 = (a[5] & b[2]) ^ (a[4] & b[3]) ^ (a[3] & b[4]) ^ (a[2] & b[5]);
    wire s8 = (a[5] & b[3]) ^ (a[4] & b[4]) ^ (a[3] & b[5]);
    wire s9 = (a[5] & b[4]) ^ (a[4] & b[5]);
    wire s10 = a[5] & b[5];

    assign c[0] = s0 ^ s6;
    assign c[1] = s1 ^ s7 ^ s6;
    assign c[2] = s2 ^ s8 ^ s7;
    assign c[3] = s3 ^ s9 ^ s8;
    assign c[4] = s4 ^ s10 ^ s9;
    assign c[5] = s5 ^ s10;

endmodule