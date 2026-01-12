
module gf_6_s1 (
    input wire clk,
    input wire rst_n,
    input wire [1:0] mode,
    input wire start, // start = 1, when the first r_i comes
    input wire r0,
    input wire r1,
    input wire r2, 
    input wire r3,
    input wire r4,
    input wire r5,
    input wire r6,
    input wire r7,

    output wire [5:0] syndrome_out
);
    wire [5:0] c0, c1, c2, c3, c4, c5, c6, c7, c8;

    wire [5:0] sum01, sum23, sum45, sum67;
    wire [5:0] sum0123, sum4567;
    wire [5:0] sum_final, sum_final_add_syndrome;

    wire [5:0] mul_input;
    wire [5:0] syndrome_mul_a_8;

    reg [5:0] syndrome, next_syndrome;

    // multiplier (simplified as mux)
    assign c0 = (r0 == 1'b1) ? 6'b000110: 6'b000000; // a^7
    assign c1 = (r1 == 1'b1) ? 6'b000011: 6'b000000; // a^6
    assign c2 = (r2 == 1'b1) ? 6'b100000: 6'b000000; // a^5
    assign c3 = (r3 == 1'b1) ? 6'b010000: 6'b000000; // a^4
    assign c4 = (r4 == 1'b1) ? 6'b001000: 6'b000000; // a^3
    assign c5 = (r5 == 1'b1) ? 6'b000100: 6'b000000; // a^2
    assign c6 = (r6 == 1'b1) ? 6'b000010: 6'b000000; // a^1
    assign c7 = (r7 == 1'b1) ? 6'b000001: 6'b000000; // a^0

    // adder
    gf_6_add u_gf_6_add_01 (
        .a(c0),
        .b(c1),
        .c(sum01)
    );
    gf_6_add u_gf_6_add_23 (
        .a(c2),
        .b(c3),
        .c(sum23)
    );
    gf_6_add u_gf_6_add_45 (
        .a(c4),
        .b(c5),
        .c(sum45)
    );
    gf_6_add u_gf_6_add_67 (
        .a(c6),
        .b(c7),
        .c(sum67)
    );
    gf_6_add u_gf_6_add_0123 (
        .a(sum01),
        .b(sum23),
        .c(sum0123)
    );
    gf_6_add u_gf_6_add_4567 (
        .a(sum45),
        .b(sum67),
        .c(sum4567)
    );
    gf_6_add u_gf_6_add_final (
        .a(sum0123),
        .b(sum4567),
        .c(sum_final)
    );

    //assign mul_input = (start) ? 6'b000000 : syndrome;
    gf_6_mul u_gf_6_mul_final_syndrome (
        .a(syndrome),
        .b(6'b001100), // a^8
        .c(syndrome_mul_a_8)
    );
    gf_6_add u_gf_6_add_final_syndrome (
        .a(sum_final),
        .b(syndrome_mul_a_8),
        .c(sum_final_add_syndrome)
    );

    // syndrome register
    always @(posedge clk) begin
        //if(rst_n == 0) syndrome <= 6'b0;
        if(mode == 2'd0) begin
            if(start) syndrome <= sum_final;
            else syndrome <= sum_final_add_syndrome; 
        end
        
    end
    
    assign syndrome_out = syndrome;
endmodule
module gf_6_s3 (
    input wire clk,
    input wire rst_n,
    input wire [1:0] mode,
    input wire start, // start = 1, when the first r_i comes
    input wire r0,
    input wire r1,
    input wire r2, 
    input wire r3,
    input wire r4,
    input wire r5,
    input wire r6,
    input wire r7,

    output wire [5:0] syndrome_out
);
    wire [5:0] c0, c1, c2, c3, c4, c5, c6, c7, c8;

    wire [5:0] sum01, sum23, sum45, sum67;
    wire [5:0] sum0123, sum4567;
    wire [5:0] sum_final, sum_final_add_syndrome;

    wire [5:0] mul_input;
    wire [5:0] syndrome_mul_a_24;

    reg [5:0] syndrome, next_syndrome;

    // multiplier (simplified as mux)
    assign c0 = (r0 == 1'b1) ? 6'b111011: 6'b000000; // a^21
    assign c1 = (r1 == 1'b1) ? 6'b001111: 6'b000000; // a^18
    assign c2 = (r2 == 1'b1) ? 6'b101000: 6'b000000; // a^15
    assign c3 = (r3 == 1'b1) ? 6'b000101: 6'b000000; // a^12
    assign c4 = (r4 == 1'b1) ? 6'b011000: 6'b000000; // a^9
    assign c5 = (r5 == 1'b1) ? 6'b000011: 6'b000000; // a^6
    assign c6 = (r6 == 1'b1) ? 6'b001000: 6'b000000; // a^3
    assign c7 = (r7 == 1'b1) ? 6'b000001: 6'b000000; // a^0

    // adder
    gf_6_add u_gf_6_add_01 (
        .a(c0),
        .b(c1),
        .c(sum01)
    );
    gf_6_add u_gf_6_add_23 (
        .a(c2),
        .b(c3),
        .c(sum23)
    );
    gf_6_add u_gf_6_add_45 (
        .a(c4),
        .b(c5),
        .c(sum45)
    );
    gf_6_add u_gf_6_add_67 (
        .a(c6),
        .b(c7),
        .c(sum67)
    );
    gf_6_add u_gf_6_add_0123 (
        .a(sum01),
        .b(sum23),
        .c(sum0123)
    );
    gf_6_add u_gf_6_add_4567 (
        .a(sum45),
        .b(sum67),
        .c(sum4567)
    );
    gf_6_add u_gf_6_add_final (
        .a(sum0123),
        .b(sum4567),
        .c(sum_final)
    );

    //assign mul_input = (start) ? 6'b000000 : syndrome;
    gf_6_mul u_gf_6_mul_final_syndrome (
        .a(syndrome),
        .b(6'b010001), // a^24
        .c(syndrome_mul_a_24)
    );
    gf_6_add u_gf_6_add_final_syndrome (
        .a(sum_final),
        .b(syndrome_mul_a_24),
        .c(sum_final_add_syndrome)
    );

    // syndrome register
    always @(posedge clk) begin
        //if(rst_n == 0) syndrome <= 6'b0;
        if(mode == 2'd0) begin
            if(start) syndrome <= sum_final;
            else syndrome <= sum_final_add_syndrome; 
        end
    end
    
    assign syndrome_out = syndrome;
endmodule
module gf_8_s1 (
    input wire clk,
    input wire rst_n,
    input wire [1:0] mode, 

    input wire start, // start = 1, when the first r_i comes
    input wire r0,
    input wire r1,
    input wire r2, 
    input wire r3,
    input wire r4,
    input wire r5,
    input wire r6,
    input wire r7,

    output wire [7:0] syndrome_out
);
    wire [7:0] c0, c1, c2, c3, c4, c5, c6, c7, c8;

    wire [7:0] sum01, sum23, sum45, sum67;
    wire [7:0] sum0123, sum4567;
    wire [7:0] sum_final, sum_final_add_syndrome;

    wire [7:0] mul_input;
    wire [7:0] syndrome_mul_a_8;

    reg [7:0] syndrome, next_syndrome;

    // multiplier (simplified as mux)
    assign c0 = (r0 == 1'b1) ? 8'b10000000: 8'b00000000; // a^7
    assign c1 = (r1 == 1'b1) ? 8'b01000000: 8'b00000000; // a^6
    assign c2 = (r2 == 1'b1) ? 8'b00100000: 8'b00000000; // a^5
    assign c3 = (r3 == 1'b1) ? 8'b00010000: 8'b00000000; // a^4
    assign c4 = (r4 == 1'b1) ? 8'b00001000: 8'b00000000; // a^3
    assign c5 = (r5 == 1'b1) ? 8'b00000100: 8'b00000000; // a^2
    assign c6 = (r6 == 1'b1) ? 8'b00000010: 8'b00000000; // a^1
    assign c7 = (r7 == 1'b1) ? 8'b00000001: 8'b00000000; // a^0

    // adder
    gf_8_add u_gf_8_add_01 (
        .a(c0),
        .b(c1),
        .c(sum01)
    );
    gf_8_add u_gf_8_add_23 (
        .a(c2),
        .b(c3),
        .c(sum23)
    );
    gf_8_add u_gf_8_add_45 (
        .a(c4),
        .b(c5),
        .c(sum45)
    );
    gf_8_add u_gf_8_add_67 (
        .a(c6),
        .b(c7),
        .c(sum67)
    );
    gf_8_add u_gf_8_add_0123 (
        .a(sum01),
        .b(sum23),
        .c(sum0123)
    );
    gf_8_add u_gf_8_add_4567 (
        .a(sum45),
        .b(sum67),
        .c(sum4567)
    );
    gf_8_add u_gf_8_add_final (
        .a(sum0123),
        .b(sum4567),
        .c(sum_final)
    );

    //assign mul_input = (start) ? 8'b00000000 : syndrome;
    gf_8_mul u_gf_8_mul_final_syndrome (
        .a(syndrome),
        .b(8'b00011101), // a^8
        .c(syndrome_mul_a_8)
    );
    gf_8_add u_gf_8_add_final_syndrome (
        .a(sum_final),
        .b(syndrome_mul_a_8),
        .c(sum_final_add_syndrome)
    );

    // syndrome register
    always @(posedge clk) begin
        //if(rst_n == 0) syndrome <= 8'b0;
        if(mode == 2'd1) begin
            if(start) syndrome <= sum_final;
            else syndrome <= sum_final_add_syndrome; 
        end
    end
    
    assign syndrome_out = syndrome;
endmodule
module gf_8_s3 (
    input wire clk,
    input wire rst_n,
    input wire [1:0] mode,

    input wire start, // start = 1, when the first r_i comes
    input wire r0,
    input wire r1,
    input wire r2, 
    input wire r3,
    input wire r4,
    input wire r5,
    input wire r6,
    input wire r7,

    output wire [7:0] syndrome_out
);
    wire [7:0] c0, c1, c2, c3, c4, c5, c6, c7, c8;

    wire [7:0] sum01, sum23, sum45, sum67;
    wire [7:0] sum0123, sum4567;
    wire [7:0] sum_final, sum_final_add_syndrome;

    wire [7:0] mul_input;
    wire [7:0] syndrome_mul_a_24;

    reg [7:0] syndrome, next_syndrome;

    // multiplier (simplified as mux)
    assign c0 = (r0 == 1'b1) ? 8'b01110101: 8'b00000000; // a^21
    assign c1 = (r1 == 1'b1) ? 8'b00101101: 8'b00000000; // a^18
    assign c2 = (r2 == 1'b1) ? 8'b00100110: 8'b00000000; // a^15
    assign c3 = (r3 == 1'b1) ? 8'b11001101: 8'b00000000; // a^12
    assign c4 = (r4 == 1'b1) ? 8'b00111010: 8'b00000000; // a^9
    assign c5 = (r5 == 1'b1) ? 8'b01000000: 8'b00000000; // a^6
    assign c6 = (r6 == 1'b1) ? 8'b00001000: 8'b00000000; // a^3
    assign c7 = (r7 == 1'b1) ? 8'b00000001: 8'b00000000; // a^0

    // adder
    gf_8_add u_gf_8_add_01 (
        .a(c0),
        .b(c1),
        .c(sum01)
    );
    gf_8_add u_gf_8_add_23 (
        .a(c2),
        .b(c3),
        .c(sum23)
    );
    gf_8_add u_gf_8_add_45 (
        .a(c4),
        .b(c5),
        .c(sum45)
    );
    gf_8_add u_gf_8_add_67 (
        .a(c6),
        .b(c7),
        .c(sum67)
    );
    gf_8_add u_gf_8_add_0123 (
        .a(sum01),
        .b(sum23),
        .c(sum0123)
    );
    gf_8_add u_gf_8_add_4567 (
        .a(sum45),
        .b(sum67),
        .c(sum4567)
    );
    gf_8_add u_gf_8_add_final (
        .a(sum0123),
        .b(sum4567),
        .c(sum_final)
    );

    //assign mul_input = (start) ? 8'b00000000 : syndrome;
    gf_8_mul u_gf_8_mul_final_syndrome (
        .a(syndrome),
        .b(8'b10001111), // a^24
        .c(syndrome_mul_a_24)
    );
    gf_8_add u_gf_8_add_final_syndrome (
        .a(sum_final),
        .b(syndrome_mul_a_24),
        .c(sum_final_add_syndrome)
    );

    // syndrome register
    always @(posedge clk ) begin
        //if(rst_n == 0) syndrome <= 8'b0;
        if(mode == 2'd1) begin
            if(start) syndrome <= sum_final;
            else syndrome <= sum_final_add_syndrome; 
        end
    end
    
    assign syndrome_out = syndrome;
endmodule
module gf_10_s1 (
    input wire clk,
    input wire rst_n,
    input wire [1:0] mode,

    input wire start, // start = 1, when the first r_i comes
    input wire r0,
    input wire r1,
    input wire r2, 
    input wire r3,
    input wire r4,
    input wire r5,
    input wire r6,
    input wire r7,

    output wire [9:0] syndrome_out
);
    wire [9:0] c0, c1, c2, c3, c4, c5, c6, c7, c8;

    wire [9:0] sum01, sum23, sum45, sum67;
    wire [9:0] sum0123, sum4567;
    wire [9:0] sum_final, sum_final_add_syndrome;

    wire [9:0] mul_input;
    wire [9:0] syndrome_mul_a_8;

    reg [9:0] syndrome, next_syndrome;

    // multiplier (simplified as mux)
    assign c0 = (r0 == 1'b1) ? 10'b0010000000: 10'b00000000; // a^7
    assign c1 = (r1 == 1'b1) ? 10'b0001000000: 10'b00000000; // a^6
    assign c2 = (r2 == 1'b1) ? 10'b0000100000: 10'b00000000; // a^5
    assign c3 = (r3 == 1'b1) ? 10'b0000010000: 10'b00000000; // a^4
    assign c4 = (r4 == 1'b1) ? 10'b0000001000: 10'b00000000; // a^3
    assign c5 = (r5 == 1'b1) ? 10'b0000000100: 10'b00000000; // a^2
    assign c6 = (r6 == 1'b1) ? 10'b0000000010: 10'b00000000; // a^1
    assign c7 = (r7 == 1'b1) ? 10'b0000000001: 10'b00000000; // a^0

    // adder
    gf_10_add u_gf_10_add_01 (
        .a(c0),
        .b(c1),
        .c(sum01)
    );
    gf_10_add u_gf_10_add_23 (
        .a(c2),
        .b(c3),
        .c(sum23)
    );
    gf_10_add u_gf_10_add_45 (
        .a(c4),
        .b(c5),
        .c(sum45)
    );
    gf_10_add u_gf_10_add_67 (
        .a(c6),
        .b(c7),
        .c(sum67)
    );
    gf_10_add u_gf_10_add_0123 (
        .a(sum01),
        .b(sum23),
        .c(sum0123)
    );
    gf_10_add u_gf_10_add_4567 (
        .a(sum45),
        .b(sum67),
        .c(sum4567)
    );
    gf_10_add u_gf_10_add_final (
        .a(sum0123),
        .b(sum4567),
        .c(sum_final)
    );

    //assign mul_input = (start) ? 10'b0000000000 : syndrome;
    gf_10_mul u_gf_10_mul_final_syndrome (
        .a(syndrome),
        .b(10'b0100000000), // a^8
        .c(syndrome_mul_a_8)
    );
    gf_10_add u_gf_10_add_final_syndrome (
        .a(sum_final),
        .b(syndrome_mul_a_8),
        .c(sum_final_add_syndrome)
    );

    // syndrome register
    always @(posedge clk ) begin
        //if(rst_n == 0) syndrome <= 10'b0;
         if(mode == 2'd2) begin
            if(start) syndrome <= sum_final;
            else syndrome <= sum_final_add_syndrome;
         end
    end
    
    assign syndrome_out = syndrome;
endmodule
module gf_10_s3 (
    input wire clk,
    input wire rst_n,
    input wire [1:0] mode,

    input wire start, // start = 1, when the first r_i comes
    input wire r0,
    input wire r1,
    input wire r2, 
    input wire r3,
    input wire r4,
    input wire r5,
    input wire r6,
    input wire r7,

    output wire [9:0] syndrome_out
);
    wire [9:0] c0, c1, c2, c3, c4, c5, c6, c7, c8;

    wire [9:0] sum01, sum23, sum45, sum67;
    wire [9:0] sum0123, sum4567;
    wire [9:0] sum_final, sum_final_add_syndrome;

    wire [9:0] mul_input;
    wire [9:0] syndrome_mul_a_24;

    reg [9:0] syndrome, next_syndrome;

    // multiplier (simplified as mux)
    assign c0 = (r0 == 1'b1) ? 10'b0010000010: 10'b00000000; // a^21
    assign c1 = (r1 == 1'b1) ? 10'b0100010010: 10'b00000000; // a^18
    assign c2 = (r2 == 1'b1) ? 10'b0100100000: 10'b00000000; // a^15
    assign c3 = (r3 == 1'b1) ? 10'b0000100100: 10'b00000000; // a^12
    assign c4 = (r4 == 1'b1) ? 10'b1000000000: 10'b00000000; // a^9
    assign c5 = (r5 == 1'b1) ? 10'b0001000000: 10'b00000000; // a^6
    assign c6 = (r6 == 1'b1) ? 10'b0000001000: 10'b00000000; // a^3
    assign c7 = (r7 == 1'b1) ? 10'b0000000001: 10'b00000000; // a^0

    // adder
    gf_10_add u_gf_10_add_01 (
        .a(c0),
        .b(c1),
        .c(sum01)
    );
    gf_10_add u_gf_10_add_23 (
        .a(c2),
        .b(c3),
        .c(sum23)
    );
    gf_10_add u_gf_10_add_45 (
        .a(c4),
        .b(c5),
        .c(sum45)
    );
    gf_10_add u_gf_10_add_67 (
        .a(c6),
        .b(c7),
        .c(sum67)
    );
    gf_10_add u_gf_10_add_0123 (
        .a(sum01),
        .b(sum23),
        .c(sum0123)
    );
    gf_10_add u_gf_10_add_4567 (
        .a(sum45),
        .b(sum67),
        .c(sum4567)
    );
    gf_10_add u_gf_10_add_final (
        .a(sum0123),
        .b(sum4567),
        .c(sum_final)
    );

   // assign mul_input = (start) ? 10'b0000000000 : syndrome;
    gf_10_mul u_gf_10_mul_final_syndrome (
        .a(syndrome),
        .b(10'b0000011001), // a^24
        .c(syndrome_mul_a_24)
    );
    gf_10_add u_gf_10_add_final_syndrome (
        .a(sum_final),
        .b(syndrome_mul_a_24),
        .c(sum_final_add_syndrome)
    );

    // syndrome register
    always @(posedge clk ) begin
        //if(rst_n == 0) syndrome <= 10'b0;
        if(mode == 2'd2) begin
            if(start) syndrome <= sum_final;
            else syndrome <= sum_final_add_syndrome; 
        end
    end
    
    assign syndrome_out = syndrome;
endmodule
module gf_10_s5 (
    input wire clk,
    input wire rst_n,
    input wire [1:0] mode,

    input wire start, // start = 1, when the first r_i comes
    input wire r0,
    input wire r1,
    input wire r2, 
    input wire r3,
    input wire r4,
    input wire r5,
    input wire r6,
    input wire r7,

    output wire [9:0] syndrome_out
);
    wire [9:0] c0, c1, c2, c3, c4, c5, c6, c7, c8;

    wire [9:0] sum01, sum23, sum45, sum67;
    wire [9:0] sum0123, sum4567;
    wire [9:0] sum_final, sum_final_add_syndrome;

    wire [9:0] mul_input;
    wire [9:0] syndrome_mul_a_40;

    reg [9:0] syndrome, next_syndrome;

    // multiplier (simplified as mux)
    assign c0 = (r0 == 1'b1) ? 10'b0110100010: 10'b00000000; // a^35
    assign c1 = (r1 == 1'b1) ? 10'b1001001001: 10'b00000000; // a^30
    assign c2 = (r2 == 1'b1) ? 10'b0000110010: 10'b00000000; // a^25
    assign c3 = (r3 == 1'b1) ? 10'b0001000001: 10'b00000000; // a^20
    assign c4 = (r4 == 1'b1) ? 10'b0100100000: 10'b00000000; // a^15
    assign c5 = (r5 == 1'b1) ? 10'b0000001001: 10'b00000000; // a^10
    assign c6 = (r6 == 1'b1) ? 10'b0000100000: 10'b00000000; // a^5
    assign c7 = (r7 == 1'b1) ? 10'b0000000001: 10'b00000000; // a^0

    // adder
    gf_10_add u_gf_10_add_01 (
        .a(c0),
        .b(c1),
        .c(sum01)
    );
    gf_10_add u_gf_10_add_23 (
        .a(c2),
        .b(c3),
        .c(sum23)
    );
    gf_10_add u_gf_10_add_45 (
        .a(c4),
        .b(c5),
        .c(sum45)
    );
    gf_10_add u_gf_10_add_67 (
        .a(c6),
        .b(c7),
        .c(sum67)
    );
    gf_10_add u_gf_10_add_0123 (
        .a(sum01),
        .b(sum23),
        .c(sum0123)
    );
    gf_10_add u_gf_10_add_4567 (
        .a(sum45),
        .b(sum67),
        .c(sum4567)
    );
    gf_10_add u_gf_10_add_final (
        .a(sum0123),
        .b(sum4567),
        .c(sum_final)
    );

   // assign mul_input = (start) ? 10'b0000000000 : syndrome;
    gf_10_mul u_gf_10_mul_final_syndrome (
        .a(syndrome),
        .b(10'b0000100101), // a^40
        .c(syndrome_mul_a_40)
    );
    gf_10_add u_gf_10_add_final_syndrome (
        .a(sum_final),
        .b(syndrome_mul_a_40),
        .c(sum_final_add_syndrome)
    );

    // syndrome register
    always @(posedge clk ) begin
        //if(rst_n == 0) syndrome <= 10'b0;
        if(mode == 2'd2) begin
            if(start) syndrome <= sum_final;
            else syndrome <= sum_final_add_syndrome; 
        end
    end
    
    assign syndrome_out = syndrome;
endmodule
module gf_10_s7 (
    input wire clk,
    input wire rst_n,
    input wire [1:0] mode,

    input wire start, // start = 1, when the first r_i comes
    input wire r0,
    input wire r1,
    input wire r2, 
    input wire r3,
    input wire r4,
    input wire r5,
    input wire r6,
    input wire r7,

    output wire [9:0] syndrome_out
);
    wire [9:0] c0, c1, c2, c3, c4, c5, c6, c7, c8;

    wire [9:0] sum01, sum23, sum45, sum67;
    wire [9:0] sum0123, sum4567;
    wire [9:0] sum_final, sum_final_add_syndrome;

    wire [9:0] mul_input;
    wire [9:0] syndrome_mul_a_56;

    reg [9:0] syndrome, next_syndrome;

    // multiplier (simplified as mux)
    assign c0 = (r0 == 1'b1) ? 10'b1010000010: 10'b00000000; // a^49
    assign c1 = (r1 == 1'b1) ? 10'b0010010100: 10'b00000000; // a^42
    assign c2 = (r2 == 1'b1) ? 10'b0110100010: 10'b00000000; // a^35
    assign c3 = (r3 == 1'b1) ? 10'b0110010000: 10'b00000000; // a^28
    assign c4 = (r4 == 1'b1) ? 10'b0010000010: 10'b00000000; // a^21
    assign c5 = (r5 == 1'b1) ? 10'b0010010000: 10'b00000000; // a^14
    assign c6 = (r6 == 1'b1) ? 10'b0010000000: 10'b00000000; // a^7
    assign c7 = (r7 == 1'b1) ? 10'b0000000001: 10'b00000000; // a^0

    // adder
    gf_10_add u_gf_10_add_01 (
        .a(c0),
        .b(c1),
        .c(sum01)
    );
    gf_10_add u_gf_10_add_23 (
        .a(c2),
        .b(c3),
        .c(sum23)
    );
    gf_10_add u_gf_10_add_45 (
        .a(c4),
        .b(c5),
        .c(sum45)
    );
    gf_10_add u_gf_10_add_67 (
        .a(c6),
        .b(c7),
        .c(sum67)
    );
    gf_10_add u_gf_10_add_0123 (
        .a(sum01),
        .b(sum23),
        .c(sum0123)
    );
    gf_10_add u_gf_10_add_4567 (
        .a(sum45),
        .b(sum67),
        .c(sum4567)
    );
    gf_10_add u_gf_10_add_final (
        .a(sum0123),
        .b(sum4567),
        .c(sum_final)
    );

    //assign mul_input = (start) ? 10'b0000000000 : syndrome;
    gf_10_mul u_gf_10_mul_final_syndrome (
        .a(syndrome),
        .b(10'b1111010000), // a^56
        .c(syndrome_mul_a_56)
    );
    gf_10_add u_gf_10_add_final_syndrome (
        .a(sum_final),
        .b(syndrome_mul_a_56),
        .c(sum_final_add_syndrome)
    );

    // syndrome register
    always @(posedge clk ) begin
       // if(rst_n == 0) syndrome <= 10'b0;
       if(mode == 2'd2) begin
            if(start) syndrome <= sum_final;
            else syndrome <= sum_final_add_syndrome; 
        end
    end
    
    assign syndrome_out = syndrome;
endmodule

module sort8_idx_pipe #(
    parameter WIDTH = 8
)(
    input  wire                 clk,
    input  wire                 rst_n,

    input  wire [WIDTH-1:0]     in0, in1, in2, in3, in4, in5, in6, in7,

    // output reg  [WIDTH-1:0]     out0, out1, out2, out3, out4, out5, out6, out7,
    // output reg  [2:0]           idx0, idx1, idx2, idx3, idx4, idx5, idx6, idx7

    output reg [WIDTH-1:0]   min1, min2,
    output reg [2:0]        min1_idx, min2_idx
);

    // =========================================================
    // Compare & Swap
    // =========================================================
    function [2*(WIDTH+3)-1:0] cmp_swap; 
        input [WIDTH-1:0] va, vb;
        input [2:0] ia, ib;
        begin
            if (va < vb)
                cmp_swap = {va, ia, vb, ib};
            else
                cmp_swap = {vb, ib, va, ia};
        end
    endfunction



    // =========================================================
    // Stage 0 register
    // =========================================================
    reg [WIDTH-1:0] s0_v [0:7];
    reg [2:0]       s0_i [0:7];

    always @(posedge clk) begin
        if (rst_n==0) begin
            integer k;
            for (k=0;k<8;k=k+1) begin
                s0_v[k] <= 0;
                s0_i[k] <= 0;
            end
        end else begin
            s0_v[0]<=in0; s0_i[0]<=0;
            s0_v[1]<=in1; s0_i[1]<=1;
            s0_v[2]<=in2; s0_i[2]<=2;
            s0_v[3]<=in3; s0_i[3]<=3;
            s0_v[4]<=in4; s0_i[4]<=4;
            s0_v[5]<=in5; s0_i[5]<=5;
            s0_v[6]<=in6; s0_i[6]<=6;
            s0_v[7]<=in7; s0_i[7]<=7;
        end
    end

    // =========================================================
    // Stage 1
    // =========================================================
    reg [WIDTH-1:0] s1_v [0:7];
    reg [2:0]       s1_i [0:7];

    always @(posedge clk) begin
        {s1_v[0], s1_i[0], s1_v[2], s1_i[2]} <= cmp_swap(s0_v[0], s0_v[2], s0_i[0], s0_i[2]);
        {s1_v[1], s1_i[1], s1_v[3], s1_i[3]} <= cmp_swap(s0_v[1], s0_v[3], s0_i[1], s0_i[3]);
        {s1_v[4], s1_i[4], s1_v[6], s1_i[6]} <= cmp_swap(s0_v[4], s0_v[6], s0_i[4], s0_i[6]);
        {s1_v[5], s1_i[5], s1_v[7], s1_i[7]} <= cmp_swap(s0_v[5], s0_v[7], s0_i[5], s0_i[7]);
    end

    // =========================================================
    // Stage 2
    // =========================================================
    reg [WIDTH-1:0] s2_v [0:7];
    reg [2:0]       s2_i [0:7];

    always @(posedge clk) begin
        {s2_v[0], s2_i[0], s2_v[4], s2_i[4]} <= cmp_swap(s1_v[0], s1_v[4], s1_i[0], s1_i[4]);
        {s2_v[1], s2_i[1], s2_v[5], s2_i[5]} <= cmp_swap(s1_v[1], s1_v[5], s1_i[1], s1_i[5]);
        {s2_v[2], s2_i[2], s2_v[6], s2_i[6]} <= cmp_swap(s1_v[2], s1_v[6], s1_i[2], s1_i[6]);
        {s2_v[3], s2_i[3], s2_v[7], s2_i[7]} <= cmp_swap(s1_v[3], s1_v[7], s1_i[3], s1_i[7]);
    end

    // =========================================================
    // Stage 3
    // =========================================================
    reg [WIDTH-1:0] s3_v [0:7];
    reg [2:0]       s3_i [0:7];

    always @(posedge clk) begin
        {s3_v[0], s3_i[0], s3_v[1], s3_i[1]} <= cmp_swap(s2_v[0], s2_v[1], s2_i[0], s2_i[1]);
        {s3_v[2], s3_i[2], s3_v[3], s3_i[3]} <= cmp_swap(s2_v[2], s2_v[3], s2_i[2], s2_i[3]);
        {s3_v[4], s3_i[4], s3_v[5], s3_i[5]} <= cmp_swap(s2_v[4], s2_v[5], s2_i[4], s2_i[5]);
        {s3_v[6], s3_i[6], s3_v[7], s3_i[7]} <= cmp_swap(s2_v[6], s2_v[7], s2_i[6], s2_i[7]);
    end

    // =========================================================
    // Stage 4
    // =========================================================
    reg [WIDTH-1:0] s4_v [0:7];
    reg [2:0]       s4_i [0:7];

    always @(posedge clk) begin
        {s4_v[2], s4_i[2], s4_v[4], s4_i[4]} <= cmp_swap(s3_v[2], s3_v[4], s3_i[2], s3_i[4]);
        {s4_v[3], s4_i[3], s4_v[5], s4_i[5]} <= cmp_swap(s3_v[3], s3_v[5], s3_i[3], s3_i[5]);

        {s4_v[0], s4_i[0]} <= {s3_v[0], s3_i[0]};
        {s4_v[1], s4_i[1]} <= {s3_v[1], s3_i[1]};
        {s4_v[6], s4_i[6]} <= {s3_v[6], s3_i[6]};
        {s4_v[7], s4_i[7]} <= {s3_v[7], s3_i[7]};
    end

    // =========================================================
    // Stage 5
    // =========================================================
    reg [WIDTH-1:0] s5_v [0:7];
    reg [2:0]       s5_i [0:7];

    always @(posedge clk) begin
        {s5_v[1], s5_i[1], s5_v[4], s5_i[4]} <= cmp_swap(s4_v[1], s4_v[4], s4_i[1], s4_i[4]);
        {s5_v[3], s5_i[3], s5_v[6], s5_i[6]} <= cmp_swap(s4_v[3], s4_v[6], s4_i[3], s4_i[6]);

        {s5_v[0], s5_i[0]} <= {s4_v[0], s4_i[0]};
        {s5_v[2], s5_i[2]} <= {s4_v[2], s4_i[2]};
        {s5_v[5], s5_i[5]} <= {s4_v[5], s4_i[5]};
        {s5_v[7], s5_i[7]} <= {s4_v[7], s4_i[7]};
    end

    // =========================================================
    // Stage 6
    // =========================================================
    reg [WIDTH-1:0] s6_v [0:7];
    reg [2:0]       s6_i [0:7];

    always @(posedge clk) begin
        {s6_v[1], s6_i[1], s6_v[2], s6_i[2]} <= cmp_swap(s5_v[1], s5_v[2], s5_i[1], s5_i[2]);
        {s6_v[3], s6_i[3], s6_v[4], s6_i[4]} <= cmp_swap(s5_v[3], s5_v[4], s5_i[3], s5_i[4]);
        {s6_v[5], s6_i[5], s6_v[6], s6_i[6]} <= cmp_swap(s5_v[5], s5_v[6], s5_i[5], s5_i[6]);

        {s6_v[0], s6_i[0]} <= {s5_v[0], s5_i[0]};
        {s6_v[7], s6_i[7]} <= {s5_v[7], s5_i[7]};
    end

    // =========================================================
    // Stage 7 – Final output register
    // =========================================================
    always @(posedge clk) begin
        // {out0, idx0, out1, idx1} <= {s6_v[0], s6_i[0], s6_v[1], s6_i[1]};
        // {out2, idx2, out3, idx3} <= {s6_v[2], s6_i[2], s6_v[3], s6_i[3]};
        // {out4, idx4, out5, idx5} <= {s6_v[4], s6_i[4], s6_v[5], s6_i[5]};
        // {out6, idx6, out7, idx7} <= {s6_v[6], s6_i[6], s6_v[7], s6_i[7]};
        {min1, min1_idx, min2, min2_idx} <= {s6_v[0], s6_i[0], s6_v[1], s6_i[1]};
    end

endmodule


module syndrome (
    input wire clk,
    input wire rst_n,
    
    input wire [1:0] mode,
    input wire start,
    //input wire r0,
    //input wire r1,
    //input wire r2,
    //input wire r3,
    //input wire r4,
    //input wire r5,
    //input wire r6,
    //input wire r7,
    input wire [7:0] LLR0,
    input wire [7:0] LLR1,
    input wire [7:0] LLR2,
    input wire [7:0] LLR3,
    input wire [7:0] LLR4,
    input wire [7:0] LLR5,
    input wire [7:0] LLR6,
    input wire [7:0] LLR7,

    output wire valid,
    output wire [9:0] S1,
    output wire [9:0] S2,
    output wire [9:0] S3,
    output wire [9:0] S4,
    output wire [9:0] S5,
    output wire [9:0] S6,
    output wire [9:0] S7,
    output wire [9:0] S8,

    output wire [9:0] S1_flip_p1,
    output wire [9:0] S2_flip_p1,
    output wire [9:0] S3_flip_p1,
    output wire [9:0] S4_flip_p1,
    output wire [9:0] S5_flip_p1,
    output wire [9:0] S6_flip_p1,
    output wire [9:0] S7_flip_p1,
    output wire [9:0] S8_flip_p1,

    output wire [9:0] S1_flip_p2,
    output wire [9:0] S2_flip_p2,
    output wire [9:0] S3_flip_p2,
    output wire [9:0] S4_flip_p2,
    output wire [9:0] S5_flip_p2,
    output wire [9:0] S6_flip_p2,
    output wire [9:0] S7_flip_p2,
    output wire [9:0] S8_flip_p2,

    output wire [9:0] S1_flip_p3,
    output wire [9:0] S2_flip_p3,
    output wire [9:0] S3_flip_p3,
    output wire [9:0] S4_flip_p3,
    output wire [9:0] S5_flip_p3,
    output wire [9:0] S6_flip_p3,
    output wire [9:0] S7_flip_p3,
    output wire [9:0] S8_flip_p3,


    output wire [9:0] min_idx_1,
    output wire [9:0] min_idx_2
);
    // input registers
    reg start_r;
    reg [7:0] LLR0_r, LLR1_r, LLR2_r, LLR3_r, LLR4_r, LLR5_r, LLR6_r, LLR7_r;
    // reg r0_r, r1_r, r2_r, r3_r, r4_r, r5_r, r6_r, r7_r;
    wire r0, r1, r2, r3, r4, r5, r6, r7;

    // FSM
    localparam IDLE = 2'd0;
    localparam CAL = 2'd1;
    localparam DONE = 2'd2;
    reg [1:0] state, next_state;

    // counter
    reg [7:0] cnt, next_cnt;

    // input registers
    always @(posedge clk ) begin
        //if(rst_n == 0) begin
        //    start_r <= 1'b0;
        //    // r0_r <= 1'b0; r1_r <= 1'b0; r2_r <= 1'b0; r3_r <= 1'b0;
        //    // r4_r <= 1'b0; r5_r <= 1'b0; r6_r <= 1'b0; r7_r <= 1'b0;
        //    LLR0_r <= 8'd0; LLR1_r <= 8'd0; LLR2_r <= 8'd0; LLR3_r <= 8'd0;
        //    LLR4_r <= 8'd0; LLR5_r <= 8'd0; LLR6_r <= 8'd0; LLR7_r <= 8'd0;
        //end
        //else begin
            start_r <= start;
            // r0_r <= LLR0[7]; r1_r <= LLR1[7]; r2_r <= LLR2[7]; r3_r <= LLR3[7];
            // r4_r <= LLR4[7]; r5_r <= LLR5[7]; r6_r <= LLR6[7]; r7_r <= LLR7[7];
            LLR0_r <= LLR0; LLR1_r <= LLR1; LLR2_r <= LLR2; LLR3_r <= LLR3;
            LLR4_r <= LLR4; LLR5_r <= LLR5; LLR6_r <= LLR6; LLR7_r <= LLR7;
        //end
    end
    assign r0 = LLR0_r[7];
    assign r1 = LLR1_r[7];
    assign r2 = LLR2_r[7];
    assign r3 = LLR3_r[7];
    assign r4 = LLR4_r[7];
    assign r5 = LLR5_r[7];
    assign r6 = LLR6_r[7];
    assign r7 = LLR7_r[7];


    // FSM
    always @(posedge clk ) begin
        if(rst_n == 0) state <= IDLE;
        else state <= next_state;
    end
    always @(*) begin
        next_state = state;
        case (state)
            IDLE: next_state = (start_r) ? CAL : IDLE;
            CAL: begin
                // if(mode == 2'd0) next_state = (cnt == 7'd7) ? DONE : CAL;
                // else if(mode == 2'd1) next_state = (cnt == 7'd31) ? DONE : CAL;
                // else next_state = (cnt == 7'd127) ? DONE : CAL;

                // add 8 cycles for pipeline sort
                if(mode == 2'd0) next_state = (cnt == 8'd15) ? DONE : CAL;
                else if(mode == 2'd1) next_state = (cnt == 8'd39) ? DONE : CAL;
                else next_state = (cnt == 8'd135) ? DONE : CAL;
            end
            DONE: next_state = IDLE;
        endcase
    end

    // counter
    always @(posedge clk ) begin
        //if(rst_n == 0) cnt <= 8'd0;
        //else cnt <= next_cnt;
        cnt <= next_cnt;
    end
    always @(*) begin
        next_cnt = cnt;
        case (state)
            IDLE: next_cnt = (start_r) ? 8'd1 : 8'd0;
            CAL: next_cnt = cnt + 8'd1;
            DONE: next_cnt = 8'd0; 
        endcase
    end

    // sorting
    // wire [7:0] sorted_LLR0, sorted_LLR1, sorted_LLR2, sorted_LLR3;
    // wire [7:0] sorted_LLR4, sorted_LLR5, sorted_LLR6, sorted_LLR7;
    // wire [2:0] sorted_idx0, sorted_idx1, sorted_idx2, sorted_idx3;
    // wire [2:0] sorted_idx4, sorted_idx5, sorted_idx6, sorted_idx7;
    wire [7:0] min1, min2;
    wire [2:0] min1_idx, min2_idx;
    wire [7:0] sorting_input_0, sorting_input_1, sorting_input_2, sorting_input_3;
    wire [7:0] sorting_input_4, sorting_input_5, sorting_input_6, sorting_input_7;
    assign sorting_input_0 = (cnt == 0) ? 8'b1111_1111 : (LLR0_r[7] == 1'b1) ? -LLR0_r : LLR0_r;
    assign sorting_input_1 = (LLR1_r[7] == 1'b1) ? -LLR1_r : LLR1_r;
    assign sorting_input_2 = (LLR2_r[7] == 1'b1) ? -LLR2_r : LLR2_r;
    assign sorting_input_3 = (LLR3_r[7] == 1'b1) ? -LLR3_r : LLR3_r;
    assign sorting_input_4 = (LLR4_r[7] == 1'b1) ? -LLR4_r : LLR4_r;
    assign sorting_input_5 = (LLR5_r[7] == 1'b1) ? -LLR5_r : LLR5_r;
    assign sorting_input_6 = (LLR6_r[7] == 1'b1) ? -LLR6_r : LLR6_r;
    assign sorting_input_7 = (LLR7_r[7] == 1'b1) ? -LLR7_r : LLR7_r;

    sort8_idx_pipe #(
        .WIDTH(8)
    ) u_sort8_idx_pipe (
        .clk(clk),
        .rst_n(rst_n),
        .in0(sorting_input_0),
        .in1(sorting_input_1),
        .in2(sorting_input_2),
        .in3(sorting_input_3),
        .in4(sorting_input_4),
        .in5(sorting_input_5),
        .in6(sorting_input_6),
        .in7(sorting_input_7),
        .min1(min1),
        .min2(min2),
        .min1_idx(min1_idx),
        .min2_idx(min2_idx)
    );

    // syndrome calculation
    wire [5:0] gf_6_S1_out, gf_6_S2_out, gf_6_S3_out, gf_6_S4_out;
    wire [7:0] gf_8_S1_out, gf_8_S2_out, gf_8_S3_out, gf_8_S4_out;
    wire [9:0] gf_10_S1_out, gf_10_S2_out, gf_10_S3_out, gf_10_S4_out;
    wire [9:0] gf_10_S5_out, gf_10_S6_out, gf_10_S7_out, gf_10_S8_out;

    // syndrome registers
    // 因為syndrome計算需要多個clock cycle，所以用register暫存結果
    reg [5:0] gf_6_S1_out_r, gf_6_S2_out_r, gf_6_S3_out_r, gf_6_S4_out_r;
    reg [7:0] gf_8_S1_out_r, gf_8_S2_out_r, gf_8_S3_out_r, gf_8_S4_out_r;
    reg [9:0] gf_10_S1_out_r, gf_10_S2_out_r, gf_10_S3_out_r, gf_10_S4_out_r;
    reg [9:0] gf_10_S5_out_r, gf_10_S6_out_r, gf_10_S7_out_r, gf_10_S8_out_r;

    always @(posedge clk ) begin
        //if(rst_n == 0) begin
        //    gf_6_S1_out_r <= 6'd0; gf_6_S2_out_r <= 6'd0; gf_6_S3_out_r <= 6'd0; gf_6_S4_out_r <= 6'd0;
        //    gf_8_S1_out_r <= 8'd0; gf_8_S2_out_r <= 8'd0; gf_8_S3_out_r <= 8'd0; gf_8_S4_out_r <= 8'd0;
        //    gf_10_S1_out_r <= 10'd0; gf_10_S2_out_r <= 10'd0; gf_10_S3_out_r <= 10'd0; gf_10_S4_out_r <= 10'd0;
        //    gf_10_S5_out_r <= 10'd0; gf_10_S6_out_r <= 10'd0; gf_10_S7_out_r <= 10'd0; gf_10_S8_out_r <= 10'd0;
        //end
        //else begin
            if(mode == 2'd0 && state == CAL && cnt == 8'd8) begin
                gf_6_S1_out_r <= gf_6_S1_out; gf_6_S2_out_r <= gf_6_S2_out; gf_6_S3_out_r <= gf_6_S3_out; gf_6_S4_out_r <= gf_6_S4_out;
            end
            else if(mode == 2'd1 && state == CAL && cnt == 8'd32) begin
                gf_8_S1_out_r <= gf_8_S1_out; gf_8_S2_out_r <= gf_8_S2_out; gf_8_S3_out_r <= gf_8_S3_out; gf_8_S4_out_r <= gf_8_S4_out;

            end
            else if(mode == 2'd2 && state == CAL && cnt == 8'd128) begin
                gf_10_S1_out_r <= gf_10_S1_out; gf_10_S2_out_r <= gf_10_S2_out; gf_10_S3_out_r <= gf_10_S3_out; gf_10_S4_out_r <= gf_10_S4_out;
                gf_10_S5_out_r <= gf_10_S5_out; gf_10_S6_out_r <= gf_10_S6_out; gf_10_S7_out_r <= gf_10_S7_out; gf_10_S8_out_r <= gf_10_S8_out;
            end
            else if(state == IDLE) begin
                gf_6_S1_out_r <= 6'd0; gf_6_S2_out_r <= 6'd0; gf_6_S3_out_r <= 6'd0; gf_6_S4_out_r <= 6'd0;
                gf_8_S1_out_r <= 8'd0; gf_8_S2_out_r <= 8'd0; gf_8_S3_out_r <= 8'd0; gf_8_S4_out_r <= 8'd0;
                gf_10_S1_out_r <= 10'd0; gf_10_S2_out_r <= 10'd0; gf_10_S3_out_r <= 10'd0; gf_10_S4_out_r <= 10'd0;
                gf_10_S5_out_r <= 10'd0; gf_10_S6_out_r <= 10'd0; gf_10_S7_out_r <= 10'd0; gf_10_S8_out_r <= 10'd0;
            end
        //end
    end

    reg [7:0] current_min1, next_current_min1;
    reg [7:0] current_min2, next_current_min2;
    reg [9:0] current_min1_idx, next_current_min1_idx;
    reg [9:0] current_min2_idx, next_current_min2_idx;

    // GF(2^6)
    reg [5:0] gf_6_S1_p0, next_gf_6_S1_p0;
    reg [5:0] gf_6_S1_p1, next_gf_6_S1_p1;
    reg [5:0] gf_6_S3_p0, next_gf_6_S3_p0;
    reg [5:0] gf_6_S3_p1, next_gf_6_S3_p1;
    wire [5:0] gf_6_S1_p0_shift, gf_6_S1_p1_shift;
    wire [5:0] gf_6_S3_p0_shift, gf_6_S3_p1_shift;

    //2^p syndrome
    wire [5:0] gf_6_S1_orignal = gf_6_S1_out_r;
    wire [5:0] gf_6_S1_flip_p1 = gf_6_S1_out_r ^ gf_6_S1_p0;
    wire [5:0] gf_6_S1_flip_p2 = gf_6_S1_out_r ^ gf_6_S1_p1;
    wire [5:0] gf_6_S1_flip_p3 = gf_6_S1_out_r ^ gf_6_S1_p0 ^ gf_6_S1_p1;

    wire [5:0] gf_6_S2_orignal = gf_6_S2_out_r;
    wire [5:0] gf_6_S2_flip_p1;
    wire [5:0] gf_6_S2_flip_p2;
    wire [5:0] gf_6_S2_flip_p3;

    wire [5:0] gf_6_S3_orignal = gf_6_S3_out_r;
    wire [5:0] gf_6_S3_flip_p1 = gf_6_S3_out_r ^ gf_6_S3_p0;
    wire [5:0] gf_6_S3_flip_p2 = gf_6_S3_out_r ^ gf_6_S3_p1;
    wire [5:0] gf_6_S3_flip_p3 = gf_6_S3_out_r ^ gf_6_S3_p0 ^ gf_6_S3_p1;

    wire [5:0] gf_6_S4_orignal = gf_6_S4_out_r;
    wire [5:0] gf_6_S4_flip_p1;
    wire [5:0] gf_6_S4_flip_p2;
    wire [5:0] gf_6_S4_flip_p3;

    gf_6_mul u_gf_6_s2_p1 (.a(gf_6_S1_flip_p1), .b(gf_6_S1_flip_p1), .c(gf_6_S2_flip_p1));
    gf_6_mul u_gf_6_s2_p2 (.a(gf_6_S1_flip_p2), .b(gf_6_S1_flip_p2), .c(gf_6_S2_flip_p2));
    gf_6_mul u_gf_6_s2_p3 (.a(gf_6_S1_flip_p3), .b(gf_6_S1_flip_p3), .c(gf_6_S2_flip_p3));

    gf_6_mul u_gf_6_s4_p1 (.a(gf_6_S2_flip_p1), .b(gf_6_S2_flip_p1), .c(gf_6_S4_flip_p1));
    gf_6_mul u_gf_6_s4_p2 (.a(gf_6_S2_flip_p2), .b(gf_6_S2_flip_p2), .c(gf_6_S4_flip_p2));
    gf_6_mul u_gf_6_s4_p3 (.a(gf_6_S2_flip_p3), .b(gf_6_S2_flip_p3), .c(gf_6_S4_flip_p3));

    gf_6_mul u_shift_gf_6_s1_p0 (.a(gf_6_S1_p0), .b(6'b001100), .c(gf_6_S1_p0_shift));     //b=a^8
    gf_6_mul u_shift_gf_6_s3_p0 (.a(gf_6_S3_p0), .b(6'b010001), .c(gf_6_S3_p0_shift));     //b=a^24
    gf_6_mul u_shift_gf_6_s1_p1 (.a(gf_6_S1_p1), .b(6'b001100), .c(gf_6_S1_p1_shift));     //b=a^8
    gf_6_mul u_shift_gf_6_s3_p1 (.a(gf_6_S3_p1), .b(6'b010001), .c(gf_6_S3_p1_shift));     //b=a^24


    // GF(2^8)
    reg [7:0] gf_8_S1_p0, next_gf_8_S1_p0;
    reg [7:0] gf_8_S1_p1, next_gf_8_S1_p1;
    reg [7:0] gf_8_S3_p0, next_gf_8_S3_p0;
    reg [7:0] gf_8_S3_p1, next_gf_8_S3_p1;
    wire [7:0] gf_8_S1_p0_shift, gf_8_S1_p1_shift;
    wire [7:0] gf_8_S3_p0_shift, gf_8_S3_p1_shift;

    //2^p syndrome
    wire [7:0] gf_8_S1_orignal = gf_8_S1_out_r;
    wire [7:0] gf_8_S1_flip_p1 = gf_8_S1_out_r ^ gf_8_S1_p0;
    wire [7:0] gf_8_S1_flip_p2 = gf_8_S1_out_r ^ gf_8_S1_p1;
    wire [7:0] gf_8_S1_flip_p3 = gf_8_S1_out_r ^ gf_8_S1_p0 ^ gf_8_S1_p1;

    wire [7:0] gf_8_S2_orignal = gf_8_S2_out_r;
    wire [7:0] gf_8_S2_flip_p1;
    wire [7:0] gf_8_S2_flip_p2;
    wire [7:0] gf_8_S2_flip_p3;

    wire [7:0] gf_8_S3_orignal = gf_8_S3_out_r;
    wire [7:0] gf_8_S3_flip_p1 = gf_8_S3_out_r ^ gf_8_S3_p0;
    wire [7:0] gf_8_S3_flip_p2 = gf_8_S3_out_r ^ gf_8_S3_p1;
    wire [7:0] gf_8_S3_flip_p3 = gf_8_S3_out_r ^ gf_8_S3_p0 ^ gf_8_S3_p1;

    wire [7:0] gf_8_S4_orignal = gf_8_S4_out_r;
    wire [7:0] gf_8_S4_flip_p1;
    wire [7:0] gf_8_S4_flip_p2;
    wire [7:0] gf_8_S4_flip_p3;


    gf_8_mul u_gf_8_s2_p1 (.a(gf_8_S1_flip_p1), .b(gf_8_S1_flip_p1), .c(gf_8_S2_flip_p1));
    gf_8_mul u_gf_8_s2_p2 (.a(gf_8_S1_flip_p2), .b(gf_8_S1_flip_p2), .c(gf_8_S2_flip_p2));
    gf_8_mul u_gf_8_s2_p3 (.a(gf_8_S1_flip_p3), .b(gf_8_S1_flip_p3), .c(gf_8_S2_flip_p3));

    gf_8_mul u_gf_8_s4_p1 (.a(gf_8_S2_flip_p1), .b(gf_8_S2_flip_p1), .c(gf_8_S4_flip_p1));
    gf_8_mul u_gf_8_s4_p2 (.a(gf_8_S2_flip_p2), .b(gf_8_S2_flip_p2), .c(gf_8_S4_flip_p2));
    gf_8_mul u_gf_8_s4_p3 (.a(gf_8_S2_flip_p3), .b(gf_8_S2_flip_p3), .c(gf_8_S4_flip_p3));

// 
    gf_8_mul u_shift_gf_8_s1_p0 (.a(gf_8_S1_p0), .b(8'b00011101), .c(gf_8_S1_p0_shift));     //b=a^8
    gf_8_mul u_shift_gf_8_s3_p0 (.a(gf_8_S3_p0), .b(8'b10001111), .c(gf_8_S3_p0_shift));     //b=a^24
    gf_8_mul u_shift_gf_8_s1_p1 (.a(gf_8_S1_p1), .b(8'b00011101), .c(gf_8_S1_p1_shift));     //b=a^8
    gf_8_mul u_shift_gf_8_s3_p1 (.a(gf_8_S3_p1), .b(8'b10001111), .c(gf_8_S3_p1_shift));     //b=a^24



    // GF(2^10)
    reg [9:0] gf_10_S1_p0, next_gf_10_S1_p0;
    reg [9:0] gf_10_S1_p1, next_gf_10_S1_p1;

    reg [9:0] gf_10_S3_p0, next_gf_10_S3_p0;
    reg [9:0] gf_10_S3_p1, next_gf_10_S3_p1;

    reg [9:0] gf_10_S5_p0, next_gf_10_S5_p0;
    reg [9:0] gf_10_S5_p1, next_gf_10_S5_p1;

    reg [9:0] gf_10_S7_p0, next_gf_10_S7_p0;
    reg [9:0] gf_10_S7_p1, next_gf_10_S7_p1;

    wire [9:0] gf_10_S1_p0_shift, gf_10_S1_p1_shift;
    wire [9:0] gf_10_S3_p0_shift, gf_10_S3_p1_shift;
    wire [9:0] gf_10_S5_p0_shift, gf_10_S5_p1_shift;
    wire [9:0] gf_10_S7_p0_shift, gf_10_S7_p1_shift;

    //2^p syndrome
    wire [9:0] gf_10_S1_orignal = gf_10_S1_out_r;
    wire [9:0] gf_10_S1_flip_p1 = gf_10_S1_out_r ^ gf_10_S1_p0;
    wire [9:0] gf_10_S1_flip_p2 = gf_10_S1_out_r ^ gf_10_S1_p1;
    wire [9:0] gf_10_S1_flip_p3 = gf_10_S1_out_r ^ gf_10_S1_p0 ^ gf_10_S1_p1;

    wire [9:0] gf_10_S2_orignal = gf_10_S2_out_r;
    wire [9:0] gf_10_S2_flip_p1;
    wire [9:0] gf_10_S2_flip_p2;
    wire [9:0] gf_10_S2_flip_p3;

    wire [9:0] gf_10_S3_orignal = gf_10_S3_out_r;
    wire [9:0] gf_10_S3_flip_p1 = gf_10_S3_out_r ^ gf_10_S3_p0;
    wire [9:0] gf_10_S3_flip_p2 = gf_10_S3_out_r ^ gf_10_S3_p1;
    wire [9:0] gf_10_S3_flip_p3 = gf_10_S3_out_r ^ gf_10_S3_p0 ^ gf_10_S3_p1;

    wire [9:0] gf_10_S4_orignal = gf_10_S4_out_r;
    wire [9:0] gf_10_S4_flip_p1;
    wire [9:0] gf_10_S4_flip_p2;
    wire [9:0] gf_10_S4_flip_p3;

    wire [9:0] gf_10_S5_orignal = gf_10_S5_out_r;
    wire [9:0] gf_10_S5_flip_p1 = gf_10_S5_out_r ^ gf_10_S5_p0;
    wire [9:0] gf_10_S5_flip_p2 = gf_10_S5_out_r ^ gf_10_S5_p1;
    wire [9:0] gf_10_S5_flip_p3 = gf_10_S5_out_r ^ gf_10_S5_p0 ^ gf_10_S5_p1;

    wire [9:0] gf_10_S6_orignal = gf_10_S6_out_r;
    wire [9:0] gf_10_S6_flip_p1;
    wire [9:0] gf_10_S6_flip_p2;
    wire [9:0] gf_10_S6_flip_p3;

    wire [9:0] gf_10_S7_orignal = gf_10_S7_out_r;
    wire [9:0] gf_10_S7_flip_p1 = gf_10_S7_out_r ^ gf_10_S7_p0;
    wire [9:0] gf_10_S7_flip_p2 = gf_10_S7_out_r ^ gf_10_S7_p1;
    wire [9:0] gf_10_S7_flip_p3 = gf_10_S7_out_r ^ gf_10_S7_p0 ^ gf_10_S7_p1;

    wire [9:0] gf_10_S8_orignal = gf_10_S8_out_r;
    wire [9:0] gf_10_S8_flip_p1;
    wire [9:0] gf_10_S8_flip_p2;
    wire [9:0] gf_10_S8_flip_p3;


    gf_10_mul u_gf_10_s2_p1 (.a(gf_10_S1_flip_p1), .b(gf_10_S1_flip_p1), .c(gf_10_S2_flip_p1));
    gf_10_mul u_gf_10_s2_p2 (.a(gf_10_S1_flip_p2), .b(gf_10_S1_flip_p2), .c(gf_10_S2_flip_p2));
    gf_10_mul u_gf_10_s2_p3 (.a(gf_10_S1_flip_p3), .b(gf_10_S1_flip_p3), .c(gf_10_S2_flip_p3));

    gf_10_mul u_gf_10_s4_p1 (.a(gf_10_S2_flip_p1), .b(gf_10_S2_flip_p1), .c(gf_10_S4_flip_p1));
    gf_10_mul u_gf_10_s4_p2 (.a(gf_10_S2_flip_p2), .b(gf_10_S2_flip_p2), .c(gf_10_S4_flip_p2));
    gf_10_mul u_gf_10_s4_p3 (.a(gf_10_S2_flip_p3), .b(gf_10_S2_flip_p3), .c(gf_10_S4_flip_p3));

    gf_10_mul u_gf_10_s6_p1 (.a(gf_10_S3_flip_p1), .b(gf_10_S3_flip_p1), .c(gf_10_S6_flip_p1));
    gf_10_mul u_gf_10_s6_p2 (.a(gf_10_S3_flip_p2), .b(gf_10_S3_flip_p2), .c(gf_10_S6_flip_p2));
    gf_10_mul u_gf_10_s6_p3 (.a(gf_10_S3_flip_p3), .b(gf_10_S3_flip_p3), .c(gf_10_S6_flip_p3));

    gf_10_mul u_gf_10_s8_p1 (.a(gf_10_S4_flip_p1), .b(gf_10_S4_flip_p1), .c(gf_10_S8_flip_p1));
    gf_10_mul u_gf_10_s8_p2 (.a(gf_10_S4_flip_p2), .b(gf_10_S4_flip_p2), .c(gf_10_S8_flip_p2));
    gf_10_mul u_gf_10_s8_p3 (.a(gf_10_S4_flip_p3), .b(gf_10_S4_flip_p3), .c(gf_10_S8_flip_p3));


// 
    gf_10_mul u_shift_gf_10_s1_p0 (.a(gf_10_S1_p0), .b(10'b0100000000), .c(gf_10_S1_p0_shift));     //b=a^8
    gf_10_mul u_shift_gf_10_s3_p0 (.a(gf_10_S3_p0), .b(10'b0000011001), .c(gf_10_S3_p0_shift));     //b=a^24
    gf_10_mul u_shift_gf_10_s5_p0 (.a(gf_10_S5_p0), .b(10'b0000100101), .c(gf_10_S5_p0_shift));     //b=a^40
    gf_10_mul u_shift_gf_10_s7_p0 (.a(gf_10_S7_p0), .b(10'b1111010000), .c(gf_10_S7_p0_shift));     //b=a^56

    gf_10_mul u_shift_gf_10_s1_p1 (.a(gf_10_S1_p1), .b(10'b0100000000), .c(gf_10_S1_p1_shift));     //b=a^8
    gf_10_mul u_shift_gf_10_s3_p1 (.a(gf_10_S3_p1), .b(10'b0000011001), .c(gf_10_S3_p1_shift));     //b=a^24
    gf_10_mul u_shift_gf_10_s5_p1 (.a(gf_10_S5_p1), .b(10'b0000100101), .c(gf_10_S5_p1_shift));     //b=a^8
    gf_10_mul u_shift_gf_10_s7_p1 (.a(gf_10_S7_p1), .b(10'b1111010000), .c(gf_10_S7_p1_shift));     //b=a^24
    


    
    always @(posedge clk ) begin
        //if(rst_n == 0) begin
        //    current_min1 <= 8'd0;
        //    current_min2 <= 8'd0;
        //    current_min1_idx <= 10'd0;
        //    current_min2_idx <= 10'd0;
        //    gf_6_S1_p0 <= 6'd0; gf_6_S1_p1 <= 6'd0;
        //    gf_6_S3_p0 <= 6'd0; gf_6_S3_p1 <= 6'd0;
        //    gf_8_S1_p0 <= 8'd0; gf_8_S1_p1 <= 8'd0;
        //    gf_8_S3_p0 <= 8'd0; gf_8_S3_p1 <= 8'd0;
        //    gf_10_S1_p0 <= 10'd0; gf_10_S1_p1 <= 10'd0;
        //    gf_10_S3_p0 <= 10'd0; gf_10_S3_p1 <= 10'd0;
        //    gf_10_S5_p0 <= 10'd0; gf_10_S5_p1 <= 10'd0;
        //    gf_10_S7_p0 <= 10'd0; gf_10_S7_p1 <= 10'd0;
//
        //end
        //else begin
            current_min1 <= next_current_min1;
            current_min2 <= next_current_min2;
            current_min1_idx <= next_current_min1_idx;
            current_min2_idx <= next_current_min2_idx;
            gf_6_S1_p0 <= next_gf_6_S1_p0; gf_6_S1_p1 <= next_gf_6_S1_p1;
            gf_6_S3_p0 <= next_gf_6_S3_p0; gf_6_S3_p1 <= next_gf_6_S3_p1;
            gf_8_S1_p0 <= next_gf_8_S1_p0; gf_8_S1_p1 <= next_gf_8_S1_p1;
            gf_8_S3_p0 <= next_gf_8_S3_p0; gf_8_S3_p1 <= next_gf_8_S3_p1;
            gf_10_S1_p0 <= next_gf_10_S1_p0; gf_10_S1_p1 <= next_gf_10_S1_p1;
            gf_10_S3_p0 <= next_gf_10_S3_p0; gf_10_S3_p1 <= next_gf_10_S3_p1;
            gf_10_S5_p0 <= next_gf_10_S5_p0; gf_10_S5_p1 <= next_gf_10_S5_p1;
            gf_10_S7_p0 <= next_gf_10_S7_p0; gf_10_S7_p1 <= next_gf_10_S7_p1;
       // end
    end
    always @(*) begin
        next_current_min1 = current_min1;
        next_current_min2 = current_min2;
        next_current_min1_idx = current_min1_idx;
        next_current_min2_idx = current_min2_idx;
        next_gf_6_S1_p0 = gf_6_S1_p0; next_gf_6_S1_p1 = gf_6_S1_p1;
        next_gf_6_S3_p0 = gf_6_S3_p0; next_gf_6_S3_p1 = gf_6_S3_p1;
        next_gf_8_S1_p0 = gf_8_S1_p0; next_gf_8_S1_p1 = gf_8_S1_p1;
        next_gf_8_S3_p0 = gf_8_S3_p0; next_gf_8_S3_p1 = gf_8_S3_p1;
        next_gf_10_S1_p0 = gf_10_S1_p0; next_gf_10_S1_p1 = gf_10_S1_p1;
        next_gf_10_S3_p0 = gf_10_S3_p0; next_gf_10_S3_p1 = gf_10_S3_p1;
        next_gf_10_S5_p0 = gf_10_S5_p0; next_gf_10_S5_p1 = gf_10_S5_p1;
        next_gf_10_S7_p0 = gf_10_S7_p0; next_gf_10_S7_p1 = gf_10_S7_p1;
        case (state)
            IDLE: begin
                next_current_min1 = 8'b1111_1111;
                next_current_min2 = 8'b1111_1111;
                next_current_min1_idx = 10'd0;
                next_current_min2_idx = 10'd0;
                next_gf_6_S1_p0 = 6'd0; next_gf_6_S1_p1 = 6'd0;
                next_gf_6_S3_p0 = 6'd0; next_gf_6_S3_p1 = 6'd0;
                next_gf_8_S1_p0 = 8'd0; next_gf_8_S1_p1 = 8'd0;
                next_gf_8_S3_p0 = 8'd0; next_gf_8_S3_p1 = 8'd0;
                next_gf_10_S1_p0 = 10'd0; next_gf_10_S1_p1 = 10'd0;
                next_gf_10_S3_p0 = 10'd0; next_gf_10_S3_p1 = 10'd0;
                next_gf_10_S5_p0 = 10'd0; next_gf_10_S5_p1 = 10'd0;
                next_gf_10_S7_p0 = 10'd0; next_gf_10_S7_p1 = 10'd0;

            end
            CAL: begin
                case (mode)
                    2'd0: begin
                        if(cnt >= 8'd8) begin
                            if(min1 < current_min1) begin
                                next_current_min1 = min1;
                                next_current_min1_idx = ((15 - cnt) << 3) + (7 - min1_idx);

                                // reset to a^(idx)
                                // 因為原本的index是0~7，對應要乘上a^7~a^0
                                next_gf_6_S1_p0 = (7 - min1_idx == 3'd0) ? 6'b000001 :                     // a^0
                                                  (7 - min1_idx == 3'd1) ? 6'b000010 :                     // a^1
                                                  (7 - min1_idx == 3'd2) ? 6'b000100 :                     // a^2
                                                  (7 - min1_idx == 3'd3) ? 6'b001000 :                     // a^3
                                                  (7 - min1_idx == 3'd4) ? 6'b010000 :                     // a^4
                                                  (7 - min1_idx == 3'd5) ? 6'b100000 :                      // a^5
                                                  (7 - min1_idx == 3'd6) ? 6'b000011 :                    // a^6
                                                  (7 - min1_idx == 3'd7) ? 6'b000110 : 6'b000000;          // a^7

                                next_gf_6_S3_p0 = (7 - min1_idx == 3'd0) ? 6'b000001 :                     // a^0
                                                  (7 - min1_idx == 3'd1) ? 6'b001000 :                     // a^3
                                                  (7 - min1_idx == 3'd2) ? 6'b000011 :                     // a^6
                                                  (7 - min1_idx == 3'd3) ? 6'b011000 :                     // a^9
                                                  (7 - min1_idx == 3'd4) ? 6'b000101 :                     // a^12
                                                  (7 - min1_idx == 3'd5) ? 6'b101000 :                      // a^15
                                                  (7 - min1_idx == 3'd6) ? 6'b001111 :                    // a^18
                                                  (7 - min1_idx == 3'd7) ? 6'b111011 : 6'b000000;          // a^21

                                if(current_min1 < min2) begin
                                    next_current_min2 = current_min1;
                                    next_current_min2_idx = current_min1_idx;
                                    next_gf_6_S1_p1 = gf_6_S1_p0_shift;
                                    next_gf_6_S3_p1 = gf_6_S3_p0_shift;
                                end
                                else begin
                                    next_current_min2 = min2;
                                    next_current_min2_idx = ((15 - cnt) << 3) + (7 - min2_idx);
                                    next_gf_6_S1_p1 = (7 - min2_idx == 3'd0) ? 6'b000001 :                     // a^0
                                                      (7 - min2_idx == 3'd1) ? 6'b000010 :                     // a^1
                                                      (7 - min2_idx == 3'd2) ? 6'b000100 :                     // a^2
                                                      (7 - min2_idx == 3'd3) ? 6'b001000 :                     // a^3
                                                      (7 - min2_idx == 3'd4) ? 6'b010000 :                     // a^4
                                                      (7 - min2_idx == 3'd5) ? 6'b100000 :                      // a^5
                                                      (7 - min2_idx == 3'd6) ? 6'b000011 :                    // a^6
                                                      (7 - min2_idx == 3'd7) ? 6'b000110 : 6'b000000;          // a^7
                                    next_gf_6_S3_p1 = (7 - min2_idx == 3'd0) ? 6'b000001 :                     // a^0
                                                      (7 - min2_idx == 3'd1) ? 6'b001000 :                     // a^3
                                                      (7 - min2_idx == 3'd2) ? 6'b000011 :                     // a^6
                                                      (7 - min2_idx == 3'd3) ? 6'b011000 :                     // a^9
                                                      (7 - min2_idx == 3'd4) ? 6'b000101 :                     // a^12
                                                      (7 - min2_idx == 3'd5) ? 6'b101000 :                      // a^15
                                                      (7 - min2_idx == 3'd6) ? 6'b001111 :                    // a^18
                                                      (7 - min2_idx == 3'd7) ? 6'b111011 : 6'b000000;          // a^21
                                end
                            end
                            else begin
                                next_current_min1 = current_min1;
                                next_current_min1_idx = current_min1_idx;
                                next_gf_6_S1_p0 = gf_6_S1_p0_shift;
                                next_gf_6_S3_p0 = gf_6_S3_p0_shift;

                                if(min1 < current_min2) begin
                                    next_current_min2 = min1;
                                    next_current_min2_idx = ((15 - cnt) << 3) + (7 - min1_idx);
                                    next_gf_6_S1_p1 = (7 - min1_idx == 3'd0) ? 6'b000001 :                     // a^0
                                                      (7 - min1_idx == 3'd1) ? 6'b000010 :                     // a^1
                                                      (7 - min1_idx == 3'd2) ? 6'b000100 :                     // a^2
                                                      (7 - min1_idx == 3'd3) ? 6'b001000 :                     // a^3
                                                      (7 - min1_idx == 3'd4) ? 6'b010000 :                     // a^4
                                                      (7 - min1_idx == 3'd5) ? 6'b100000 :                      // a^5
                                                      (7 - min1_idx == 3'd6) ? 6'b000011 :                    // a^6
                                                      (7 - min1_idx == 3'd7) ? 6'b000110 : 6'b000000;          // a^7
                                    next_gf_6_S3_p1 = (7 - min1_idx == 3'd0) ? 6'b000001 :                     // a^0
                                                      (7 - min1_idx == 3'd1) ? 6'b001000 :                     // a^3
                                                      (7 - min1_idx == 3'd2) ? 6'b000011 :                     // a^6
                                                      (7 - min1_idx == 3'd3) ? 6'b011000 :                     // a^9
                                                      (7 - min1_idx == 3'd4) ? 6'b000101 :                     // a^12
                                                      (7 - min1_idx == 3'd5) ? 6'b101000 :                      // a^15
                                                      (7 - min1_idx == 3'd6) ? 6'b001111 :                    // a^18
                                                      (7 - min1_idx == 3'd7) ? 6'b111011 : 6'b000000;          // a^21

                                end
                                else begin
                                    next_current_min2 = current_min2;
                                    next_current_min2_idx = current_min2_idx;
                                    next_gf_6_S1_p1 = gf_6_S1_p1_shift;
                                    next_gf_6_S3_p1 = gf_6_S3_p1_shift;
                                end
                            end
                        end
                    end
                    2'd1: begin
                        if(cnt >= 8'd8) begin
                            if(min1 < current_min1) begin
                                next_current_min1 = min1;
                                next_current_min1_idx = ((39 - cnt) << 3) + (7 - min1_idx);

                                // reset to a^(idx)
                                // 因為原本的index是0~7，對應要乘上a^7~a^0
                                next_gf_8_S1_p0 = (7 - min1_idx == 3'd0) ? 8'b0000_0001 :                     // a^0
                                                  (7 - min1_idx == 3'd1) ? 8'b0000_0010 :                     // a^1
                                                  (7 - min1_idx == 3'd2) ? 8'b0000_0100 :                     // a^2
                                                  (7 - min1_idx == 3'd3) ? 8'b0000_1000 :                     // a^3
                                                  (7 - min1_idx == 3'd4) ? 8'b0001_0000 :                     // a^4
                                                  (7 - min1_idx == 3'd5) ? 8'b0010_0000 :                      // a^5
                                                  (7 - min1_idx == 3'd6) ? 8'b0100_0000 :                    // a^6
                                                  (7 - min1_idx == 3'd7) ? 8'b1000_0000 : 8'b0000_0000;          // a^7

                                next_gf_8_S3_p0 = (7 - min1_idx == 3'd0) ? 8'b0000_0001 :                     // a^0
                                                  (7 - min1_idx == 3'd1) ? 8'b0000_1000 :                     // a^3
                                                  (7 - min1_idx == 3'd2) ? 8'b0100_0000 :                     // a^6
                                                  (7 - min1_idx == 3'd3) ? 8'b0011_1010 :                     // a^9
                                                  (7 - min1_idx == 3'd4) ? 8'b1100_1101 :                     // a^12
                                                  (7 - min1_idx == 3'd5) ? 8'b0010_0110 :                      // a^15
                                                  (7 - min1_idx == 3'd6) ? 8'b0010_1101 :                    // a^18
                                                  (7 - min1_idx == 3'd7) ? 8'b0111_0101 : 8'b0000_0000;          // a^21
                                if(current_min1 < min2) begin
                                    next_current_min2 = current_min1;
                                    next_current_min2_idx = current_min1_idx;
                                    next_gf_8_S1_p1 = gf_8_S1_p0_shift;
                                    next_gf_8_S3_p1 = gf_8_S3_p0_shift;
                                end
                                else begin
                                    next_current_min2 = min2;
                                    next_current_min2_idx = ((39 - cnt) << 3) + (7 - min2_idx);
                                    next_gf_8_S1_p1 = (7 - min2_idx == 3'd0) ? 8'b0000_0001 :                     // a^0
                                                      (7 - min2_idx == 3'd1) ? 8'b0000_0010 :                     // a^1
                                                      (7 - min2_idx == 3'd2) ? 8'b0000_0100 :                     // a^2
                                                      (7 - min2_idx == 3'd3) ? 8'b0000_1000 :                     // a^3
                                                      (7 - min2_idx == 3'd4) ? 8'b0001_0000 :                     // a^4
                                                      (7 - min2_idx == 3'd5) ? 8'b0010_0000 :                      // a^5
                                                      (7 - min2_idx == 3'd6) ? 8'b0100_0000 :                    // a^6
                                                      (7 - min2_idx == 3'd7) ? 8'b1000_0000 : 8'b0000_0000;          // a^7
                                    next_gf_8_S3_p1 = (7 - min2_idx == 3'd0) ? 8'b0000_0001 :                      // a^0
                                                      (7 - min2_idx == 3'd1) ? 8'b0000_1000 :                      // a^3
                                                      (7 - min2_idx == 3'd2) ? 8'b0100_0000 :                      // a^6
                                                      (7 - min2_idx == 3'd3) ? 8'b0011_1010 :                      // a^9
                                                      (7 - min2_idx == 3'd4) ? 8'b1100_1101 :                      // a^12
                                                      (7 - min2_idx == 3'd5) ? 8'b0010_0110 :                       // a^15
                                                      (7 - min2_idx == 3'd6) ? 8'b0010_1101 :                     // a^18
                                                      (7 - min2_idx == 3'd7) ? 8'b0111_0101 : 8'b0000_0000;           // a^21
                                

                                end
                            end
                            else begin
                                next_current_min1 = current_min1;
                                next_current_min1_idx = current_min1_idx;
                                next_gf_8_S1_p0 = gf_8_S1_p0_shift;
                                next_gf_8_S3_p0 = gf_8_S3_p0_shift;

                                if(min1 < current_min2) begin
                                    next_current_min2 = min1;
                                    next_current_min2_idx = ((39 - cnt) << 3) + (7 - min1_idx);
                                    next_gf_8_S1_p1 = (7 - min1_idx == 3'd0) ? 8'b0000_0001 :                     // a^0
                                                      (7 - min1_idx == 3'd1) ? 8'b0000_0010 :                     // a^1
                                                      (7 - min1_idx == 3'd2) ? 8'b0000_0100 :                     // a^2
                                                      (7 - min1_idx == 3'd3) ? 8'b0000_1000 :                     // a^3
                                                      (7 - min1_idx == 3'd4) ? 8'b0001_0000 :                     // a^4
                                                      (7 - min1_idx == 3'd5) ? 8'b0010_0000 :                      // a^5
                                                      (7 - min1_idx == 3'd6) ? 8'b0100_0000 :                    // a^6
                                                      (7 - min1_idx == 3'd7) ? 8'b1000_0000 : 8'b0000_0000;          // a^7
                                    next_gf_8_S3_p1 = (7 - min1_idx == 3'd0) ? 8'b0000_0001 :                     // a^0
                                                      (7 - min1_idx == 3'd1) ? 8'b0000_1000 :                     // a^3
                                                      (7 - min1_idx == 3'd2) ? 8'b0100_0000 :                     // a^6
                                                      (7 - min1_idx == 3'd3) ? 8'b0011_1010 :                     // a^9
                                                      (7 - min1_idx == 3'd4) ? 8'b1100_1101 :                     // a^12
                                                      (7 - min1_idx == 3'd5) ? 8'b0010_0110 :                      // a^15
                                                      (7 - min1_idx == 3'd6) ? 8'b0010_1101 :                    // a^18
                                                      (7 - min1_idx == 3'd7) ? 8'b0111_0101 : 8'b0000_0000;          // a^21
                                end
                                else begin
                                    next_current_min2 = current_min2;
                                    next_current_min2_idx = current_min2_idx;
                                    next_gf_8_S1_p1 = gf_8_S1_p1_shift;
                                    next_gf_8_S3_p1 = gf_8_S3_p1_shift;
                                end

                            end
                        end
                    end
                    2'd2: begin
                        if(cnt >= 8'd8) begin
                            if(min1 < current_min1) begin
                                next_current_min1 = min1;
                                next_current_min1_idx = ((135 - cnt) << 3) + (7 - min1_idx);

                                // reset to a^(idx)
                                // 因為原本的index是0~7，對應要乘上a^7~a^0
                                next_gf_10_S1_p0 = (7 - min1_idx == 3'd0) ? 10'b0000000001 :                     // a^0
                                                  (7 - min1_idx == 3'd1) ? 10'b0000000010 :                     // a^1
                                                  (7 - min1_idx == 3'd2) ? 10'b0000000100 :                     // a^2
                                                  (7 - min1_idx == 3'd3) ? 10'b0000001000 :                     // a^3
                                                  (7 - min1_idx == 3'd4) ? 10'b0000010000 :                     // a^4
                                                  (7 - min1_idx == 3'd5) ? 10'b0000100000 :                      // a^5
                                                  (7 - min1_idx == 3'd6) ? 10'b0001000000 :                    // a^6
                                                  (7 - min1_idx == 3'd7) ? 10'b0010000000 : 10'b0000000000;          // a^7
                                next_gf_10_S3_p0 = (7 - min1_idx == 3'd0) ? 10'b0000000001 :                     // a^0
                                                  (7 - min1_idx == 3'd1) ? 10'b0000001000 :                     // a^3
                                                  (7 - min1_idx == 3'd2) ? 10'b0001000000 :                     // a^6
                                                  (7 - min1_idx == 3'd3) ? 10'b1000000000 :                     // a^9
                                                  (7 - min1_idx == 3'd4) ? 10'b0000100100 :                     // a^12
                                                  (7 - min1_idx == 3'd5) ? 10'b0100100000 :                      // a^15
                                                  (7 - min1_idx == 3'd6) ? 10'b0100010010 :                    // a^18
                                                  (7 - min1_idx == 3'd7) ? 10'b0010000010 : 10'b0000000000;          // a^21
                                next_gf_10_S5_p0 = (7 - min1_idx == 3'd0) ? 10'b0000000001 :                     // a^0
                                                  (7 - min1_idx == 3'd1) ? 10'b0000100000 :                     // a^5
                                                  (7 - min1_idx == 3'd2) ? 10'b0000001001 :                     // a^10
                                                  (7 - min1_idx == 3'd3) ? 10'b0100100000 :                     // a^15
                                                  (7 - min1_idx == 3'd4) ? 10'b0001000001 :                     // a^20
                                                  (7 - min1_idx == 3'd5) ? 10'b0000110010 :                      // a^25
                                                  (7 - min1_idx == 3'd6) ? 10'b1001001001 :                    // a^30
                                                  (7 - min1_idx == 3'd7) ? 10'b0110100010 : 10'b0000000000;          // a^35
                                next_gf_10_S7_p0 = (7 - min1_idx == 3'd0) ? 10'b0000000001 :                     // a^0
                                                  (7 - min1_idx == 3'd1) ? 10'b0010000000 :                     // a^7
                                                  (7 - min1_idx == 3'd2) ? 10'b0010010000 :                     // a^14
                                                  (7 - min1_idx == 3'd3) ? 10'b0010000010 :                     // a^21
                                                  (7 - min1_idx == 3'd4) ? 10'b0110010000 :                     // a^28
                                                  (7 - min1_idx == 3'd5) ? 10'b0110100010 :                      // a^35
                                                  (7 - min1_idx == 3'd6) ? 10'b0010010100 :                    // a^42
                                                  (7 - min1_idx == 3'd7) ? 10'b1010000010 : 10'b0000000000;          // a^49
                                if(current_min1 < min2) begin
                                    next_current_min2 = current_min1;
                                    next_current_min2_idx = current_min1_idx;
                                    next_gf_10_S1_p1 = gf_10_S1_p0_shift;
                                    next_gf_10_S3_p1 = gf_10_S3_p0_shift;
                                    next_gf_10_S5_p1 = gf_10_S5_p0_shift;
                                    next_gf_10_S7_p1 = gf_10_S7_p0_shift;
                                 end
                                 else begin
                                    next_current_min2 = min2;
                                    next_current_min2_idx = ((135 - cnt) << 3) + (7 - min2_idx);
                                    next_gf_10_S1_p1 = (7 - min2_idx == 3'd0) ? 10'b0000000001 :                     // a^0
                                                      (7 - min2_idx == 3'd1) ? 10'b0000000010 :                     // a^1
                                                      (7 - min2_idx == 3'd2) ? 10'b0000000100 :                     // a^2
                                                      (7 - min2_idx == 3'd3) ? 10'b0000001000 :                     // a^3
                                                      (7 - min2_idx == 3'd4) ? 10'b0000010000 :                     // a^4
                                                      (7 - min2_idx == 3'd5) ? 10'b0000100000 :                      // a^5
                                                      (7 - min2_idx == 3'd6) ? 10'b0001000000 :                    // a^6
                                                      (7 - min2_idx == 3'd7) ? 10'b0010000000 : 10'b0000000000;          // a^7
                                    next_gf_10_S3_p1 = (7 - min2_idx == 3'd0) ? 10'b0000000001 :                     // a^0
                                                      (7 - min2_idx == 3'd1) ? 10'b0000001000 :                     // a^3
                                                      (7 - min2_idx == 3'd2) ? 10'b0001000000 :                     // a^6
                                                      (7 - min2_idx == 3'd3) ? 10'b1000000000 :                     // a^9
                                                      (7 - min2_idx == 3'd4) ? 10'b0000100100 :                     // a^12
                                                      (7 - min2_idx == 3'd5) ? 10'b0100100000 :                      // a^15
                                                      (7 - min2_idx == 3'd6) ? 10'b0100010010 :                    // a^18
                                                      (7 - min2_idx == 3'd7) ? 10'b0010000010 : 10'b0000000000;          // a^21
                                    next_gf_10_S5_p1 = (7 - min2_idx == 3'd0) ? 10'b0000000001 :                     // a^0
                                                      (7 - min2_idx == 3'd1) ? 10'b0000100000 :                     // a^5
                                                      (7 - min2_idx == 3'd2) ? 10'b0000001001 :                     // a^10
                                                      (7 - min2_idx == 3'd3) ? 10'b0100100000 :                     // a^15
                                                      (7 - min2_idx == 3'd4) ? 10'b0001000001 :                     // a^20
                                                      (7 - min2_idx == 3'd5) ? 10'b0000110010 :                      // a^25
                                                      (7 - min2_idx == 3'd6) ? 10'b1001001001 :                    // a^30
                                                      (7 - min2_idx == 3'd7) ? 10'b0110100010 : 10'b0000000000;          // a^35
                                    next_gf_10_S7_p1 = (7 - min2_idx == 3'd0) ? 10'b0000000001 :                     // a^0
                                                      (7 - min2_idx == 3'd1) ? 10'b0010000000 :                     // a^7
                                                      (7 - min2_idx == 3'd2) ? 10'b0010010000 :                     // a^14
                                                      (7 - min2_idx == 3'd3) ? 10'b0010000010 :                     // a^21
                                                      (7 - min2_idx == 3'd4) ? 10'b0110010000 :                     // a^28
                                                      (7 - min2_idx == 3'd5) ? 10'b0110100010 :                      // a^35
                                                      (7 - min2_idx == 3'd6) ? 10'b0010010100 :                    // a^42
                                                      (7 - min2_idx == 3'd7) ? 10'b1010000010 : 10'b0000000000;          // a^49
                                 end
                            end
                            else begin
                            next_current_min1 = current_min1;
                            next_current_min1_idx = current_min1_idx;
                            next_gf_10_S1_p0 = gf_10_S1_p0_shift;
                            next_gf_10_S3_p0 = gf_10_S3_p0_shift;
                            next_gf_10_S5_p0 = gf_10_S5_p0_shift;
                            next_gf_10_S7_p0 = gf_10_S7_p0_shift;

                            if(min1 < current_min2) begin
                                next_current_min2 = min1;
                                next_current_min2_idx = ((135 - cnt) << 3) + (7 - min1_idx);
                                next_gf_10_S1_p1 = (7 - min1_idx == 3'd0) ? 10'b0000000001 :                     // a^0
                                                  (7 - min1_idx == 3'd1) ? 10'b0000000010 :                     // a^1
                                                  (7 - min1_idx == 3'd2) ? 10'b0000000100 :                     // a^2
                                                  (7 - min1_idx == 3'd3) ? 10'b0000001000 :                     // a^3
                                                  (7 - min1_idx == 3'd4) ? 10'b0000010000 :                     // a^4
                                                  (7 - min1_idx == 3'd5) ? 10'b0000100000 :                      // a^5
                                                  (7 - min1_idx == 3'd6) ? 10'b0001000000 :                    // a^6
                                                  (7 - min1_idx == 3'd7) ? 10'b0010000000 : 10'b0000000000;          // a^7
                                next_gf_10_S3_p1 = (7 - min1_idx == 3'd0) ? 10'b0000000001 :                     // a^0
                                                  (7 - min1_idx == 3'd1) ? 10'b0000001000 :                     // a^3
                                                  (7 - min1_idx == 3'd2) ? 10'b0001000000 :                     // a^6
                                                  (7 - min1_idx == 3'd3) ? 10'b1000000000 :                     // a^9
                                                  (7 - min1_idx == 3'd4) ? 10'b0000100100 :                     // a^12
                                                  (7 - min1_idx == 3'd5) ? 10'b0100100000 :                      // a^15
                                                  (7 - min1_idx == 3'd6) ? 10'b0100010010 :                    // a^18
                                                  (7 - min1_idx == 3'd7) ? 10'b0010000010 : 10'b0000000000;          // a^21
                                next_gf_10_S5_p1 = (7 - min1_idx == 3'd0) ? 10'b0000000001 :                     // a^0
                                                  (7 - min1_idx == 3'd1) ? 10'b0000100000 :                     // a^5
                                                  (7 - min1_idx == 3'd2) ? 10'b0000001001 :                     // a^10
                                                  (7 - min1_idx == 3'd3) ? 10'b0100100000 :                     // a^15
                                                  (7 - min1_idx == 3'd4) ? 10'b0001000001 :                     // a^20
                                                  (7 - min1_idx == 3'd5) ? 10'b0000110010 :                      // a^25
                                                  (7 - min1_idx == 3'd6) ? 10'b1001001001 :                    // a^30
                                                  (7 - min1_idx == 3'd7) ? 10'b0110100010 : 10'b0000000000;          // a^35
                                next_gf_10_S7_p1 = (7 - min1_idx == 3'd0) ? 10'b0000000001 :                     // a^0
                                                  (7 - min1_idx == 3'd1) ? 10'b0010000000 :                     // a^7
                                                  (7 - min1_idx == 3'd2) ? 10'b0010010000 :                     // a^14
                                                  (7 - min1_idx == 3'd3) ? 10'b0010000010 :                     // a^21
                                                  (7 - min1_idx == 3'd4) ? 10'b0110010000 :                     // a^28
                                                  (7 - min1_idx == 3'd5) ? 10'b0110100010 :                      // a^35
                                                  (7 - min1_idx == 3'd6) ? 10'b0010010100 :                    // a^42
                                                  (7 - min1_idx == 3'd7) ? 10'b1010000010 : 10'b0000000000;          // a^49
                            end
                            else begin
                                next_current_min2 = current_min2;
                                next_current_min2_idx = current_min2_idx;
                                next_gf_10_S1_p1 = gf_10_S1_p1_shift;
                                next_gf_10_S3_p1 = gf_10_S3_p1_shift;
                                next_gf_10_S5_p1 = gf_10_S5_p1_shift;
                                next_gf_10_S7_p1 = gf_10_S7_p1_shift;
                            end

                        end
                        end
                        
                    end 
                endcase

            end
            DONE: begin
                next_current_min1 = 8'b1111_1111;
                next_current_min2 = 8'b1111_1111;
                next_current_min1_idx = 10'd0;
                next_current_min2_idx = 10'd0;
                next_gf_6_S1_p0 = 6'd0;
                next_gf_6_S3_p0 = 6'd0;
                next_gf_6_S1_p1 = 6'd0;
                next_gf_6_S3_p1 = 6'd0;
            end 
        endcase
    end


    gf_6_s1 u_gf_6_s1 (
        .clk(clk),
        .rst_n(rst_n),
        .start(start_r),
        .r0(r0),
        .r1(r1),
        .r2(r2),
        .r3(r3),
        .r4(r4),
        .r5(r5),
        .r6(r6),
        .r7(r7),
        .syndrome_out(gf_6_S1_out),
        .mode(mode)
    );
    // simplified as gf_6_mul
    // since S_2i = (S_i)^2
    gf_6_mul u_gf_6_mul_1 (
        .a(gf_6_S1_out),
        .b(gf_6_S1_out),
        .c(gf_6_S2_out)
    );
    gf_6_s3 u_gf_6_s3 (
        .clk(clk),
        .rst_n(rst_n),
        .start(start_r),
        .r0(r0),
        .r1(r1),
        .r2(r2),
        .r3(r3),
        .r4(r4),
        .r5(r5),
        .r6(r6),
        .r7(r7),
        .syndrome_out(gf_6_S3_out),
        .mode(mode)
    );
    // since S_2i = (S_i)^2
    gf_6_mul u_gf_6_mul_2 (
        .a(gf_6_S2_out),
        .b(gf_6_S2_out),
        .c(gf_6_S4_out)
    );

    gf_8_s1 u_gf_8_s1 (
        .clk(clk),
        .rst_n(rst_n),
        .start(start_r),
        .r0(r0),
        .r1(r1),
        .r2(r2),
        .r3(r3),
        .r4(r4),
        .r5(r5),
        .r6(r6),
        .r7(r7),
        .syndrome_out(gf_8_S1_out),
        .mode(mode)
    );
    gf_8_mul u_gf_8_mul_1 (
        .a(gf_8_S1_out),
        .b(gf_8_S1_out),
        .c(gf_8_S2_out)
    );
    gf_8_s3 u_gf_8_s3 (
        .clk(clk),
        .rst_n(rst_n),
        .start(start_r),
        .r0(r0),
        .r1(r1),
        .r2(r2),
        .r3(r3),
        .r4(r4),
        .r5(r5),
        .r6(r6),
        .r7(r7),
        .syndrome_out(gf_8_S3_out),
        .mode(mode)
    );
    gf_8_mul u_gf_8_mul_2 (
        .a(gf_8_S2_out),
        .b(gf_8_S2_out),
        .c(gf_8_S4_out)
    );

    gf_10_s1 u_gf_10_s1 (
        .clk(clk),
        .rst_n(rst_n),
        .start(start_r),
        .r0(r0),
        .r1(r1),
        .r2(r2),
        .r3(r3),
        .r4(r4),
        .r5(r5),
        .r6(r6),
        .r7(r7),
        .syndrome_out(gf_10_S1_out),
        .mode(mode)
    );
    gf_10_mul u_gf_10_mul_1 (
        .a(gf_10_S1_out),
        .b(gf_10_S1_out),
        .c(gf_10_S2_out)
    );
    gf_10_s3 u_gf_10_s3 (
        .clk(clk),
        .rst_n(rst_n),
        .start(start_r),
        .r0(r0),
        .r1(r1),
        .r2(r2),
        .r3(r3),
        .r4(r4),
        .r5(r5),
        .r6(r6),
        .r7(r7),
        .syndrome_out(gf_10_S3_out),
        .mode(mode)
    );
    gf_10_mul u_gf_10_mul_2 (
        .a(gf_10_S2_out),
        .b(gf_10_S2_out),
        .c(gf_10_S4_out)
    );
    gf_10_s5 u_gf_10_s5 (
        .clk(clk),
        .rst_n(rst_n),
        .start(start_r),
        .r0(r0),
        .r1(r1),
        .r2(r2),
        .r3(r3),
        .r4(r4),
        .r5(r5),
        .r6(r6),
        .r7(r7),
        .syndrome_out(gf_10_S5_out),
        .mode(mode)
    );
    gf_10_mul u_gf_10_mul_3 (
        .a(gf_10_S3_out),
        .b(gf_10_S3_out),
        .c(gf_10_S6_out)
    );
    gf_10_s7 u_gf_10_s7 (
        .clk(clk),
        .rst_n(rst_n),
        .start(start_r),
        .r0(r0),
        .r1(r1),
        .r2(r2),
        .r3(r3),
        .r4(r4),
        .r5(r5),
        .r6(r6),
        .r7(r7),
        .syndrome_out(gf_10_S7_out),
        .mode(mode)
    );
    gf_10_mul u_gf_10_mul_4 (
        .a(gf_10_S4_out),
        .b(gf_10_S4_out),
        .c(gf_10_S8_out)
    );

    


    // output 
    assign S1 = (mode == 2'd0) ? {4'd0, gf_6_S1_out_r} :
                (mode == 2'd1) ? {2'd0, gf_8_S1_out_r} :
                                 {gf_10_S1_out_r};
    assign S2 = (mode == 2'd0) ? {4'd0, gf_6_S2_out_r} :
                (mode == 2'd1) ? {2'd0, gf_8_S2_out_r} :
                                 {gf_10_S2_out_r};
    assign S3 = (mode == 2'd0) ? {4'd0, gf_6_S3_out_r} :
                (mode == 2'd1) ? {2'd0, gf_8_S3_out_r} :
                                 {gf_10_S3_out_r};
    assign S4 = (mode == 2'd0) ? {4'd0, gf_6_S4_out_r} :
                (mode == 2'd1) ? {2'd0, gf_8_S4_out_r} :
                                 {gf_10_S4_out_r};
    assign S5 = (mode == 2'd0) ? 10'd0 :
                (mode == 2'd1) ? 10'd0 :
                                 {gf_10_S5_out_r};
    assign S6 = (mode == 2'd0) ? 10'd0 :
                (mode == 2'd1) ? 10'd0 :
                                 {gf_10_S6_out_r};
    assign S7 = (mode == 2'd0) ? 10'd0 :
                (mode == 2'd1) ? 10'd0 :
                                 {gf_10_S7_out_r};
    assign S8 = (mode == 2'd0) ? 10'd0 :
                (mode == 2'd1) ? 10'd0 :
                                 {gf_10_S8_out_r};

    assign S1_flip_p1 = (mode == 2'd0) ? {4'd0, gf_6_S1_flip_p1} :
                        (mode == 2'd1) ? {2'd0, gf_8_S1_flip_p1} :
                                         {gf_10_S1_flip_p1};
    assign S1_flip_p2 = (mode == 2'd0) ? {4'd0, gf_6_S1_flip_p2} :
                        (mode == 2'd1) ? {2'd0, gf_8_S1_flip_p2} :
                                         {gf_10_S1_flip_p2};
    assign S1_flip_p3 = (mode == 2'd0) ? {4'd0, gf_6_S1_flip_p3} :
                        (mode == 2'd1) ? {2'd0, gf_8_S1_flip_p3} :
                                         {gf_10_S1_flip_p3};
    assign S2_flip_p1 = (mode == 2'd0) ? {4'd0, gf_6_S2_flip_p1} :
                        (mode == 2'd1) ? {2'd0, gf_8_S2_flip_p1} :
                                         {gf_10_S2_flip_p1};
    assign S2_flip_p2 = (mode == 2'd0) ? {4'd0, gf_6_S2_flip_p2} :
                        (mode == 2'd1) ? {2'd0, gf_8_S2_flip_p2} :
                                         {gf_10_S2_flip_p2};
    assign S2_flip_p3 = (mode == 2'd0) ? {4'd0, gf_6_S2_flip_p3} :
                        (mode == 2'd1) ? {2'd0, gf_8_S2_flip_p3} :
                                         {gf_10_S2_flip_p3};
    assign S3_flip_p1 = (mode == 2'd0) ? {4'd0, gf_6_S3_flip_p1} :
                        (mode == 2'd1) ? {2'd0, gf_8_S3_flip_p1} :
                                         {gf_10_S3_flip_p1};
    assign S3_flip_p2 = (mode == 2'd0) ? {4'd0, gf_6_S3_flip_p2} :
                        (mode == 2'd1) ? { 2'd0, gf_8_S3_flip_p2} :
                                         {gf_10_S3_flip_p2};
    assign S3_flip_p3 = (mode == 2'd0) ? {4'd0, gf_6_S3_flip_p3} :
                        (mode == 2'd1) ? {2'd0, gf_8_S3_flip_p3} :
                                         {gf_10_S3_flip_p3};
    assign S4_flip_p1 = (mode == 2'd0) ? {4'd0, gf_6_S4_flip_p1} :
                        (mode == 2'd1) ? {2'd0, gf_8_S4_flip_p1} :
                                         {gf_10_S4_flip_p1};
    assign S4_flip_p2 = (mode == 2'd0) ? {4'd0, gf_6_S4_flip_p2} :
                        (mode == 2'd1) ? { 2'd0, gf_8_S4_flip_p2} :  
                                            {gf_10_S4_flip_p2};
    assign S4_flip_p3 = (mode == 2'd0) ? {4'd0, gf_6_S4_flip_p3} :
                        (mode == 2'd1) ? {2'd0, gf_8_S4_flip_p3} :
                                            {gf_10_S4_flip_p3};
    assign S5_flip_p1 = (mode == 2'd0) ? 10'd0 :
                        (mode == 2'd1) ? 10'd0 :
                                         {gf_10_S5_flip_p1};
    assign S5_flip_p2 = (mode == 2'd0) ? 10'd0 :
                        (mode == 2'd1) ? 10'd0 :
                                         {gf_10_S5_flip_p2};
    assign S5_flip_p3 = (mode == 2'd0) ? 10'd0 :
                        (mode == 2'd1) ? 10'd0 :
                                         {gf_10_S5_flip_p3};
    assign S6_flip_p1 = (mode == 2'd0) ? 10'd0 :
                        (mode == 2'd1) ? 10'd0 :
                                         {gf_10_S6_flip_p1};
    assign S6_flip_p2 = (mode == 2'd0) ? 10'd0 :
                        (mode == 2'd1) ? 10'd0 :
                                         {gf_10_S6_flip_p2};
    assign S6_flip_p3 = (mode == 2'd0) ? 10'd0 :
                        (mode == 2'd1) ? 10'd0 :
                                         {gf_10_S6_flip_p3};
    assign S7_flip_p1 = (mode == 2'd0) ? 10'd0 :
                        (mode == 2'd1) ? 10'd0 :
                                         {gf_10_S7_flip_p1};
    assign S7_flip_p2 = (mode == 2'd0) ? 10'd0 :
                        (mode == 2'd1) ? 10'd0 :
                                         {gf_10_S7_flip_p2};
    assign S7_flip_p3 = (mode == 2'd0) ? 10'd0 :
                        (mode == 2'd1) ? 10'd0 :
                                         {gf_10_S7_flip_p3};
    assign S8_flip_p1 = (mode == 2'd0) ? 10'd0 :
                        (mode == 2'd1) ? 10'd0 :
                                         {gf_10_S8_flip_p1};
    assign S8_flip_p2 = (mode == 2'd0) ? 10'd0 :
                        (mode == 2'd1) ? 10'd0 :
                                         {gf_10_S8_flip_p2};
    assign S8_flip_p3 = (mode == 2'd0) ? 10'd0 :
                        (mode == 2'd1) ? 10'd0 :
                                         {gf_10_S8_flip_p3};
        

    assign min_idx_1 = current_min1_idx;
    assign min_idx_2 = current_min2_idx;
    assign valid = (state == DONE) ? 1'b1 : 1'b0;

endmodule
