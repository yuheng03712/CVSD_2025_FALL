module output_controller (
    input wire clk,
    input wire rst_n,

    input wire [1:0] mode,
    input wire soft_decode,

    // for storing LLRs
    input wire start,
    input wire [7:0] LLR0,
    input wire [7:0] LLR1,
    input wire [7:0] LLR2,
    input wire [7:0] LLR3,
    input wire [7:0] LLR4,
    input wire [7:0] LLR5,
    input wire [7:0] LLR6,
    input wire [7:0] LLR7,

    // for soft decision
    // need to know the flip positions
    input wire syndrome_done,
    input wire [9:0] min_idx1,
    input wire [9:0] min_idx2,

    // for early stop when no error
    input wire [9:0] S1,
    input wire [9:0] S2,
    input wire [9:0] S3,
    input wire [9:0] S4,
    input wire [9:0] S5,
    input wire [9:0] S6,
    input wire [9:0] S7,
    input wire [9:0] S8,

    // integrate the chein search
    input wire SIBMA_1_done,
    input wire [9:0] SIBMA_1_sigma0,
    input wire [9:0] SIBMA_1_sigma1,
    input wire [9:0] SIBMA_1_sigma2,
    input wire [9:0] SIBMA_1_sigma3,
    input wire [9:0] SIBMA_1_sigma4,
    wire [2:0] SIBMA_1_degree,
    
    input wire SIBMA_2_done,
    input wire [9:0] SIBMA_2_sigma0,
    input wire [9:0] SIBMA_2_sigma1,
    input wire [9:0] SIBMA_2_sigma2,
    input wire [9:0] SIBMA_2_sigma3,
    input wire [9:0] SIBMA_2_sigma4,
    wire [2:0] SIBMA_2_degree,

    input wire SIBMA_3_done,
    input wire [9:0] SIBMA_3_sigma0,
    input wire [9:0] SIBMA_3_sigma1,
    input wire [9:0] SIBMA_3_sigma2,
    input wire [9:0] SIBMA_3_sigma3,
    input wire [9:0] SIBMA_3_sigma4,
    wire [2:0] SIBMA_3_degree,

    input wire SIBMA_4_done,
    input wire [9:0] SIBMA_4_sigma0,
    input wire [9:0] SIBMA_4_sigma1,
    input wire [9:0] SIBMA_4_sigma2,
    input wire [9:0] SIBMA_4_sigma3,
    input wire [9:0] SIBMA_4_sigma4,
    wire [2:0] SIBMA_4_degree,

    // for output
    output wire valid,
    output reg [9:0] error_pos,
    output wire done
);


    // for output
    reg [9:0] error_pos_r, error_pos_w;
    reg valid_r;
    wire valid_w;
    reg done_r;
    wire done_w;


    // FSM
    localparam IDLE = 4'd0;
    localparam STORE_LLRS = 4'd1;
    localparam WAIT_SYNDROME = 4'd2;
    localparam WAIT_SIBMA = 4'd3;
    localparam SEARCH = 4'd4;
    localparam COMPARE = 4'd5;
    localparam OUTPUT = 4'd6;
    localparam HARD_OUTPUT = 4'd7;
    localparam NO_ERROR = 4'd8;
    localparam DONE = 4'd9;

    reg [3:0] state, next_state;

    // counter
    reg [9:0] cnt, next_cnt;

    integer i;
    reg [7:0] LLRS [0:1023];
    reg [7:0] next_LLRS [0:1023];

    reg [9:0] min_idx1_r, min_idx2_r;
    reg SIBMA_1_fail_r, SIBMA_2_fail_r, SIBMA_3_fail_r, SIBMA_4_fail_r;

    reg [9:0] p1_r0, p1_r1, p1_r2, p1_r3, p1_r4;
    reg [9:0] next_p1_r0, next_p1_r1, next_p1_r2, next_p1_r3, next_p1_r4;
    wire [9:0] p1_sum = p1_r0 ^ p1_r1 ^ p1_r2 ^ p1_r3 ^ p1_r4;

    reg [9:0] p2_r0, p2_r1, p2_r2, p2_r3, p2_r4;
    reg [9:0] next_p2_r0, next_p2_r1, next_p2_r2, next_p2_r3, next_p2_r4;
    wire [9:0] p2_sum = p2_r0 ^ p2_r1 ^ p2_r2 ^ p2_r3 ^ p2_r4;

    reg [9:0] p3_r0, p3_r1, p3_r2, p3_r3, p3_r4;
    reg [9:0] next_p3_r0, next_p3_r1, next_p3_r2, next_p3_r3, next_p3_r4;
    wire [9:0] p3_sum = p3_r0 ^ p3_r1 ^ p3_r2 ^ p3_r3 ^ p3_r4;

    reg [9:0] p4_r0, p4_r1, p4_r2, p4_r3, p4_r4;
    reg [9:0] next_p4_r0, next_p4_r1, next_p4_r2, next_p4_r3, next_p4_r4;
    wire [9:0] p4_sum = p4_r0 ^ p4_r1 ^ p4_r2 ^ p4_r3 ^ p4_r4;

    reg [2:0] p1_num_errors, p2_num_errors, p3_num_errors, p4_num_errors;
    reg [2:0] next_p1_num_errors, next_p2_num_errors, next_p3_num_errors, next_p4_num_errors;
    reg [2:0] p1_error_found, p2_error_found, p3_error_found, p4_error_found;
    reg [2:0] next_p1_error_found, next_p2_error_found, next_p3_error_found, next_p4_error_found;

    // 將error_pos以及翻轉的bit的LLR值加總
    // search_1的結果是正常的decode結果
    // search_2的結果是將min_idx1翻轉後的decode結果
    // search_3的結果是將min_idx2翻轉後的decode結果
    // search_4的結果是將min_idx1與min_idx2都翻轉後的decode結果
    // 所以search_2、3、4在計算時都要考慮min_idx1、2的LLR值加進去

    reg [9:0] correlation_1, next_correlation_1;
    reg [9:0] correlation_2, next_correlation_2;
    reg [9:0] correlation_3, next_correlation_3;
    reg [9:0] correlation_4, next_correlation_4;
    wire [7:0] current_LLR_value; // use abs value
    assign current_LLR_value = (LLRS[0][7]) ? -LLRS[0] : LLRS[0];

    // output buffer
    // 因為輸出要是升序排序，但事先不知道min_idx1與min_idx2會在哪裡
    // 所以在correlation cal時，當比對到error position時
    // 代表該position為這個pattern需要輸出的position
    // 將該position存到output buffer中
    reg [9:0] output_buffer_1 [0:5];
    reg [9:0] output_buffer_2 [0:5];
    reg [9:0] output_buffer_3 [0:5];
    reg [9:0] output_buffer_4 [0:5];
    reg [9:0] next_output_buffer_1 [0:5];
    reg [9:0] next_output_buffer_2 [0:5];
    reg [9:0] next_output_buffer_3 [0:5];
    reg [9:0] next_output_buffer_4 [0:5];


    reg [2:0] final_output_pattern_id, next_final_output_pattern_id;
    reg [2:0] number_of_final_output, next_number_of_final_output;

    wire [9:0] gf_10_p1_r1_mult_a1, gf_10_p1_r2_mult_a2, gf_10_p1_r3_mult_a3, gf_10_p1_r4_mult_a4;
    wire [9:0] gf_10_p2_r1_mult_a1, gf_10_p2_r2_mult_a2, gf_10_p2_r3_mult_a3, gf_10_p2_r4_mult_a4;
    wire [9:0] gf_10_p3_r1_mult_a1, gf_10_p3_r2_mult_a2, gf_10_p3_r3_mult_a3, gf_10_p3_r4_mult_a4;
    wire [9:0] gf_10_p4_r1_mult_a1, gf_10_p4_r2_mult_a2, gf_10_p4_r3_mult_a3, gf_10_p4_r4_mult_a4;

    wire [7:0] gf_8_p1_r1_mult_a1, gf_8_p1_r2_mult_a2;
    wire [7:0] gf_8_p2_r1_mult_a1, gf_8_p2_r2_mult_a2;
    wire [7:0] gf_8_p3_r1_mult_a1, gf_8_p3_r2_mult_a2;
    wire [7:0] gf_8_p4_r1_mult_a1, gf_8_p4_r2_mult_a2;

    wire [5:0] gf_6_p1_r1_mult_a1, gf_6_p1_r2_mult_a2;
    wire [5:0] gf_6_p2_r1_mult_a1, gf_6_p2_r2_mult_a2;
    wire [5:0] gf_6_p3_r1_mult_a1, gf_6_p3_r2_mult_a2;
    wire [5:0] gf_6_p4_r1_mult_a1, gf_6_p4_r2_mult_a2;

    always @(posedge clk) begin
        if(rst_n == 0) begin
            state <= IDLE;
        end else begin
            state <= next_state;
        end
    end
    always @(*) begin
        next_state = state;
        case (state)
            IDLE: begin
                if (start) next_state = STORE_LLRS;
                else next_state = IDLE;
            end
            STORE_LLRS: begin
                if(mode == 2'd0 && cnt == 10'd7) next_state = WAIT_SYNDROME;
                else if(mode == 2'd1 && cnt == 10'd31) next_state = WAIT_SYNDROME;
                else if(mode == 2'd2 && cnt == 10'd127) next_state = WAIT_SYNDROME;
                else next_state = STORE_LLRS;
            end
            WAIT_SYNDROME: begin
                next_state = (syndrome_done && (S1 == 0 && S2 == 0 && S3 == 0 && S4 == 0 && S5 == 0 && S6 == 0 && S7 == 0 && S8 == 0)) ? NO_ERROR :
                            (syndrome_done) ?  WAIT_SIBMA : WAIT_SYNDROME;
            end
            WAIT_SIBMA: begin
                if ( SIBMA_1_done )
                    next_state = SEARCH;
                else
                    next_state = WAIT_SIBMA;
            end
            SEARCH: begin
                if(soft_decode) 
                    next_state = ((mode == 2'd0 && cnt == 10'd62) || (mode == 2'd1 && cnt == 10'd254) || (mode == 2'd2 && cnt == 10'd1022))?COMPARE:SEARCH;
                else
                    next_state = (p1_error_found == p1_num_errors)?HARD_OUTPUT:SEARCH;

            end
            COMPARE: begin
                next_state = OUTPUT;
            end
            OUTPUT: begin
                next_state = (cnt == number_of_final_output) ? DONE : OUTPUT;
            end
            HARD_OUTPUT: begin
                next_state = (cnt == p1_num_errors) ? DONE : HARD_OUTPUT;
            end

            NO_ERROR: begin
                next_state = DONE;
            end
            DONE: begin
                next_state = IDLE;
            end
        endcase
    end


    // counter
    always @(posedge clk) begin
        //if(rst_n == 0) begin
        //    cnt <= 10'd0;
        //end else begin
            cnt <= next_cnt;
        //end
    end
    always @(*) begin
        next_cnt = cnt;
        case (state)
            IDLE: next_cnt = (start) ? 10'd1 : 10'd0;
            STORE_LLRS: begin
                if(mode == 2'd0 && cnt == 10'd7) next_cnt = 10'd0;
                else if(mode == 2'd1 && cnt == 10'd31) next_cnt = 10'd0;
                else if(mode == 2'd2 && cnt == 10'd127) next_cnt = 10'd0;
                else next_cnt = cnt + 10'd1;
            end
            WAIT_SYNDROME: next_cnt = 10'd0;
            WAIT_SIBMA: next_cnt = 10'd0;
            SEARCH: begin
                // 改這裡，early stop for hard decode
                next_cnt = (next_state != SEARCH ) ? 1 : cnt + 10'd1;
            end
            OUTPUT: next_cnt = cnt + 10'd1;
            HARD_OUTPUT: next_cnt = cnt + 10'd1;
            
        endcase
    end



    // LLR buffer
    always @(posedge clk) begin
        //if(rst_n == 0) begin
        //    for(i = 0; i < 1024; i = i + 1) begin
        //        LLRS[i] <= 8'd0;
        //    end
        //end else begin
            for(i = 0; i < 1024; i = i + 1) begin
                LLRS[i] <= next_LLRS[i];
            end
        //end
    end
    always @(*) begin
        for(i = 0; i < 1024; i = i + 1) begin
            next_LLRS[i] = LLRS[i];
        end
        case (state)
            // IDLE: begin
            //     for(i = 0; i < 1024; i = i + 1) begin
            //         next_LLRS[i] = 8'd0;
            //     end
            //     if(start) begin
            //         next_LLRS[0] = LLR7;
            //         next_LLRS[1] = LLR6;
            //         next_LLRS[2] = LLR5;
            //         next_LLRS[3] = LLR4;
            //         next_LLRS[4] = LLR3;
            //         next_LLRS[5] = LLR2;
            //         next_LLRS[6] = LLR1;
            //         next_LLRS[7] = LLR0;
            //     end
            // end
            IDLE,STORE_LLRS: begin
                for(i = 1023; i > 7; i = i - 1) begin
                    next_LLRS[i] = LLRS[i-8];
                end
                next_LLRS[0] = LLR7;
                next_LLRS[1] = LLR6;
                next_LLRS[2] = LLR5;
                next_LLRS[3] = LLR4;
                next_LLRS[4] = LLR3;
                next_LLRS[5] = LLR2;
                next_LLRS[6] = LLR1;
                next_LLRS[7] = LLR0;
            end 
            // 在search cal時，每個cycle會shift一次
            // LLRS[0] 依序是r0、r1、r2、...
            SEARCH: begin
                for(i = 1; i < 1024; i = i + 1) begin
                    next_LLRS[i-1] = LLRS[i];
                end
                next_LLRS[1023] = 8'd0;
            end
        endcase
    end

    // min_idx registers
    always @(posedge clk) begin
        //if(rst_n == 0) begin
        //    min_idx1_r <= 10'd0;
        //    min_idx2_r <= 10'd0;
        //end else 
        if(syndrome_done) begin
            min_idx1_r <= min_idx1;
            min_idx2_r <= min_idx2;
        end
    end


   

    // chein search
    
    always @(posedge clk) begin
        //if(rst_n == 0) begin
        //    p1_r0 <= 10'd0; p1_r1 <= 10'd0; p1_r2 <= 10'd0; p1_r3 <= 10'd0; p1_r4 <= 10'd0;
        //    p2_r0 <= 10'd0; p2_r1 <= 10'd0; p2_r2 <= 10'd0; p2_r3 <= 10'd0; p2_r4 <= 10'd0;
        //    p3_r0 <= 10'd0; p3_r1 <= 10'd0; p3_r2 <= 10'd0; p3_r3 <= 10'd0; p3_r4 <= 10'd0;
        //    p4_r0 <= 10'd0; p4_r1 <= 10'd0; p4_r2 <= 10'd0; p4_r3 <= 10'd0; p4_r4 <= 10'd0;
        //end else begin
            p1_r0 <= next_p1_r0; p1_r1 <= next_p1_r1; p1_r2 <= next_p1_r2; p1_r3 <= next_p1_r3; p1_r4 <= next_p1_r4;
            p2_r0 <= next_p2_r0; p2_r1 <= next_p2_r1; p2_r2 <= next_p2_r2; p2_r3 <= next_p2_r3; p2_r4 <= next_p2_r4;
            p3_r0 <= next_p3_r0; p3_r1 <= next_p3_r1; p3_r2 <= next_p3_r2; p3_r3 <= next_p3_r3; p3_r4 <= next_p3_r4;
            p4_r0 <= next_p4_r0; p4_r1 <= next_p4_r1; p4_r2 <= next_p4_r2; p4_r3 <= next_p4_r3; p4_r4 <= next_p4_r4;

        //end
    end
    always @(*) begin
        next_p1_r0 = p1_r0; next_p1_r1 = p1_r1; next_p1_r2 = p1_r2; next_p1_r3 = p1_r3; next_p1_r4 = p1_r4;
        next_p2_r0 = p2_r0; next_p2_r1 = p2_r1; next_p2_r2 = p2_r2; next_p2_r3 = p2_r3; next_p2_r4 = p2_r4;
        next_p3_r0 = p3_r0; next_p3_r1 = p3_r1; next_p3_r2 = p3_r2; next_p3_r3 = p3_r3; next_p3_r4 = p3_r4;
        next_p4_r0 = p4_r0; next_p4_r1 = p4_r1; next_p4_r2 = p4_r2; next_p4_r3 = p4_r3; next_p4_r4 = p4_r4;

        case (state)
            WAIT_SIBMA: begin
                if ( SIBMA_1_done ) begin
                    next_p1_r0 = SIBMA_1_sigma0; next_p1_r1 = SIBMA_1_sigma1; next_p1_r2 = SIBMA_1_sigma2; next_p1_r3 = SIBMA_1_sigma3; next_p1_r4 = SIBMA_1_sigma4;
                    next_p2_r0 = SIBMA_2_sigma0; next_p2_r1 = SIBMA_2_sigma1; next_p2_r2 = SIBMA_2_sigma2; next_p2_r3 = SIBMA_2_sigma3; next_p2_r4 = SIBMA_2_sigma4;
                    next_p3_r0 = SIBMA_3_sigma0; next_p3_r1 = SIBMA_3_sigma1; next_p3_r2 = SIBMA_3_sigma2; next_p3_r3 = SIBMA_3_sigma3; next_p3_r4 = SIBMA_3_sigma4;
                    next_p4_r0 = SIBMA_4_sigma0; next_p4_r1 = SIBMA_4_sigma1; next_p4_r2 = SIBMA_4_sigma2; next_p4_r3 = SIBMA_4_sigma3; next_p4_r4 = SIBMA_4_sigma4;
                end
            end 
            SEARCH: begin
                next_p1_r0 = p1_r0;
                next_p2_r0 = p2_r0;
                next_p3_r0 = p3_r0;
                next_p4_r0 = p4_r0;

                next_p1_r1 = (mode == 2'd2) ? gf_10_p1_r1_mult_a1 : (mode == 2'd1) ? {2'b00, gf_8_p1_r1_mult_a1} : {4'b0000, gf_6_p1_r1_mult_a1};
                next_p2_r1 = (mode == 2'd2) ? gf_10_p2_r1_mult_a1 : (mode == 2'd1) ? {2'b00, gf_8_p2_r1_mult_a1} : {4'b0000, gf_6_p2_r1_mult_a1};
                next_p3_r1 = (mode == 2'd2) ? gf_10_p3_r1_mult_a1 : (mode == 2'd1) ? {2'b00, gf_8_p3_r1_mult_a1} : {4'b0000, gf_6_p3_r1_mult_a1};
                next_p4_r1 = (mode == 2'd2) ? gf_10_p4_r1_mult_a1 : (mode == 2'd1) ? {2'b00, gf_8_p4_r1_mult_a1} : {4'b0000, gf_6_p4_r1_mult_a1};

                next_p1_r2 = (mode == 2'd2) ? gf_10_p1_r2_mult_a2 : (mode == 2'd1) ? {2'b00, gf_8_p1_r2_mult_a2} : {4'b0000, gf_6_p1_r2_mult_a2};
                next_p2_r2 = (mode == 2'd2) ? gf_10_p2_r2_mult_a2 : (mode == 2'd1) ? {2'b00, gf_8_p2_r2_mult_a2} : {4'b0000, gf_6_p2_r2_mult_a2};
                next_p3_r2 = (mode == 2'd2) ? gf_10_p3_r2_mult_a2 : (mode == 2'd1) ? {2'b00, gf_8_p3_r2_mult_a2} : {4'b0000, gf_6_p3_r2_mult_a2};
                next_p4_r2 = (mode == 2'd2) ? gf_10_p4_r2_mult_a2 : (mode == 2'd1) ? {2'b00, gf_8_p4_r2_mult_a2} : {4'b0000, gf_6_p4_r2_mult_a2};

                next_p1_r3 = (mode == 2'd2) ? gf_10_p1_r3_mult_a3 : 10'd0;
                next_p2_r3 = (mode == 2'd2) ? gf_10_p2_r3_mult_a3 : 10'd0;
                next_p3_r3 = (mode == 2'd2) ? gf_10_p3_r3_mult_a3 : 10'd0;
                next_p4_r3 = (mode == 2'd2) ? gf_10_p4_r3_mult_a3 : 10'd0;

                next_p1_r4 = (mode == 2'd2) ? gf_10_p1_r4_mult_a4 : 10'd0;
                next_p2_r4 = (mode == 2'd2) ? gf_10_p2_r4_mult_a4 : 10'd0;
                next_p3_r4 = (mode == 2'd2) ? gf_10_p3_r4_mult_a4 : 10'd0;
                next_p4_r4 = (mode == 2'd2) ? gf_10_p4_r4_mult_a4 : 10'd0;
            end
        endcase
    end


    // number of error
    always @(posedge clk) begin
        //if(rst_n == 0) begin
        //    p1_num_errors <= 3'd0;
        //    p2_num_errors <= 3'd0;
        //    p3_num_errors <= 3'd0;
        //    p4_num_errors <= 3'd0;
        //    p1_error_found <= 3'd0;
        //    p2_error_found <= 3'd0;
        //    p3_error_found <= 3'd0;
        //    p4_error_found <= 3'd0;
        //end else begin
            p1_num_errors <= next_p1_num_errors;
            p2_num_errors <= next_p2_num_errors;
            p3_num_errors <= next_p3_num_errors;
            p4_num_errors <= next_p4_num_errors;
            p1_error_found <= next_p1_error_found;
            p2_error_found <= next_p2_error_found;
            p3_error_found <= next_p3_error_found;
            p4_error_found <= next_p4_error_found;
        //end
    end
    always @(*) begin
        next_p1_num_errors = p1_num_errors;
        next_p2_num_errors = p2_num_errors;
        next_p3_num_errors = p3_num_errors;
        next_p4_num_errors = p4_num_errors;
        next_p1_error_found = p1_error_found;
        next_p2_error_found = p2_error_found;
        next_p3_error_found = p3_error_found;
        next_p4_error_found = p4_error_found;
        case (state)
            IDLE: begin
                next_p1_num_errors = 3'd0;
                next_p2_num_errors = 3'd0;
                next_p3_num_errors = 3'd0;
                next_p4_num_errors = 3'd0;
                next_p1_error_found = 3'd0;
                next_p2_error_found = 3'd0;
                next_p3_error_found = 3'd0;
                next_p4_error_found = 3'd0;
            end
             WAIT_SIBMA: begin
                if ( SIBMA_1_done ) begin
                    /* next_p1_num_errors = (SIBMA_1_sigma4 != 0) ? 3'd4 :
                                         (SIBMA_1_sigma3 != 0) ? 3'd3 :
                                         (SIBMA_1_sigma2 != 0) ? 3'd2 :
                                         (SIBMA_1_sigma1 != 0) ? 3'd1 : 0;
                    next_p2_num_errors = (SIBMA_2_sigma4 != 0) ? 3'd4 :
                                         (SIBMA_2_sigma3 != 0) ? 3'd3 :
                                         (SIBMA_2_sigma2 != 0) ? 3'd2 :
                                         (SIBMA_2_sigma1 != 0) ? 3'd1 : 0;
                    next_p3_num_errors = (SIBMA_3_sigma4 != 0) ? 3'd4 :
                                         (SIBMA_3_sigma3 != 0) ? 3'd3 :
                                         (SIBMA_3_sigma2 != 0) ? 3'd2 :
                                         (SIBMA_3_sigma1 != 0) ? 3'd1 : 0;
                    next_p4_num_errors = (SIBMA_4_sigma4 != 0) ? 3'd4 :
                                         (SIBMA_4_sigma3 != 0) ? 3'd3 :
                                         (SIBMA_4_sigma2 != 0) ? 3'd2 :
                                         (SIBMA_4_sigma1 != 0) ? 3'd1 : 0; */
                    next_p1_num_errors = SIBMA_1_degree;
                    next_p2_num_errors = SIBMA_2_degree;
                    next_p3_num_errors = SIBMA_3_degree;
                    next_p4_num_errors = SIBMA_4_degree;
                    next_p1_error_found = 3'd0;
                    next_p2_error_found = 3'd0;
                    next_p3_error_found = 3'd0;
                    next_p4_error_found = 3'd0;
                end
             end
             SEARCH: begin
                if (p1_sum == 0) begin
                    next_p1_error_found = p1_error_found + 3'd1;
                end
                if (p2_sum == 0) begin
                    next_p2_error_found = p2_error_found + 3'd1;
                end
                if (p3_sum == 0) begin
                    next_p3_error_found = p3_error_found + 3'd1;
                end
                if (p4_sum == 0) begin
                    next_p4_error_found = p4_error_found + 3'd1;
                end
             end
        endcase
    end

    always @(posedge clk) begin
        //if(rst_n == 0) begin
        //    correlation_1 <= 10'd0;
        //    correlation_2 <= 10'd0;
        //    correlation_3 <= 10'd0;
        //    correlation_4 <= 10'd0;
        //    for(i = 0; i < 6; i = i + 1) begin
        //        output_buffer_1[i] <= 10'd0;
        //        output_buffer_2[i] <= 10'd0;
        //        output_buffer_3[i] <= 10'd0;
        //        output_buffer_4[i] <= 10'd0;
        //    end
        //end else begin
            correlation_1 <= next_correlation_1;
            correlation_2 <= next_correlation_2;
            correlation_3 <= next_correlation_3;
            correlation_4 <= next_correlation_4;
            for(i = 0; i < 6; i = i + 1) begin
                output_buffer_1[i] <= next_output_buffer_1[i];
                output_buffer_2[i] <= next_output_buffer_2[i];
                output_buffer_3[i] <= next_output_buffer_3[i];
                output_buffer_4[i] <= next_output_buffer_4[i];
            end
        //end
    end
    always @(*) begin
        next_correlation_1 = correlation_1;
        next_correlation_2 = correlation_2;
        next_correlation_3 = correlation_3;
        next_correlation_4 = correlation_4;
        for(i = 0; i < 6; i = i + 1) begin
            next_output_buffer_1[i] = output_buffer_1[i];
            next_output_buffer_2[i] = output_buffer_2[i];
            next_output_buffer_3[i] = output_buffer_3[i];
            next_output_buffer_4[i] = output_buffer_4[i];
        end
        case (state)
            IDLE: begin
                next_correlation_1 = 0;
                next_correlation_2 = 0;
                next_correlation_3 = 0;
                next_correlation_4 = 0;
                for(i = 0; i < 6; i = i + 1) begin
                    next_output_buffer_1[i] = 10'd0;
                    next_output_buffer_2[i] = 10'd0;
                    next_output_buffer_3[i] = 10'd0;
                    next_output_buffer_4[i] = 10'd0;
                end
            end
            SEARCH: begin
                // pattern 1
                if (p1_sum == 0) begin
                    next_correlation_1 = correlation_1 + current_LLR_value;

                    // shift in output buffer
                    for(i = 5; i > 0; i = i - 1) begin
                        next_output_buffer_1[i] = output_buffer_1[i-1];
                    end
                    next_output_buffer_1[0] = cnt;
                end
                // pattern 2
                if ((p2_sum == 0) ^ (cnt == min_idx1_r)) begin
                    next_correlation_2 = correlation_2 + current_LLR_value;
                    // shift in output buffer
                    for(i = 5; i > 0; i = i - 1) begin
                        next_output_buffer_2[i] = output_buffer_2[i-1];
                    end
                    next_output_buffer_2[0] = cnt;
                end
                // pattern 3
                if ((p3_sum == 0) ^ (cnt == min_idx2_r)) begin
                    next_correlation_3 = correlation_3 + current_LLR_value;
                    // shift in output buffer
                    for(i = 5; i > 0; i = i - 1) begin
                        next_output_buffer_3[i] = output_buffer_3[i-1];
                    end
                    next_output_buffer_3[0] = cnt;
                end
                // pattern 4
                if ((p4_sum == 0) ^ (cnt == min_idx1_r || cnt == min_idx2_r)) begin
                    next_correlation_4 = correlation_4 + current_LLR_value;
                    // shift in output buffer
                    for(i = 5; i > 0; i = i - 1) begin
                        next_output_buffer_4[i] = output_buffer_4[i-1];
                    end
                    next_output_buffer_4[0] = cnt;
                end
            end 
            DONE: begin
                next_correlation_1 = 0;
                next_correlation_2 = 0;
                next_correlation_3 = 0;
                next_correlation_4 = 0;
            end
        endcase
    end

    // output
    always @(posedge clk) begin
        //if(rst_n == 0) begin
        //    final_output_pattern_id <= 2'd0;
        //    number_of_final_output <= 3'd0;
        //end else begin
            final_output_pattern_id <= next_final_output_pattern_id;
            number_of_final_output <= next_number_of_final_output;
        //end
    end
    always @(*) begin
        next_final_output_pattern_id = final_output_pattern_id;
        next_number_of_final_output = number_of_final_output;
        if(state == COMPARE) begin
            if((correlation_1 <= correlation_2 || p2_error_found != p2_num_errors) && (correlation_1 <= correlation_3 || p3_error_found != p3_num_errors) && (correlation_1 <= correlation_4 ||  p4_error_found != p4_num_errors) && (p1_error_found == p1_num_errors)) begin
                next_final_output_pattern_id = 3'd1;
                next_number_of_final_output = p1_num_errors;
            end else if((correlation_2 <= correlation_1 || p1_error_found != p1_num_errors) && (correlation_2 <= correlation_3 || p3_error_found != p3_num_errors ) && (correlation_2 <= correlation_4 ||  p4_error_found != p4_num_errors ) && (p2_error_found == p2_num_errors)) begin
                next_final_output_pattern_id = 3'd2;
                next_number_of_final_output = p2_num_errors + 1; // for min_idx1
            end else if((correlation_3 <= correlation_1 ||  p1_error_found != p1_num_errors) && (correlation_3 <= correlation_2 ||  p2_error_found != p2_num_errors) && (correlation_3 <= correlation_4 ||  p4_error_found != p4_num_errors) && (p3_error_found == p3_num_errors)) begin
                next_final_output_pattern_id = 3'd3;
                next_number_of_final_output = p3_num_errors + 1; // for min_idx2
            end else begin
                next_final_output_pattern_id = 3'd4;
                next_number_of_final_output = p4_num_errors + 2; // for min_idx1 and min_idx2
            end
        end
        else if(state == IDLE) begin
            next_final_output_pattern_id = 3'd0;
            next_number_of_final_output = 3'd0;
        end
    end



    always @(*) begin
        error_pos_w = 0;
        if(state == OUTPUT) begin
            case (final_output_pattern_id) 
                3'd1: begin
                    error_pos_w = output_buffer_1[number_of_final_output - cnt];
                end
                3'd2: begin
                    error_pos_w = output_buffer_2[number_of_final_output -cnt];
                end
                3'd3: begin
                    error_pos_w = output_buffer_3[number_of_final_output -cnt];
                end
                3'd4: begin
                    error_pos_w = output_buffer_4[number_of_final_output -cnt];
                end
            endcase
        end 
        else if(state == HARD_OUTPUT) begin
            error_pos_w = output_buffer_1[p1_num_errors - cnt];
        end
        else if(state == NO_ERROR) begin
            error_pos_w = 10'd1023; // no error
        end
        else begin
            error_pos_w = 10'd0;
        end
    end
    assign done_w = (state == DONE) ? 1'b1 : 1'b0;
    assign valid_w = (state == OUTPUT || state == HARD_OUTPUT || state == NO_ERROR) ? 1'b1 : 1'b0;


    always @(posedge clk ) begin
        if(rst_n == 0) begin
            done_r <= 1'b0;
            valid_r <= 1'b0;
            error_pos_r <= 10'd0;
        end else begin
            done_r <= done_w;
            valid_r <= valid_w;
            error_pos_r <= error_pos_w;
        end
    end

    assign done = done_r;
    assign valid = valid_r;
    assign error_pos = error_pos_r;



    // mul
    gf_6_mul u_mul0 (
        .a(p1_r1[5:0]),
        .b(6'b100001),
        .c(gf_6_p1_r1_mult_a1)
    );
    gf_6_mul u_mul1 (
        .a(p2_r1[5:0]),
        .b(6'b100001),
        .c(gf_6_p2_r1_mult_a1)
    );
    gf_6_mul u_mul2 (
        .a(p3_r1[5:0]),
        .b(6'b100001),
        .c(gf_6_p3_r1_mult_a1)
    );
    gf_6_mul u_mul3 (
        .a(p4_r1[5:0]),
        .b(6'b100001),
        .c(gf_6_p4_r1_mult_a1)
    );
    gf_6_mul u_mul4 (
        .a(p1_r2[5:0]),
        .b(6'b110001),
        .c(gf_6_p1_r2_mult_a2)
    );
    gf_6_mul u_mul5 (
        .a(p2_r2[5:0]),
        .b(6'b110001),
        .c(gf_6_p2_r2_mult_a2)
    );
    gf_6_mul u_mul6 (
        .a(p3_r2[5:0]),
        .b(6'b110001),
        .c(gf_6_p3_r2_mult_a2)
    );
    gf_6_mul u_mul7 (
        .a(p4_r2[5:0]),
        .b(6'b110001),
        .c(gf_6_p4_r2_mult_a2)
    );
    
    gf_8_mul u_mul8 (
        .a(p1_r1[7:0]),
        .b(8'b10001110),
        .c(gf_8_p1_r1_mult_a1)
    );
    gf_8_mul u_mul9 (
        .a(p2_r1[7:0]),
        .b(8'b10001110),
        .c(gf_8_p2_r1_mult_a1)
    );
    gf_8_mul u_mul10 (
        .a(p3_r1[7:0]),
        .b(8'b10001110),
        .c(gf_8_p3_r1_mult_a1)
    );
    gf_8_mul u_mul11 (
        .a(p4_r1[7:0]),
        .b(8'b10001110),
        .c(gf_8_p4_r1_mult_a1)
    );
    gf_8_mul u_mul12 (
        .a(p1_r2[7:0]),
        .b(8'b01000111),
        .c(gf_8_p1_r2_mult_a2)
    );
    gf_8_mul u_mul13 (
        .a(p2_r2[7:0]),
        .b(8'b01000111),
        .c(gf_8_p2_r2_mult_a2)
    );
    gf_8_mul u_mul14 (
        .a(p3_r2[7:0]),
        .b(8'b01000111),
        .c(gf_8_p3_r2_mult_a2)
    );
    gf_8_mul u_mul15 (
        .a(p4_r2[7:0]),
        .b(8'b01000111),
        .c(gf_8_p4_r2_mult_a2)
    );

    gf_10_mul u_mul16 (
        .a(p1_r1),
        .b(10'b1000000100),
        .c(gf_10_p1_r1_mult_a1)
    );
    gf_10_mul u_mul17 (
        .a(p2_r1),
        .b(10'b1000000100),
        .c(gf_10_p2_r1_mult_a1)
    );
    gf_10_mul u_mul18 (
        .a(p3_r1),
        .b(10'b1000000100),
        .c(gf_10_p3_r1_mult_a1)
    );
    gf_10_mul u_mul19 (
        .a(p4_r1),
        .b(10'b1000000100),
        .c(gf_10_p4_r1_mult_a1)
    );
    gf_10_mul u_mul20 (
        .a(p1_r2),
        .b(10'b0100000010),
        .c(gf_10_p1_r2_mult_a2)
    );
    gf_10_mul u_mul21 (
        .a(p2_r2),
        .b(10'b0100000010),
        .c(gf_10_p2_r2_mult_a2)
    );
    gf_10_mul u_mul22 (
        .a(p3_r2),
        .b(10'b0100000010),
        .c(gf_10_p3_r2_mult_a2)
    );
    gf_10_mul u_mul23 (
        .a(p4_r2),
        .b(10'b0100000010),
        .c(gf_10_p4_r2_mult_a2)
    );
    gf_10_mul u_mul24 (
        .a(p1_r3),
        .b(10'b0010000001),
        .c(gf_10_p1_r3_mult_a3)
    );
    gf_10_mul u_mul25 (
        .a(p2_r3),
        .b(10'b0010000001),
        .c(gf_10_p2_r3_mult_a3)
    );
    gf_10_mul u_mul26 (
        .a(p3_r3),
        .b(10'b0010000001),
        .c(gf_10_p3_r3_mult_a3)
    );
    gf_10_mul u_mul27 (
        .a(p4_r3),
        .b(10'b0010000001),
        .c(gf_10_p4_r3_mult_a3)
    );
    gf_10_mul u_mul28 (
        .a(p1_r4),
        .b(10'b1001000100),
        .c(gf_10_p1_r4_mult_a4)
    );
    gf_10_mul u_mul29 (
        .a(p2_r4),
        .b(10'b1001000100),
        .c(gf_10_p2_r4_mult_a4)
    );
    gf_10_mul u_mul30 (
        .a(p3_r4),
        .b(10'b1001000100),
        .c(gf_10_p3_r4_mult_a4)
    );
    gf_10_mul u_mul31 (
        .a(p4_r4),
        .b(10'b1001000100),
        .c(gf_10_p4_r4_mult_a4)
    );
    


endmodule

/// ==============================
///  Appendix
///   output_buffer: [53|44|43|X|X|X] (decending order)
///   number_of_final_output: 2 + 1
///   in output state: cnt = 1 ~ 3 (number_of_final_output)
///   error_pos shoud be: output_buffer_3[number_of_final_output - cnt]
/// ==============================