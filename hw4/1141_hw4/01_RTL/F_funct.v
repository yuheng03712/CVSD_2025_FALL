module F_Funct(
    input   [47:0] i_key,
    input   [31:0] i_R,
    output  [31:0] o_F
);


wire [47:0] expansion_out = {i_R[ 0],i_R[31],i_R[30],i_R[29]
                            ,i_R[28],i_R[27],i_R[28],i_R[27]
                            ,i_R[26],i_R[25],i_R[24],i_R[23]
                            ,i_R[24],i_R[23],i_R[22],i_R[21]
                            ,i_R[20],i_R[19],i_R[20],i_R[19]
                            ,i_R[18],i_R[17],i_R[16],i_R[15]
                            ,i_R[16],i_R[15],i_R[14],i_R[13]
                            ,i_R[12],i_R[11],i_R[12],i_R[11]
                            ,i_R[10],i_R[ 9],i_R[ 8],i_R[ 7]
                            ,i_R[ 8],i_R[ 7],i_R[ 6],i_R[ 5]
                            ,i_R[ 4],i_R[ 3],i_R[ 4],i_R[ 3]
                            ,i_R[ 2],i_R[ 1],i_R[ 0],i_R[31]};


wire [47:0] xor_out = i_key ^ expansion_out;


wire [5:0] S1_in = xor_out[47:42];
wire [5:0] S2_in = xor_out[41:36];
wire [5:0] S3_in = xor_out[35:30];
wire [5:0] S4_in = xor_out[29:24];
wire [5:0] S5_in = xor_out[23:18];
wire [5:0] S6_in = xor_out[17:12];
wire [5:0] S7_in = xor_out[11: 6];
wire [5:0] S8_in = xor_out[ 5: 0];


wire [3:0] S1_out, S2_out, S3_out, S4_out;
wire [3:0] S5_out, S6_out, S7_out, S8_out;


S1_Box s1(.i_data(S1_in), .o_data(S1_out));
S2_Box s2(.i_data(S2_in), .o_data(S2_out));
S3_Box s3(.i_data(S3_in), .o_data(S3_out));
S4_Box s4(.i_data(S4_in), .o_data(S4_out));
S5_Box s5(.i_data(S5_in), .o_data(S5_out));
S6_Box s6(.i_data(S6_in), .o_data(S6_out));
S7_Box s7(.i_data(S7_in), .o_data(S7_out));
S8_Box s8(.i_data(S8_in), .o_data(S8_out));


wire [31:0] P_in = {S1_out, S2_out, S3_out, S4_out, S5_out, S6_out, S7_out, S8_out};

// P Permutation: 32-bit -> 32-bit
assign o_F = {P_in[16],P_in[25],P_in[12],P_in[11]
             ,P_in[ 3],P_in[20],P_in[ 4],P_in[15]
             ,P_in[31],P_in[17],P_in[ 9],P_in[ 6]
             ,P_in[27],P_in[14],P_in[ 1],P_in[22]
             ,P_in[30],P_in[24],P_in[ 8],P_in[18]
             ,P_in[ 0],P_in[ 5],P_in[29],P_in[23]
             ,P_in[13],P_in[19],P_in[ 2],P_in[26]
             ,P_in[10],P_in[21],P_in[28],P_in[ 7]};

endmodule

//==============================================================================
// S-Box Modules (S1 ~ S8) 
//==============================================================================

