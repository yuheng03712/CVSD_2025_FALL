module SIBMA (
    input wire clk,
    input wire rst_n,

    input wire [1:0] mode,
    input wire start,
    input wire [9:0] S1,
    input wire [9:0] S2,
    input wire [9:0] S3,
    input wire [9:0] S4,
    input wire [9:0] S5,
    input wire [9:0] S6,
    input wire [9:0] S7,
    input wire [9:0] S8,

    output wire valid,
    //output wire fail,
    output wire [9:0] sigma0, // x^0
    output wire [9:0] sigma1, // x^1
    output wire [9:0] sigma2, // x^2
    output wire [9:0] sigma3,  // x^3
    output wire [9:0] sigma4,   // x^4

    output wire [2:0] degree
);
    // FSM
    parameter  IDLE = 2'd0;
    parameter  CAL = 2'd1;
    parameter  DONE = 2'd2;
    reg [1:0] state, next_state;

    // counter
    reg [2:0] i_cnt, next_i_cnt;
    reg [2:0] j_cnt, next_j_cnt;

    // input registers
    reg [9:0] S1_r, S2_r, S3_r, S4_r;
    reg [9:0] S5_r, S6_r, S7_r, S8_r;

    
    
    

    // SIBMA
    //wire [2:0] capability_t = (mode == 2'd2) ? 3'd4 : 3'd2;
    reg [9:0] delta_i_plus_1, next_delta_i_plus_1;
    reg [9:0] delta_i, next_delta_i;
    reg [9:0] sigma_i_minus_1 [4:0];
    reg [9:0] next_sigma_i_minus_1 [4:0];
    reg [9:0] sigma_i [4:0];
    reg [9:0] next_sigma_i [4:0];
    reg [5:0] D, next_D;
    reg [9:0] tau [4:0];
    reg [9:0] next_tau [4:0];
    reg [9:0] sigma, next_sigma;

    //assign fail = (state == DONE)? ( D > capability_t) : 1'b0;

    // for calculation elements
    reg  [9:0] gf_10_mul_1_a, gf_10_mul_1_b;
    wire [9:0] gf_10_mul_1_c;
    reg  [9:0] gf_10_mul_2_a, gf_10_mul_2_b;
    wire [9:0] gf_10_mul_2_c;
    reg  [9:0] gf_10_mul_3_a, gf_10_mul_3_b;
    wire [9:0] gf_10_mul_3_c;
    reg  [9:0] gf_10_add_1_a, gf_10_add_1_b;
    wire [9:0] gf_10_add_1_c;
    reg  [9:0] gf_10_add_2_a, gf_10_add_2_b;
    wire [9:0] gf_10_add_2_c;

    reg  [7:0] gf_8_mul_1_a, gf_8_mul_1_b;
    wire [7:0] gf_8_mul_1_c;
    reg  [7:0] gf_8_mul_2_a, gf_8_mul_2_b;
    wire [7:0] gf_8_mul_2_c;
    reg  [7:0] gf_8_mul_3_a, gf_8_mul_3_b;
    wire [7:0] gf_8_mul_3_c;
    reg  [7:0] gf_8_add_1_a, gf_8_add_1_b;
    wire [7:0] gf_8_add_1_c;
    reg  [7:0] gf_8_add_2_a, gf_8_add_2_b;
    wire [7:0] gf_8_add_2_c;

    reg  [5:0] gf_6_mul_1_a, gf_6_mul_1_b;
    wire [5:0] gf_6_mul_1_c;
    reg  [5:0] gf_6_mul_2_a, gf_6_mul_2_b;
    wire [5:0] gf_6_mul_2_c;
    reg  [5:0] gf_6_mul_3_a, gf_6_mul_3_b;
    wire [5:0] gf_6_mul_3_c;
    reg  [5:0] gf_6_add_1_a, gf_6_add_1_b;
    wire [5:0] gf_6_add_1_c;
    reg  [5:0] gf_6_add_2_a, gf_6_add_2_b;
    wire [5:0] gf_6_add_2_c;

    // FSM
    always @(posedge clk) begin
        if(rst_n == 0) state <= IDLE;
        else state <= next_state;
    end
    always @(*) begin
        next_state = state;
        case(state)
            IDLE: begin
                if(start) next_state = CAL;
                else next_state = IDLE;
            end
            CAL: begin
                next_state = CAL;
                if(mode == 2'd0 || mode == 2'd1) begin
                    if(i_cnt == 3'd3 && j_cnt == 3'd4) next_state = DONE;
                end
                else begin
                    if(i_cnt == 3'd7 && j_cnt == 3'd6) next_state = DONE;
                end
            end
            DONE: begin
                next_state = IDLE;
            end
        endcase
    end


    // counter
    always @(posedge clk ) begin
        //if(rst_n == 0) begin
        //    i_cnt <= 3'd0;
        //    j_cnt <= 3'd0;
        //end
        //else begin
            i_cnt <= next_i_cnt;
            j_cnt <= next_j_cnt;
        //end
    end
    always @(*) begin
        next_i_cnt = i_cnt;
        next_j_cnt = j_cnt;
        case (state)
            IDLE: begin
                next_i_cnt = 3'd0;
                next_j_cnt = 3'd0;
            end
            CAL: begin
                if(mode == 2'd0 || mode == 2'd1) begin
                    next_i_cnt = (j_cnt == 3'd4) ? i_cnt + 3'd1 : i_cnt;
                    next_j_cnt = (j_cnt == 3'd4) ? 3'd0 : j_cnt + 3'd1;
                end
                else begin
                    next_i_cnt = (j_cnt == 3'd6) ? i_cnt + 3'd1 : i_cnt;
                    next_j_cnt = (j_cnt == 3'd6) ? 3'd0 : j_cnt + 3'd1;
                end
            end
            DONE: begin
                next_i_cnt = 0;
                next_j_cnt = 0;
            end 
        endcase
    end
    // input registers
    always @(posedge clk ) begin
        //if(rst_n == 0) begin
        //    S1_r <= 0;
        //    S2_r <= 0;
        //    S3_r <= 0;
        //    S4_r <= 0;
        //    S5_r <= 0;
        //    S6_r <= 0;
        //    S7_r <= 0;
        //    S8_r <= 0;
        //end
        //else 
        if(state == IDLE && start) begin
            S1_r <= S1;
            S2_r <= S2;
            S3_r <= S3;
            S4_r <= S4;
            S5_r <= S5;
            S6_r <= S6;
            S7_r <= S7;
            S8_r <= S8;
        end
    end

    // Serial Inverse-free Berlekamp-Massey Algorithm (SIBMA)
    always @(posedge clk ) begin
        //if(rst_n == 0) begin
        //    delta_i_plus_1 <= 0;
        //    delta_i <= 0;
        //    sigma_i_minus_1[0] <= 10'd1; // σ0 = 1
        //    sigma_i_minus_1[1] <= 0;
        //    sigma_i_minus_1[2] <= 0;
        //    sigma_i_minus_1[3] <= 0;
        //    sigma_i_minus_1[4] <= 0;
        //    sigma_i[0] <= 0;
        //    sigma_i[1] <= 0;
        //    sigma_i[2] <= 0;
        //    sigma_i[3] <= 0;
        //    sigma_i[4] <= 0;
        //    D <= 0;
        //    tau[0] <= 10'd1; // τ0 = 1
        //    tau[1] <= 0;
        //    tau[2] <= 0;
        //    tau[3] <= 0;
        //    tau[4] <= 0;
        //    sigma <= 1;
        //end
        //else begin
            delta_i_plus_1 <= next_delta_i_plus_1;
            delta_i <= next_delta_i;
            sigma_i_minus_1[0] <= next_sigma_i_minus_1[0];
            sigma_i_minus_1[1] <= next_sigma_i_minus_1[1];
            sigma_i_minus_1[2] <= next_sigma_i_minus_1[2];
            sigma_i_minus_1[3] <= next_sigma_i_minus_1[3];
            sigma_i_minus_1[4] <= next_sigma_i_minus_1[4];
            sigma_i[0] <= next_sigma_i[0];
            sigma_i[1] <= next_sigma_i[1];
            sigma_i[2] <= next_sigma_i[2];
            sigma_i[3] <= next_sigma_i[3];
            sigma_i[4] <= next_sigma_i[4];
            D <= next_D;
            tau[0] <= next_tau[0];
            tau[1] <= next_tau[1];
            tau[2] <= next_tau[2];
            tau[3] <= next_tau[3];
            tau[4] <= next_tau[4];
            sigma <= next_sigma;
        //end
    end
    always @(*) begin
        next_delta_i_plus_1 = delta_i_plus_1;
        next_delta_i = delta_i;
        next_sigma_i_minus_1[0] = sigma_i_minus_1[0];
        next_sigma_i_minus_1[1] = sigma_i_minus_1[1];
        next_sigma_i_minus_1[2] = sigma_i_minus_1[2];
        next_sigma_i_minus_1[3] = sigma_i_minus_1[3];
        next_sigma_i_minus_1[4] = sigma_i_minus_1[4];
        next_sigma_i[0] = sigma_i[0];
        next_sigma_i[1] = sigma_i[1];
        next_sigma_i[2] = sigma_i[2];
        next_sigma_i[3] = sigma_i[3];
        next_sigma_i[4] = sigma_i[4];
        next_D = D;
        next_tau[0] = tau[0];
        next_tau[1] = tau[1];
        next_tau[2] = tau[2];
        next_tau[3] = tau[3];
        next_tau[4] = tau[4];
        next_sigma = sigma;
        case (state)
            IDLE: begin
                next_delta_i_plus_1 = 0;
                next_delta_i = (start) ? S1 : 0; // delta(0) = S1
                next_sigma_i_minus_1[0] = 10'd1; // σ0 = 1
                next_sigma_i_minus_1[1] = 0;
                next_sigma_i_minus_1[2] = 0;
                next_sigma_i_minus_1[3] = 0;
                next_sigma_i_minus_1[4] = 0;
                next_sigma_i[0] = 0;
                next_sigma_i[1] = 0;
                next_sigma_i[2] = 0;
                next_sigma_i[3] = 0;
                next_sigma_i[4] = 0;
                next_D = 0;
                next_tau[0] = 10'd1; // τ0 = 1
                next_tau[1] = 0;
                next_tau[2] = 0;
                next_tau[3] = 0;
                next_tau[4] = 0;
                next_sigma = 1;
            end 
            CAL: begin
                case (j_cnt)
                    3'd0: begin
                        next_delta_i_plus_1 = 0;
                        next_sigma_i[0] = (mode == 2'd2) ? gf_10_mul_1_c : 
                                          (mode == 2'd1) ? gf_8_mul_1_c : gf_6_mul_1_c;
                    end 
                    3'd1: begin
                        next_delta_i_plus_1 = (mode == 2'd2) ? gf_10_mul_1_c : 
                                              (mode == 2'd1) ? gf_8_mul_1_c : gf_6_mul_1_c;
                        next_sigma_i[1] = (mode == 2'd2) ? gf_10_add_1_c :
                                            (mode == 2'd1) ? gf_8_add_1_c : gf_6_add_1_c;
                    end
                    3'd2: begin
                        next_delta_i_plus_1 = (mode == 2'd2) ? gf_10_add_1_c : 
                                              (mode == 2'd1) ? gf_8_add_1_c : gf_6_add_1_c;
                        next_sigma_i[2] = (mode == 2'd2) ? gf_10_add_2_c :
                                            (mode == 2'd1) ? gf_8_add_2_c : gf_6_add_2_c;
                    end
                    3'd3: begin
                        next_delta_i_plus_1 = (mode == 2'd2) ? gf_10_add_1_c : 
                                              (mode == 2'd1) ? gf_8_add_1_c : gf_6_add_1_c;
                        next_sigma_i[3] = (mode == 2'd2) ? gf_10_add_2_c :
                                            (mode == 2'd1) ? gf_8_add_2_c : gf_6_add_2_c;
                    end
                    3'd4: begin
                        if(mode == 2'd0 || mode == 2'd1) begin
                            next_delta_i_plus_1 = 0;
                            next_delta_i = delta_i_plus_1;
                        
                            next_sigma_i_minus_1[0] = sigma_i[0];
                            next_sigma_i_minus_1[1] = sigma_i[1];
                            next_sigma_i_minus_1[2] = sigma_i[2];
                            next_sigma_i_minus_1[3] = sigma_i[3];
                            next_sigma_i_minus_1[4] = sigma_i[4];
                        

                            if(delta_i == 0 || (D << 1) >= (i_cnt + 1)) begin
                                next_D = D;
                                next_sigma = sigma;

                                // left shift tau
                                next_tau[0] = 0;
                                next_tau[1] = tau[0];
                                next_tau[2] = tau[1];
                                next_tau[3] = tau[2];
                                next_tau[4] = tau[3];
                            end
                            else begin
                                next_D = (i_cnt) + 1 - D;
                                next_sigma = delta_i;


                                next_tau[0] = sigma_i_minus_1[0];
                                next_tau[1] = sigma_i_minus_1[1];
                                next_tau[2] = sigma_i_minus_1[2];
                                next_tau[3] = sigma_i_minus_1[3];
                                next_tau[4] = sigma_i_minus_1[4];
                            end
                        end
                        else begin
                            next_delta_i_plus_1 = gf_10_add_1_c;
                            next_sigma_i[4] = gf_10_add_2_c;
                        end
                    end
                    3'd5: begin
                        next_delta_i_plus_1 = gf_10_add_1_c;

                    end
                    3'd6: begin
                        next_delta_i_plus_1 = 0;
                        next_delta_i = delta_i_plus_1;
                        
                        next_sigma_i_minus_1[0] = sigma_i[0];
                        next_sigma_i_minus_1[1] = sigma_i[1];
                        next_sigma_i_minus_1[2] = sigma_i[2];
                        next_sigma_i_minus_1[3] = sigma_i[3];
                        next_sigma_i_minus_1[4] = sigma_i[4];
                        

                        if(delta_i == 0 || (D << 1) >= (i_cnt + 1)) begin
                            next_D = D;
                            next_sigma = sigma;

                            // left shift tau
                            next_tau[0] = 0;
                            next_tau[1] = tau[0];
                            next_tau[2] = tau[1];
                            next_tau[3] = tau[2];
                            next_tau[4] = tau[3];
                        end
                        else begin
                            next_D = (i_cnt) + 1 - D;
                            next_sigma = delta_i;


                            next_tau[0] = sigma_i_minus_1[0];
                            next_tau[1] = sigma_i_minus_1[1];
                            next_tau[2] = sigma_i_minus_1[2];
                            next_tau[3] = sigma_i_minus_1[3];
                            next_tau[4] = sigma_i_minus_1[4];
                        end
                    end
                endcase

            end
        endcase
    end
    // calculation elements
    always @(*) begin
        gf_10_mul_1_a = 0;
        gf_10_mul_1_b = 0;
        gf_10_mul_2_a = 0;
        gf_10_mul_2_b = 0;
        gf_10_mul_3_a = 0;
        gf_10_mul_3_b = 0;
        gf_10_add_1_a = 0;
        gf_10_add_1_b = 0;
        gf_10_add_2_a = 0;
        gf_10_add_2_b = 0;

        gf_8_mul_1_a = 0;
        gf_8_mul_1_b = 0;
        gf_8_mul_2_a = 0;
        gf_8_mul_2_b = 0;
        gf_8_mul_3_a = 0;
        gf_8_mul_3_b = 0;
        gf_8_add_1_a = 0;
        gf_8_add_1_b = 0;
        gf_8_add_2_a = 0;
        gf_8_add_2_b = 0;

        gf_6_mul_1_a = 0;
        gf_6_mul_1_b = 0;
        gf_6_mul_2_a = 0;
        gf_6_mul_2_b = 0;
        gf_6_mul_3_a = 0;
        gf_6_mul_3_b = 0;
        gf_6_add_1_a = 0;
        gf_6_add_1_b = 0;
        gf_6_add_2_a = 0;
        gf_6_add_2_b = 0;

        if(state == CAL) begin
            case (j_cnt)
                3'd0: begin
                    gf_10_mul_1_a =  sigma                   ;
                    gf_10_mul_1_b =  sigma_i_minus_1[0]      ;
                    gf_8_mul_1_a =   sigma[7:0]              ;
                    gf_8_mul_1_b =   sigma_i_minus_1[0][7:0] ;
                    gf_6_mul_1_a =   sigma[5:0]              ;
                    gf_6_mul_1_b =   sigma_i_minus_1[0][5:0] ;
                end
                3'd1: begin
                    // use S_(i+2)
                    gf_10_mul_1_a = (i_cnt == 3'd0) ? S2_r : 
                              (i_cnt == 3'd1) ? S3_r :
                              (i_cnt == 3'd2) ? S4_r :
                              (i_cnt == 3'd3) ? S5_r :
                              (i_cnt == 3'd4) ? S6_r :
                              (i_cnt == 3'd5) ? S7_r :
                              (i_cnt == 3'd6) ? S8_r :
                                                0 ;
                    gf_10_mul_1_b = sigma_i[0];
                    gf_10_mul_2_a = sigma;
                    gf_10_mul_2_b = sigma_i_minus_1[1];
                    gf_10_mul_3_a = delta_i;
                    gf_10_mul_3_b = tau[0];
                    gf_10_add_1_a = gf_10_mul_2_c;
                    gf_10_add_1_b = gf_10_mul_3_c;


                    gf_8_mul_1_a = (i_cnt == 3'd0) ? S2_r[7:0] : 
                              (i_cnt == 3'd1) ? S3_r[7:0] :
                              (i_cnt == 3'd2) ? S4_r[7:0] :
                              (i_cnt == 3'd3) ? S5_r[7:0] :
                              (i_cnt == 3'd4) ? S6_r[7:0] :
                              (i_cnt == 3'd5) ? S7_r[7:0] :
                              (i_cnt == 3'd6) ? S8_r[7:0] :
                                                0 ;
                    gf_8_mul_1_b = sigma_i[0][7:0];
                    gf_8_mul_2_a = sigma[7:0];
                    gf_8_mul_2_b = sigma_i_minus_1[1][7:0];
                    gf_8_mul_3_a = delta_i[7:0];
                    gf_8_mul_3_b = tau[0][7:0];
                    gf_8_add_1_a = gf_8_mul_2_c;
                    gf_8_add_1_b = gf_8_mul_3_c;

                    gf_6_mul_1_a = (i_cnt == 3'd0) ? S2_r[5:0] : 
                              (i_cnt == 3'd1) ? S3_r[5:0] :
                              (i_cnt == 3'd2) ? S4_r[5:0] :
                              (i_cnt == 3'd3) ? S5_r[5:0] :
                              (i_cnt == 3'd4) ? S6_r[5:0] :
                              (i_cnt == 3'd5) ? S7_r[5:0] :
                              (i_cnt == 3'd6) ? S8_r[5:0] :
                                                0 ;
                    gf_6_mul_1_b = sigma_i[0][5:0];
                    gf_6_mul_2_a = sigma[5:0];
                    gf_6_mul_2_b = sigma_i_minus_1[1][5:0];
                    gf_6_mul_3_a = delta_i[5:0];
                    gf_6_mul_3_b = tau[0][5:0];
                    gf_6_add_1_a = gf_6_mul_2_c;
                    gf_6_add_1_b = gf_6_mul_3_c;
                end
                3'd2: begin
                    // use S_(i+1)
                    gf_10_mul_1_a = (i_cnt == 3'd0) ? S1_r : 
                              (i_cnt == 3'd1) ? S2_r :
                              (i_cnt == 3'd2) ? S3_r :
                              (i_cnt == 3'd3) ? S4_r :
                              (i_cnt == 3'd4) ? S5_r :
                              (i_cnt == 3'd5) ? S6_r :
                              (i_cnt == 3'd6) ? S7_r :
                              (i_cnt == 3'd7) ? S8_r :
                                                0 ;
                    gf_10_mul_1_b = sigma_i[1];
                    gf_10_mul_2_a = sigma;
                    gf_10_mul_2_b = sigma_i_minus_1[2];
                    gf_10_mul_3_a = delta_i;
                    gf_10_mul_3_b = tau[1];
                    gf_10_add_1_a = delta_i_plus_1;
                    gf_10_add_1_b = gf_10_mul_1_c;
                    gf_10_add_2_a = gf_10_mul_2_c;
                    gf_10_add_2_b = gf_10_mul_3_c;

                    gf_8_mul_1_a = (i_cnt == 3'd0) ? S1_r[7:0] : 
                              (i_cnt == 3'd1) ? S2_r[7:0] :
                              (i_cnt == 3'd2) ? S3_r[7:0] :
                              (i_cnt == 3'd3) ? S4_r[7:0] :
                              (i_cnt == 3'd4) ? S5_r[7:0] :
                              (i_cnt == 3'd5) ? S6_r[7:0] :
                              (i_cnt == 3'd6) ? S7_r[7:0] :
                              (i_cnt == 3'd7) ? S8_r[7:0] :
                                                0 ;
                    gf_8_mul_1_b = sigma_i[1][7:0];
                    gf_8_mul_2_a = sigma[7:0];
                    gf_8_mul_2_b = sigma_i_minus_1[2][7:0];
                    gf_8_mul_3_a = delta_i[7:0];
                    gf_8_mul_3_b = tau[1][7:0];
                    gf_8_add_1_a = delta_i_plus_1[7:0];
                    gf_8_add_1_b = gf_8_mul_1_c;
                    gf_8_add_2_a = gf_8_mul_2_c;
                    gf_8_add_2_b = gf_8_mul_3_c;

                    gf_6_mul_1_a = (i_cnt == 3'd0) ? S1_r[5:0] : 
                              (i_cnt == 3'd1) ? S2_r[5:0] :
                              (i_cnt == 3'd2) ? S3_r[5:0] :
                              (i_cnt == 3'd3) ? S4_r[5:0] :
                              (i_cnt == 3'd4) ? S5_r[5:0] :
                              (i_cnt == 3'd5) ? S6_r[5:0] :
                              (i_cnt == 3'd6) ? S7_r[5:0] :
                              (i_cnt == 3'd7) ? S8_r[5:0] :
                                                0 ;
                    gf_6_mul_1_b = sigma_i[1][5:0];
                    gf_6_mul_2_a = sigma[5:0];
                    gf_6_mul_2_b = sigma_i_minus_1[2][5:0];
                    gf_6_mul_3_a = delta_i[5:0];
                    gf_6_mul_3_b = tau[1][5:0];
                    gf_6_add_1_a = delta_i_plus_1[5:0];
                    gf_6_add_1_b = gf_6_mul_1_c;
                    gf_6_add_2_a = gf_6_mul_2_c;
                    gf_6_add_2_b = gf_6_mul_3_c;
                end
                3'd3: begin
                    // use S_(i)
                    gf_10_mul_1_a = (i_cnt == 3'd0) ? 0 : 
                              (i_cnt == 3'd1) ? S1_r :
                              (i_cnt == 3'd2) ? S2_r :
                              (i_cnt == 3'd3) ? S3_r :
                              (i_cnt == 3'd4) ? S4_r :
                              (i_cnt == 3'd5) ? S5_r :
                              (i_cnt == 3'd6) ? S6_r :
                              (i_cnt == 3'd7) ? S7_r :
                                                0 ;
                    gf_10_mul_1_b = sigma_i[2];
                    gf_10_mul_2_a = sigma;
                    gf_10_mul_2_b = sigma_i_minus_1[3];
                    gf_10_mul_3_a = delta_i;
                    gf_10_mul_3_b = tau[2];
                    gf_10_add_1_a = delta_i_plus_1;
                    gf_10_add_1_b = gf_10_mul_1_c;
                    gf_10_add_2_a = gf_10_mul_2_c;
                    gf_10_add_2_b = gf_10_mul_3_c;

                    gf_8_mul_1_a = (i_cnt == 3'd0) ? 0 : 
                              (i_cnt == 3'd1) ? S1_r[7:0] :
                              (i_cnt == 3'd2) ? S2_r[7:0] :
                              (i_cnt == 3'd3) ? S3_r[7:0] :
                              (i_cnt == 3'd4) ? S4_r[7:0] :
                              (i_cnt == 3'd5) ? S5_r[7:0] :
                              (i_cnt == 3'd6) ? S6_r[7:0] :
                              (i_cnt == 3'd7) ? S7_r[7:0] :
                                                0 ;
                    gf_8_mul_1_b = sigma_i[2][7:0];
                    gf_8_mul_2_a = sigma[7:0];
                    gf_8_mul_2_b = sigma_i_minus_1[3][7:0];
                    gf_8_mul_3_a = delta_i[7:0];
                    gf_8_mul_3_b = tau[2][7:0];
                    gf_8_add_1_a = delta_i_plus_1[7:0];
                    gf_8_add_1_b = gf_8_mul_1_c;
                    gf_8_add_2_a = gf_8_mul_2_c;
                    gf_8_add_2_b = gf_8_mul_3_c;

                    gf_6_mul_1_a = (i_cnt == 3'd0) ? 0 : 
                              (i_cnt == 3'd1) ? S1_r[5:0] :
                              (i_cnt == 3'd2) ? S2_r[5:0] :
                              (i_cnt == 3'd3) ? S3_r[5:0] :
                              (i_cnt == 3'd4) ? S4_r[5:0] :
                              (i_cnt == 3'd5) ? S5_r[5:0] :
                              (i_cnt == 3'd6) ? S6_r[5:0] :
                              (i_cnt == 3'd7) ? S7_r[5:0] :
                                                0 ;
                    gf_6_mul_1_b = sigma_i[2][5:0];
                    gf_6_mul_2_a = sigma[5:0];
                    gf_6_mul_2_b = sigma_i_minus_1[3][5:0];
                    gf_6_mul_3_a = delta_i[5:0];
                    gf_6_mul_3_b = tau[2][5:0];
                    gf_6_add_1_a = delta_i_plus_1[5:0];
                    gf_6_add_1_b = gf_6_mul_1_c;
                    gf_6_add_2_a = gf_6_mul_2_c;
                    gf_6_add_2_b = gf_6_mul_3_c;
                end 
                3'd4: begin
                    // use S_(i-1)
                    gf_10_mul_1_a = (i_cnt == 3'd0) ? 0 : 
                              (i_cnt == 3'd1) ? 0 :
                              (i_cnt == 3'd2) ? S1_r :
                              (i_cnt == 3'd3) ? S2_r :
                              (i_cnt == 3'd4) ? S3_r :
                              (i_cnt == 3'd5) ? S4_r :
                              (i_cnt == 3'd6) ? S5_r :
                              (i_cnt == 3'd7) ? S6_r :
                                                0 ;
                    gf_10_mul_1_b = sigma_i[3];
                    gf_10_mul_2_a = sigma;
                    gf_10_mul_2_b = sigma_i_minus_1[4];
                    gf_10_mul_3_a = delta_i;
                    gf_10_mul_3_b = tau[3];
                    gf_10_add_1_a = delta_i_plus_1;
                    gf_10_add_1_b = gf_10_mul_1_c;
                    gf_10_add_2_a = gf_10_mul_2_c;
                    gf_10_add_2_b = gf_10_mul_3_c;
                end
                3'd5: begin
                    // use S_(i-2)
                    gf_10_mul_1_a = (i_cnt == 3'd0) ? 0 : 
                              (i_cnt == 3'd1) ? 0 :
                              (i_cnt == 3'd2) ? 0 :
                              (i_cnt == 3'd3) ? S1_r :
                              (i_cnt == 3'd4) ? S2_r :
                              (i_cnt == 3'd5) ? S3_r :
                              (i_cnt == 3'd6) ? S4_r :
                              (i_cnt == 3'd7) ? S5_r :
                                                0 ;
                    gf_10_mul_1_b = sigma_i[4];   
                    gf_10_add_1_a = delta_i_plus_1;
                    gf_10_add_1_b = gf_10_mul_1_c;

                end
                3'd6: begin
                    // no calculation
                end
            endcase
        end
    end


    // multipliers
    gf_10_mul u_gf_10_mul_1 (
        .a(gf_10_mul_1_a),
        .b(gf_10_mul_1_b),
        .c(gf_10_mul_1_c) 
    );
    gf_10_mul u_gf_10_mul_2 (
        .a(gf_10_mul_2_a), 
        .b(gf_10_mul_2_b), 
        .c(gf_10_mul_2_c)  
    );
    gf_10_mul u_gf_10_mul_3 (
        .a(gf_10_mul_3_a), 
        .b(gf_10_mul_3_b), 
        .c(gf_10_mul_3_c)  
    );
    // adders
    gf_10_add u_gf_10_add_1 (
        .a(gf_10_add_1_a), 
        .b(gf_10_add_1_b), 
        .c(gf_10_add_1_c)  
    );
    gf_10_add u_gf_10_add_2 (
        .a(gf_10_add_2_a), 
        .b(gf_10_add_2_b), 
        .c(gf_10_add_2_c)  
    );
    gf_8_mul u_gf_8_mul_1 (
        .a(gf_8_mul_1_a),
        .b(gf_8_mul_1_b),
        .c(gf_8_mul_1_c) 
    );
    gf_8_mul u_gf_8_mul_2 (
        .a(gf_8_mul_2_a), 
        .b(gf_8_mul_2_b), 
        .c(gf_8_mul_2_c)  
    );
    gf_8_mul u_gf_8_mul_3 (
        .a(gf_8_mul_3_a), 
        .b(gf_8_mul_3_b), 
        .c(gf_8_mul_3_c)  
    );
    // adders
    gf_8_add u_gf_8_add_1 (
        .a(gf_8_add_1_a), 
        .b(gf_8_add_1_b), 
        .c(gf_8_add_1_c)  
    );
    gf_8_add u_gf_8_add_2 (
        .a(gf_8_add_2_a), 
        .b(gf_8_add_2_b), 
        .c(gf_8_add_2_c)  
    );
    gf_6_mul u_gf_6_mul_1 (
        .a(gf_6_mul_1_a),
        .b(gf_6_mul_1_b),
        .c(gf_6_mul_1_c) 
    );
    gf_6_mul u_gf_6_mul_2 (
        .a(gf_6_mul_2_a), 
        .b(gf_6_mul_2_b), 
        .c(gf_6_mul_2_c)  
    );
    gf_6_mul u_gf_6_mul_3 (
        .a(gf_6_mul_3_a), 
        .b(gf_6_mul_3_b), 
        .c(gf_6_mul_3_c)  
    );
    // adders
    gf_6_add u_gf_6_add_1 (
        .a(gf_6_add_1_a), 
        .b(gf_6_add_1_b), 
        .c(gf_6_add_1_c)  
    );
    gf_6_add u_gf_6_add_2 (
        .a(gf_6_add_2_a), 
        .b(gf_6_add_2_b), 
        .c(gf_6_add_2_c)  
    );

    // output 
    assign valid = (state == DONE) ? 1'b1 : 1'b0;
    assign sigma0 = sigma_i_minus_1[0];
    assign sigma1 = sigma_i_minus_1[1];
    assign sigma2 = sigma_i_minus_1[2];
    assign sigma3 = sigma_i_minus_1[3];
    assign sigma4 = sigma_i_minus_1[4];

    // degree 最大7
    assign degree = D[2:0];

endmodule