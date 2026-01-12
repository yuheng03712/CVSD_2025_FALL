// Author: Tony Lan
// Data: 2025-11-12
// GF(2^8) Multiplier Module
// p(x) = x^8 + x^4 + x^3 + x^2 + 1

module gf_8_mul (
    input wire [7:0] a,
    input wire [7:0] b,
    output wire [7:0] c
);
    wire s0 = a[0] & b[0];
    wire s1 = (a[1] & b[0]) ^ (a[0] & b[1]);
    wire s2 = (a[2] & b[0]) ^ (a[1] & b[1]) ^ (a[0] & b[2]);
    wire s3 = (a[3] & b[0]) ^ (a[2] & b[1]) ^ (a[1] & b[2]) ^ (a[0] & b[3]);
    wire s4 = (a[4] & b[0]) ^ (a[3] & b[1]) ^ (a[2] & b[2]) ^ (a[1] & b[3]) ^ (a[0] & b[4]);
    wire s5 = (a[5] & b[0]) ^ (a[4] & b[1]) ^ (a[3] & b[2]) ^ (a[2] & b[3]) ^ (a[1] & b[4]) ^ (a[0] & b[5]);
    wire s6 = (a[6] & b[0]) ^ (a[5] & b[1]) ^ (a[4] & b[2]) ^ (a[3] & b[3]) ^ (a[2] & b[4]) ^ (a[1] & b[5]) ^ (a[0] & b[6]);
    wire s7 = (a[7] & b[0]) ^ (a[6] & b[1]) ^ (a[5] & b[2]) ^ (a[4] & b[3]) ^ (a[3] & b[4]) ^ (a[2] & b[5]) ^ (a[1] & b[6]) ^ (a[0] & b[7]);
    wire s8 = (a[7] & b[1]) ^ (a[6] & b[2]) ^ (a[5] & b[3]) ^ (a[4] & b[4]) ^ (a[3] & b[5]) ^ (a[2] & b[6]) ^ (a[1] & b[7]);
    wire s9 = (a[7] & b[2]) ^ (a[6] & b[3]) ^ (a[5] & b[4]) ^ (a[4] & b[5]) ^ (a[3] & b[6]) ^ (a[2] & b[7]);
    wire s10 = (a[7] & b[3]) ^ (a[6] & b[4]) ^ (a[5] & b[5]) ^ (a[4] & b[6]) ^ (a[3] & b[7]);
    wire s11 = (a[7] & b[4]) ^ (a[6] & b[5]) ^ (a[5] & b[6]) ^ (a[4] & b[7]);
    wire s12 = (a[7] & b[5]) ^ (a[6] & b[6]) ^ (a[5] & b[7]);
    wire s13 = (a[7] & b[6]) ^ (a[6] & b[7]);
    wire s14 = a[7] & b[7];

    assign c[0] = s0 ^ s8 ^ s12 ^ s13 ^ s14;
    assign c[1] = s1 ^ s9 ^ s13 ^ s14;
    assign c[2] = s2 ^ s8 ^ s10 ^ s12 ^ s13;
    assign c[3] = s3 ^ s8 ^ s9 ^ s11 ^ s12;
    assign c[4] = s4 ^ s8 ^ s9 ^ s10 ^ s14;
    assign c[5] = s5 ^ s9 ^ s10 ^ s11;
    assign c[6] = s6 ^ s10 ^ s11 ^ s12;
    assign c[7] = s7 ^ s11 ^ s12 ^ s13;
    
endmodule