// S1 Box
module S1_Box(
    input  [5:0] i_data,
    output [3:0] o_data
);
    wire [1:0] row = {i_data[5], i_data[0]};
    wire [3:0] col = i_data[4:1];
    reg  [3:0] s_out;
    
    always @(*) begin
        case ({row, col})
            6'h00: s_out = 14; 6'h01: s_out = 4;  6'h02: s_out = 13; 6'h03: s_out = 1;
            6'h04: s_out = 2;  6'h05: s_out = 15; 6'h06: s_out = 11; 6'h07: s_out = 8;
            6'h08: s_out = 3;  6'h09: s_out = 10; 6'h0a: s_out = 6;  6'h0b: s_out = 12;
            6'h0c: s_out = 5;  6'h0d: s_out = 9;  6'h0e: s_out = 0;  6'h0f: s_out = 7;
            6'h10: s_out = 0;  6'h11: s_out = 15; 6'h12: s_out = 7;  6'h13: s_out = 4;
            6'h14: s_out = 14; 6'h15: s_out = 2;  6'h16: s_out = 13; 6'h17: s_out = 1;
            6'h18: s_out = 10; 6'h19: s_out = 6;  6'h1a: s_out = 12; 6'h1b: s_out = 11;
            6'h1c: s_out = 9;  6'h1d: s_out = 5;  6'h1e: s_out = 3;  6'h1f: s_out = 8;
            6'h20: s_out = 4;  6'h21: s_out = 1;  6'h22: s_out = 14; 6'h23: s_out = 8;
            6'h24: s_out = 13; 6'h25: s_out = 6;  6'h26: s_out = 2;  6'h27: s_out = 11;
            6'h28: s_out = 15; 6'h29: s_out = 12; 6'h2a: s_out = 9;  6'h2b: s_out = 7;
            6'h2c: s_out = 3;  6'h2d: s_out = 10; 6'h2e: s_out = 5;  6'h2f: s_out = 0;
            6'h30: s_out = 15; 6'h31: s_out = 12; 6'h32: s_out = 8;  6'h33: s_out = 2;
            6'h34: s_out = 4;  6'h35: s_out = 9;  6'h36: s_out = 1;  6'h37: s_out = 7;
            6'h38: s_out = 5;  6'h39: s_out = 11; 6'h3a: s_out = 3;  6'h3b: s_out = 14;
            6'h3c: s_out = 10; 6'h3d: s_out = 0;  6'h3e: s_out = 6;  6'h3f: s_out = 13;

        endcase
    end
    assign o_data = s_out;
endmodule

// S2 Box
module S2_Box(
    input  [5:0] i_data,
    output [3:0] o_data
);
    wire [1:0] row = {i_data[5], i_data[0]};
    wire [3:0] col = i_data[4:1];
    reg  [3:0] s_out;
    
    always @(*) begin
        case ({row, col})
            6'h00: s_out = 15; 6'h01: s_out = 1;  6'h02: s_out = 8;  6'h03: s_out = 14;
            6'h04: s_out = 6;  6'h05: s_out = 11; 6'h06: s_out = 3;  6'h07: s_out = 4;
            6'h08: s_out = 9;  6'h09: s_out = 7;  6'h0a: s_out = 2;  6'h0b: s_out = 13;
            6'h0c: s_out = 12; 6'h0d: s_out = 0;  6'h0e: s_out = 5;  6'h0f: s_out = 10;
            6'h10: s_out = 3;  6'h11: s_out = 13; 6'h12: s_out = 4;  6'h13: s_out = 7;
            6'h14: s_out = 15; 6'h15: s_out = 2;  6'h16: s_out = 8;  6'h17: s_out = 14;
            6'h18: s_out = 12; 6'h19: s_out = 0;  6'h1a: s_out = 1;  6'h1b: s_out = 10;
            6'h1c: s_out = 6;  6'h1d: s_out = 9;  6'h1e: s_out = 11; 6'h1f: s_out = 5;
            6'h20: s_out = 0;  6'h21: s_out = 14; 6'h22: s_out = 7;  6'h23: s_out = 11;
            6'h24: s_out = 10; 6'h25: s_out = 4;  6'h26: s_out = 13; 6'h27: s_out = 1;
            6'h28: s_out = 5;  6'h29: s_out = 8;  6'h2a: s_out = 12; 6'h2b: s_out = 6;
            6'h2c: s_out = 9;  6'h2d: s_out = 3;  6'h2e: s_out = 2;  6'h2f: s_out = 15;
            6'h30: s_out = 13; 6'h31: s_out = 8;  6'h32: s_out = 10; 6'h33: s_out = 1;
            6'h34: s_out = 3;  6'h35: s_out = 15; 6'h36: s_out = 4;  6'h37: s_out = 2;
            6'h38: s_out = 11; 6'h39: s_out = 6;  6'h3a: s_out = 7;  6'h3b: s_out = 12;
            6'h3c: s_out = 0;  6'h3d: s_out = 5;  6'h3e: s_out = 14; 6'h3f: s_out = 9;
        endcase
    end
    assign o_data = s_out;
