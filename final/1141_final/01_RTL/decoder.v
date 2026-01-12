module decoder (
    input wire clk,
    input wire rst_n,
    input wire start,
    input wire [1:0] mode, // 0: GF(2^6), 1: GF(2^8), 2: GF(2^10)
    input wire soft_decode, // 1: soft decision, 0: hard decision
    input wire [63:0] i_data,

    output wire [9:0] error_position,
    output wire valid,
    output wire done
);
    // input registers
    reg [1:0] mode_r;
    reg start_r;
    reg soft_decode_r;
    reg [7:0] LLR0_r, LLR1_r, LLR2_r, LLR3_r, LLR4_r, LLR5_r, LLR6_r, LLR7_r;

    always @(posedge clk) begin
        if(rst_n == 0) begin
            mode_r <= 2'd0;
            start_r <= 1'b0;
            soft_decode_r <= 1'b0;
            LLR0_r <= 8'd0;
            LLR1_r <= 8'd0;
            LLR2_r <= 8'd0;
            LLR3_r <= 8'd0;
            LLR4_r <= 8'd0;
            LLR5_r <= 8'd0;
            LLR6_r <= 8'd0;
            LLR7_r <= 8'd0;
        end else begin
            mode_r <= (start) ? mode : mode_r;
            start_r <= start;
            soft_decode_r <= (start) ? soft_decode : soft_decode_r;
            {LLR0_r, LLR1_r, LLR2_r, LLR3_r, LLR4_r, LLR5_r, LLR6_r, LLR7_r} <= i_data;
        end
    end

    // syndrome
    wire syndrome_done;
    wire [9:0] S1, S2, S3, S4, S5, S6, S7, S8;
    wire [9:0] S1_flip_p1, S2_flip_p1, S3_flip_p1, S4_flip_p1, S5_flip_p1, S6_flip_p1, S7_flip_p1, S8_flip_p1;
    wire [9:0] S1_flip_p2, S2_flip_p2, S3_flip_p2, S4_flip_p2, S5_flip_p2, S6_flip_p2, S7_flip_p2, S8_flip_p2;
    wire [9:0] S1_flip_p3, S2_flip_p3, S3_flip_p3, S4_flip_p3, S5_flip_p3, S6_flip_p3, S7_flip_p3, S8_flip_p3;
    wire [9:0] min_idx1, min_idx2;

    syndrome syndrome_inst (
        .clk(clk),
        .rst_n(rst_n),
        .start(start_r),
        .mode(mode_r),
        .LLR0(LLR0_r),
        .LLR1(LLR1_r),
        .LLR2(LLR2_r),
        .LLR3(LLR3_r),
        .LLR4(LLR4_r),
        .LLR5(LLR5_r),
        .LLR6(LLR6_r),
        .LLR7(LLR7_r),
        .valid(syndrome_done),
        .S1(S1),
        .S2(S2),
        .S3(S3),
        .S4(S4),
        .S5(S5),
        .S6(S6),
        .S7(S7),
        .S8(S8),
        .S1_flip_p1(S1_flip_p1),
        .S2_flip_p1(S2_flip_p1),
        .S3_flip_p1(S3_flip_p1),
        .S4_flip_p1(S4_flip_p1),
        .S5_flip_p1(S5_flip_p1),
        .S6_flip_p1(S6_flip_p1),
        .S7_flip_p1(S7_flip_p1),
        .S8_flip_p1(S8_flip_p1),
        .S1_flip_p2(S1_flip_p2),
        .S2_flip_p2(S2_flip_p2),
        .S3_flip_p2(S3_flip_p2),
        .S4_flip_p2(S4_flip_p2),
        .S5_flip_p2(S5_flip_p2),
        .S6_flip_p2(S6_flip_p2),
        .S7_flip_p2(S7_flip_p2),
        .S8_flip_p2(S8_flip_p2),
        .S1_flip_p3(S1_flip_p3),
        .S2_flip_p3(S2_flip_p3),
        .S3_flip_p3(S3_flip_p3),
        .S4_flip_p3(S4_flip_p3),
        .S5_flip_p3(S5_flip_p3),
        .S6_flip_p3(S6_flip_p3),
        .S7_flip_p3(S7_flip_p3),
        .S8_flip_p3(S8_flip_p3),
        .min_idx_1(min_idx1),
        .min_idx_2(min_idx2)
    );

    // SIBMA
    wire SIBMA_1_done;
    wire [9:0] SIBMA_1_sigma0, SIBMA_1_sigma1, SIBMA_1_sigma2, SIBMA_1_sigma3, SIBMA_1_sigma4;
    wire [2:0] SIBMA_1_degree;
    SIBMA SIBMA_inst_1(
        .clk(clk),
        .rst_n(rst_n),
        .mode(mode_r),
        .start(syndrome_done),
        .S1(S1),
        .S2(S2),
        .S3(S3),
        .S4(S4),
        .S5(S5),
        .S6(S6),
        .S7(S7),
        .S8(S8),
        .valid(SIBMA_1_done),
        .sigma0(SIBMA_1_sigma0),
        .sigma1(SIBMA_1_sigma1),
        .sigma2(SIBMA_1_sigma2),
        .sigma3(SIBMA_1_sigma3),
        .sigma4(SIBMA_1_sigma4),
        .degree(SIBMA_1_degree)
    );

    wire SIBMA_2_done;
    wire [9:0] SIBMA_2_sigma0, SIBMA_2_sigma1, SIBMA_2_sigma2, SIBMA_2_sigma3, SIBMA_2_sigma4;
    wire [2:0] SIBMA_2_degree;

    SIBMA SIBMA_inst_2(
        .clk(clk),
        .rst_n(rst_n),
        .mode(mode_r),
        .start((syndrome_done && soft_decode_r)),
        .S1(S1_flip_p1),
        .S2(S2_flip_p1),
        .S3(S3_flip_p1),
        .S4(S4_flip_p1),
        .S5(S5_flip_p1),
        .S6(S6_flip_p1),
        .S7(S7_flip_p1),
        .S8(S8_flip_p1),
        .valid(SIBMA_2_done),
        .sigma0(SIBMA_2_sigma0),
        .sigma1(SIBMA_2_sigma1),
        .sigma2(SIBMA_2_sigma2),
        .sigma3(SIBMA_2_sigma3),
        .sigma4(SIBMA_2_sigma4),
        .degree(SIBMA_2_degree)
    );

    wire SIBMA_3_done;
    wire [9:0] SIBMA_3_sigma0, SIBMA_3_sigma1, SIBMA_3_sigma2, SIBMA_3_sigma3, SIBMA_3_sigma4;
    wire [2:0] SIBMA_3_degree;
    SIBMA SIBMA_inst_3(
        .clk(clk),
        .rst_n(rst_n),
        .mode(mode_r),
        .start((syndrome_done && soft_decode_r)),
        .S1(S1_flip_p2),
        .S2(S2_flip_p2),
        .S3(S3_flip_p2),
        .S4(S4_flip_p2),
        .S5(S5_flip_p2),
        .S6(S6_flip_p2),
        .S7(S7_flip_p2),
        .S8(S8_flip_p2),
        .valid(SIBMA_3_done),
        .sigma0(SIBMA_3_sigma0),
        .sigma1(SIBMA_3_sigma1),
        .sigma2(SIBMA_3_sigma2),
        .sigma3(SIBMA_3_sigma3),
        .sigma4(SIBMA_3_sigma4),
        .degree(SIBMA_3_degree)
    );

    wire SIBMA_4_done;
    wire [9:0] SIBMA_4_sigma0, SIBMA_4_sigma1, SIBMA_4_sigma2, SIBMA_4_sigma3, SIBMA_4_sigma4;
    wire [2:0] SIBMA_4_degree;
    SIBMA SIBMA_inst_4(
        .clk(clk),
        .rst_n(rst_n),
        .mode(mode_r),
        .start((syndrome_done && soft_decode_r)),
        .S1(S1_flip_p3),
        .S2(S2_flip_p3),
        .S3(S3_flip_p3),
        .S4(S4_flip_p3),
        .S5(S5_flip_p3),
        .S6(S6_flip_p3),
        .S7(S7_flip_p3),
        .S8(S8_flip_p3),
        .valid(SIBMA_4_done),
        .sigma0(SIBMA_4_sigma0),
        .sigma1(SIBMA_4_sigma1),
        .sigma2(SIBMA_4_sigma2),
        .sigma3(SIBMA_4_sigma3),
        .sigma4(SIBMA_4_sigma4),
        .degree(SIBMA_4_degree)
    );

    output_controller output_controller_inst (
        .clk(clk),
        .rst_n(rst_n),
        .mode(mode_r),
        .soft_decode(soft_decode_r),
        .start(start_r),
        .LLR0(LLR0_r),
        .LLR1(LLR1_r),
        .LLR2(LLR2_r),
        .LLR3(LLR3_r),
        .LLR4(LLR4_r),
        .LLR5(LLR5_r),
        .LLR6(LLR6_r),
        .LLR7(LLR7_r),

        .syndrome_done(syndrome_done),
        .min_idx1(min_idx1),
        .min_idx2(min_idx2),
        .S1(S1),
        .S2(S2),
        .S3(S3),
        .S4(S4),
        .S5(S5),
        .S6(S6),
        .S7(S7),
        .S8(S8),

        .SIBMA_1_done(SIBMA_1_done),
        .SIBMA_1_sigma0(SIBMA_1_sigma0),
        .SIBMA_1_sigma1(SIBMA_1_sigma1),
        .SIBMA_1_sigma2(SIBMA_1_sigma2),
        .SIBMA_1_sigma3(SIBMA_1_sigma3),
        .SIBMA_1_sigma4(SIBMA_1_sigma4),
        .SIBMA_1_degree(SIBMA_1_degree),

        .SIBMA_2_done(SIBMA_2_done),
        .SIBMA_2_sigma0(SIBMA_2_sigma0),
        .SIBMA_2_sigma1(SIBMA_2_sigma1),
        .SIBMA_2_sigma2(SIBMA_2_sigma2),
        .SIBMA_2_sigma3(SIBMA_2_sigma3),
        .SIBMA_2_sigma4(SIBMA_2_sigma4),
        .SIBMA_2_degree(SIBMA_2_degree),


        .SIBMA_3_done(SIBMA_3_done),
        .SIBMA_3_sigma0(SIBMA_3_sigma0),
        .SIBMA_3_sigma1(SIBMA_3_sigma1),
        .SIBMA_3_sigma2(SIBMA_3_sigma2),
        .SIBMA_3_sigma3(SIBMA_3_sigma3),
        .SIBMA_3_sigma4(SIBMA_3_sigma4),
        .SIBMA_3_degree(SIBMA_3_degree),


        .SIBMA_4_done(SIBMA_4_done),
        .SIBMA_4_sigma0(SIBMA_4_sigma0),
        .SIBMA_4_sigma1(SIBMA_4_sigma1),
        .SIBMA_4_sigma2(SIBMA_4_sigma2),
        .SIBMA_4_sigma3(SIBMA_4_sigma3),
        .SIBMA_4_sigma4(SIBMA_4_sigma4),
        .SIBMA_4_degree(SIBMA_4_degree),

        .error_pos(error_position),
        .valid(valid),
        .done(done)
    );


endmodule