endmodule

// S3 Box
module S3_Box(
    input  [5:0] i_data,
    output [3:0] o_data
);
    wire [1:0] row = {i_data[5], i_data[0]};
    wire [3:0] col = i_data[4:1];
    reg  [3:0] s_out;
    
    always @(*) begin
        case ({row, col})
            6'h00: s_out = 10; 6'h01: s_out = 0;  6'h02: s_out = 9;  6'h03: s_out = 14;
            6'h04: s_out = 6;  6'h05: s_out = 3;  6'h06: s_out = 15; 6'h07: s_out = 5;
            6'h08: s_out = 1;  6'h09: s_out = 13; 6'h0a: s_out = 12; 6'h0b: s_out = 7;
            6'h0c: s_out = 11; 6'h0d: s_out = 4;  6'h0e: s_out = 2;  6'h0f: s_out = 8;
            6'h10: s_out = 13; 6'h11: s_out = 7;  6'h12: s_out = 0;  6'h13: s_out = 9;
            6'h14: s_out = 3;  6'h15: s_out = 4;  6'h16: s_out = 6;  6'h17: s_out = 10;
            6'h18: s_out = 2;  6'h19: s_out = 8;  6'h1a: s_out = 5;  6'h1b: s_out = 14;
            6'h1c: s_out = 12; 6'h1d: s_out = 11; 6'h1e: s_out = 15; 6'h1f: s_out = 1;
            6'h20: s_out = 13; 6'h21: s_out = 6;  6'h22: s_out = 4;  6'h23: s_out = 9;
            6'h24: s_out = 8;  6'h25: s_out = 15; 6'h26: s_out = 3;  6'h27: s_out = 0;
            6'h28: s_out = 11; 6'h29: s_out = 1;  6'h2a: s_out = 2;  6'h2b: s_out = 12;
            6'h2c: s_out = 5;  6'h2d: s_out = 10; 6'h2e: s_out = 14; 6'h2f: s_out = 7;
            6'h30: s_out = 1;  6'h31: s_out = 10; 6'h32: s_out = 13; 6'h33: s_out = 0;
            6'h34: s_out = 6;  6'h35: s_out = 9;  6'h36: s_out = 8;  6'h37: s_out = 7;
            6'h38: s_out = 4;  6'h39: s_out = 15; 6'h3a: s_out = 14; 6'h3b: s_out = 3;
            6'h3c: s_out = 11; 6'h3d: s_out = 5;  6'h3e: s_out = 2;  6'h3f: s_out = 12;
        endcase
    end
    assign o_data = s_out;
endmodule

// S4 Box
module S4_Box(
    input  [5:0] i_data,
    output [3:0] o_data
);
    wire [1:0] row = {i_data[5], i_data[0]};
    wire [3:0] col = i_data[4:1];
    reg  [3:0] s_out;
    
    always @(*) begin
        case ({row, col})
            6'h00: s_out = 7;  6'h01: s_out = 13; 6'h02: s_out = 14; 6'h03: s_out = 3;
            6'h04: s_out = 0;  6'h05: s_out = 6;  6'h06: s_out = 9;  6'h07: s_out = 10;
            6'h08: s_out = 1;  6'h09: s_out = 2;  6'h0a: s_out = 8;  6'h0b: s_out = 5;
            6'h0c: s_out = 11; 6'h0d: s_out = 12; 6'h0e: s_out = 4;  6'h0f: s_out = 15;
            6'h10: s_out = 13; 6'h11: s_out = 8;  6'h12: s_out = 11; 6'h13: s_out = 5;
            6'h14: s_out = 6;  6'h15: s_out = 15; 6'h16: s_out = 0;  6'h17: s_out = 3;
            6'h18: s_out = 4;  6'h19: s_out = 7;  6'h1a: s_out = 2;  6'h1b: s_out = 12;
            6'h1c: s_out = 1;  6'h1d: s_out = 10; 6'h1e: s_out = 14; 6'h1f: s_out = 9;
            6'h20: s_out = 10; 6'h21: s_out = 6;  6'h22: s_out = 9;  6'h23: s_out = 0;
            6'h24: s_out = 12; 6'h25: s_out = 11; 6'h26: s_out = 7;  6'h27: s_out = 13;
            6'h28: s_out = 15; 6'h29: s_out = 1;  6'h2a: s_out = 3;  6'h2b: s_out = 14;
            6'h2c: s_out = 5;  6'h2d: s_out = 2;  6'h2e: s_out = 8;  6'h2f: s_out = 4;
            6'h30: s_out = 3;  6'h31: s_out = 15; 6'h32: s_out = 0;  6'h33: s_out = 6;
            6'h34: s_out = 10; 6'h35: s_out = 1;  6'h36: s_out = 13; 6'h37: s_out = 8;
            6'h38: s_out = 9;  6'h39: s_out = 4;  6'h3a: s_out = 5;  6'h3b: s_out = 11;
            6'h3c: s_out = 12; 6'h3d: s_out = 7;  6'h3e: s_out = 2;  6'h3f: s_out = 14;
        endcase
    end
    assign o_data = s_out;
endmodule

// S5 Box
module S5_Box(
    input  [5:0] i_data,
    output [3:0] o_data
);
    wire [1:0] row = {i_data[5], i_data[0]};
    wire [3:0] col = i_data[4:1];
    reg  [3:0] s_out;
    
    always @(*) begin
        case ({row, col})
            6'h00: s_out = 2;  6'h01: s_out = 12; 6'h02: s_out = 4;  6'h03: s_out = 1;
            6'h04: s_out = 7;  6'h05: s_out = 10; 6'h06: s_out = 11; 6'h07: s_out = 6;
            6'h08: s_out = 8;  6'h09: s_out = 5;  6'h0a: s_out = 3;  6'h0b: s_out = 15;
            6'h0c: s_out = 13; 6'h0d: s_out = 0;  6'h0e: s_out = 14; 6'h0f: s_out = 9;
            6'h10: s_out = 14; 6'h11: s_out = 11; 6'h12: s_out = 2;  6'h13: s_out = 12;
            6'h14: s_out = 4;  6'h15: s_out = 7;  6'h16: s_out = 13; 6'h17: s_out = 1;
            6'h18: s_out = 5;  6'h19: s_out = 0;  6'h1a: s_out = 15; 6'h1b: s_out = 10;
            6'h1c: s_out = 3;  6'h1d: s_out = 9;  6'h1e: s_out = 8;  6'h1f: s_out = 6;
            6'h20: s_out = 4;  6'h21: s_out = 2;  6'h22: s_out = 1;  6'h23: s_out = 11;
            6'h24: s_out = 10; 6'h25: s_out = 13; 6'h26: s_out = 7;  6'h27: s_out = 8;
            6'h28: s_out = 15; 6'h29: s_out = 9;  6'h2a: s_out = 12; 6'h2b: s_out = 5;
            6'h2c: s_out = 6;  6'h2d: s_out = 3;  6'h2e: s_out = 0;  6'h2f: s_out = 14;
            6'h30: s_out = 11; 6'h31: s_out = 8;  6'h32: s_out = 12; 6'h33: s_out = 7;
            6'h34: s_out = 1;  6'h35: s_out = 14; 6'h36: s_out = 2;  6'h37: s_out = 13;
            6'h38: s_out = 6;  6'h39: s_out = 15; 6'h3a: s_out = 0;  6'h3b: s_out = 9;
            6'h3c: s_out = 10; 6'h3d: s_out = 4;  6'h3e: s_out = 5;  6'h3f: s_out = 3;
        endcase
    end
    assign o_data = s_out;
endmodule

// S6 Box
module S6_Box(
    input  [5:0] i_data,
    output [3:0] o_data
);
    wire [1:0] row = {i_data[5], i_data[0]};
    wire [3:0] col = i_data[4:1];
    reg  [3:0] s_out;
    
    always @(*) begin
        case ({row, col})
            6'h00: s_out = 12; 6'h01: s_out = 1;  6'h02: s_out = 10; 6'h03: s_out = 15;
            6'h04: s_out = 9;  6'h05: s_out = 2;  6'h06: s_out = 6;  6'h07: s_out = 8;
            6'h08: s_out = 0;  6'h09: s_out = 13; 6'h0a: s_out = 3;  6'h0b: s_out = 4;
            6'h0c: s_out = 14; 6'h0d: s_out = 7;  6'h0e: s_out = 5;  6'h0f: s_out = 11;
            6'h10: s_out = 10; 6'h11: s_out = 15; 6'h12: s_out = 4;  6'h13: s_out = 2;
            6'h14: s_out = 7;  6'h15: s_out = 12; 6'h16: s_out = 9;  6'h17: s_out = 5;
            6'h18: s_out = 6;  6'h19: s_out = 1;  6'h1a: s_out = 13; 6'h1b: s_out = 14;
            6'h1c: s_out = 0;  6'h1d: s_out = 11; 6'h1e: s_out = 3;  6'h1f: s_out = 8;
            6'h20: s_out = 9;  6'h21: s_out = 14; 6'h22: s_out = 15; 6'h23: s_out = 5;
            6'h24: s_out = 2;  6'h25: s_out = 8;  6'h26: s_out = 12; 6'h27: s_out = 3;
            6'h28: s_out = 7;  6'h29: s_out = 0;  6'h2a: s_out = 4;  6'h2b: s_out = 10;
            6'h2c: s_out = 1;  6'h2d: s_out = 13; 6'h2e: s_out = 11; 6'h2f: s_out = 6;
            6'h30: s_out = 4;  6'h31: s_out = 3;  6'h32: s_out = 2;  6'h33: s_out = 12;
            6'h34: s_out = 9;  6'h35: s_out = 5;  6'h36: s_out = 15; 6'h37: s_out = 10;
            6'h38: s_out = 11; 6'h39: s_out = 14; 6'h3a: s_out = 1;  6'h3b: s_out = 7;
            6'h3c: s_out = 6;  6'h3d: s_out = 0;  6'h3e: s_out = 8;  6'h3f: s_out = 13;
        endcase
    end
    assign o_data = s_out;
endmodule

// S7 Box
module S7_Box(
    input  [5:0] i_data,
    output [3:0] o_data
);
    wire [1:0] row = {i_data[5], i_data[0]};
    wire [3:0] col = i_data[4:1];
    reg  [3:0] s_out;
    
    always @(*) begin
        case ({row, col})
            6'h00: s_out = 4;  6'h01: s_out = 11; 6'h02: s_out = 2;  6'h03: s_out = 14;
            6'h04: s_out = 15; 6'h05: s_out = 0;  6'h06: s_out = 8;  6'h07: s_out = 13;
            6'h08: s_out = 3;  6'h09: s_out = 12; 6'h0a: s_out = 9;  6'h0b: s_out = 7;
            6'h0c: s_out = 5;  6'h0d: s_out = 10; 6'h0e: s_out = 6;  6'h0f: s_out = 1;
            6'h10: s_out = 13; 6'h11: s_out = 0;  6'h12: s_out = 11; 6'h13: s_out = 7;
            6'h14: s_out = 4;  6'h15: s_out = 9;  6'h16: s_out = 1;  6'h17: s_out = 10;
            6'h18: s_out = 14; 6'h19: s_out = 3;  6'h1a: s_out = 5;  6'h1b: s_out = 12;
            6'h1c: s_out = 2;  6'h1d: s_out = 15; 6'h1e: s_out = 8;  6'h1f: s_out = 6;
            6'h20: s_out = 1;  6'h21: s_out = 4;  6'h22: s_out = 11; 6'h23: s_out = 13;
            6'h24: s_out = 12; 6'h25: s_out = 3;  6'h26: s_out = 7;  6'h27: s_out = 14;
            6'h28: s_out = 10; 6'h29: s_out = 15; 6'h2a: s_out = 6;  6'h2b: s_out = 8;
            6'h2c: s_out = 0;  6'h2d: s_out = 5;  6'h2e: s_out = 9;  6'h2f: s_out = 2;
            6'h30: s_out = 6;  6'h31: s_out = 11; 6'h32: s_out = 13; 6'h33: s_out = 8;
            6'h34: s_out = 1;  6'h35: s_out = 4;  6'h36: s_out = 10; 6'h37: s_out = 7;
            6'h38: s_out = 9;  6'h39: s_out = 5;  6'h3a: s_out = 0;  6'h3b: s_out = 15;
            6'h3c: s_out = 14; 6'h3d: s_out = 2;  6'h3e: s_out = 3;  6'h3f: s_out = 12;
        endcase
    end
    assign o_data = s_out;
endmodule

// S8 Box
module S8_Box(
    input  [5:0] i_data,
    output [3:0] o_data
);
    wire [1:0] row = {i_data[5], i_data[0]};
    wire [3:0] col = i_data[4:1];
    reg  [3:0] s_out;
    
    always @(*) begin
        case ({row, col})
            6'h00: s_out = 13; 6'h01: s_out = 2;  6'h02: s_out = 8;  6'h03: s_out = 4;
            6'h04: s_out = 6;  6'h05: s_out = 15; 6'h06: s_out = 11; 6'h07: s_out = 1;
            6'h08: s_out = 10; 6'h09: s_out = 9;  6'h0a: s_out = 3;  6'h0b: s_out = 14;
            6'h0c: s_out = 5;  6'h0d: s_out = 0;  6'h0e: s_out = 12; 6'h0f: s_out = 7;
            6'h10: s_out = 1;  6'h11: s_out = 15; 6'h12: s_out = 13; 6'h13: s_out = 8;
            6'h14: s_out = 10; 6'h15: s_out = 3;  6'h16: s_out = 7;  6'h17: s_out = 4;
            6'h18: s_out = 12; 6'h19: s_out = 5;  6'h1a: s_out = 6;  6'h1b: s_out = 11;
            6'h1c: s_out = 0;  6'h1d: s_out = 14; 6'h1e: s_out = 9;  6'h1f: s_out = 2;
            6'h20: s_out = 7;  6'h21: s_out = 11; 6'h22: s_out = 4;  6'h23: s_out = 1;
            6'h24: s_out = 9;  6'h25: s_out = 12; 6'h26: s_out = 14; 6'h27: s_out = 2;
            6'h28: s_out = 0;  6'h29: s_out = 6;  6'h2a: s_out = 10; 6'h2b: s_out = 13;
            6'h2c: s_out = 15; 6'h2d: s_out = 3;  6'h2e: s_out = 5;  6'h2f: s_out = 8;
            6'h30: s_out = 2;  6'h31: s_out = 1;  6'h32: s_out = 14; 6'h33: s_out = 7;
            6'h34: s_out = 4;  6'h35: s_out = 10; 6'h36: s_out = 8;  6'h37: s_out = 13;
            6'h38: s_out = 15; 6'h39: s_out = 12; 6'h3a: s_out = 9;  6'h3b: s_out = 0;
            6'h3c: s_out = 3;  6'h3d: s_out = 5;  6'h3e: s_out = 6;  6'h3f: s_out = 11;
        endcase
    end
    assign o_data = s_out;
endmodule
