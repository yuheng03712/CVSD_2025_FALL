module barcode (
    input i_in1,
    input i_in2,
    input i_in3,
    input i_in4,
    input i_clk,
    input i_in_valid,
    input i_rst_n,
    input i_row_done_flag,
    output [1:0] o_K,
    output [1:0] o_S,
    output [1:0] o_D
);


reg [3:0] count_r,count_w;
reg [63:0] LSB_r,LSB_w;
reg [1:0] K_r,S_r,D_r,K_w,S_w,D_w;
reg barcode_flag;
reg [2:0] barcode_position;
reg [2:0] position_r,position_w;
reg [32:0] encode_data;
integer i;

// BARCODE FORMAT
// {START_CODE,K,S,D,STOP} 11 + 11 + 11 + 11 + 13 = 57 BITS
// 8 possible combinations 
// 0-56,1-57,2-58,3-59,4-60,5-61,6-62,7-63
wire rst_n;
localparam START_CODE = 11'b11010011100 , STOP_SYMBOL = 13'b1100011101011;
localparam CODE_128_01 = 11'b11001101100 , CODE_128_02 = 11'b11001100110;
localparam CODE_128_03 = 11'b10010011000;

assign o_K = K_r;
assign o_D = D_r;
assign o_S = S_r;
always @(*) begin
    if(i_in_valid) begin
        LSB_w[0] = i_in1; LSB_w[1] = i_in2; LSB_w[2] = i_in3; LSB_w[3] = i_in4;
        for(i = 4;i < 64;i=i+1)
            LSB_w[i] = LSB_r[i-4];
    end
    else begin
        for(i = 0;i < 64;i=i+1)
            LSB_w[i] = LSB_r[i];
    end
end

always @(*) begin
    count_w = count_r;
    position_w = position_r;
    K_w = K_r;
    S_w = S_r;
    D_w = D_r;
    if(i_row_done_flag)begin
        if(barcode_flag)begin
            count_w = (barcode_position == position_r)?count_r + 1 : 1;
            position_w = barcode_position;
            if(position_r == barcode_position && count_r == 9)begin
                D_w = Code_128_table(encode_data[10:0]);
                S_w = Code_128_table(encode_data[21:11]);
                K_w = Code_128_table(encode_data[32:22]);

                if(K_w != 3 || (S_w != 2 && S_w != 1) || (D_w != 1 && D_w != 2)) begin
                    K_w = 0; S_w = 0; D_w = 0;
                end
            end
        end
        else begin
            count_w = 0;
        end
    end
end

always @(*) begin
    case (1'b1)
        LSB_r[63 -:11] == START_CODE && LSB_r[63-44 -:13] == STOP_SYMBOL:begin
            barcode_flag = 1;
            barcode_position = 0;
            encode_data = LSB_r[63-11 -:33];
        end
        LSB_r[62 -:11] == START_CODE && LSB_r[62-44 -:13] == STOP_SYMBOL:begin
            barcode_flag = 1;
            barcode_position = 1;
            encode_data = LSB_r[62-11 -:33];
        end
        LSB_r[61 -:11] == START_CODE && LSB_r[61-44 -:13] == STOP_SYMBOL:begin
            barcode_flag = 1;
            barcode_position = 2;
            encode_data = LSB_r[61-11 -:33];
        end
        LSB_r[60 -:11] == START_CODE && LSB_r[60-44 -:13] == STOP_SYMBOL:begin
            barcode_flag = 1;
            barcode_position = 3;
            encode_data = LSB_r[60-11 -:33];
        end
        LSB_r[59 -:11] == START_CODE && LSB_r[59-44 -:13] == STOP_SYMBOL:begin
            barcode_flag = 1;
            barcode_position = 4;
            encode_data = LSB_r[59-11 -:33];
        end
        LSB_r[58 -:11] == START_CODE && LSB_r[58-44 -:13] == STOP_SYMBOL:begin
            barcode_flag = 1;
            barcode_position = 5;
            encode_data = LSB_r[58-11 -:33];
        end
        LSB_r[57 -:11] == START_CODE && LSB_r[57-44 -:13] == STOP_SYMBOL:begin
            barcode_flag = 1;
            barcode_position = 6;
            encode_data = LSB_r[57-11 -:33];
        end
        LSB_r[56 -:11] == START_CODE && LSB_r[56-44 -:13] == STOP_SYMBOL:begin
            barcode_flag = 1;
            barcode_position = 7;
            encode_data = LSB_r[56-11 -:33];
        end
        default:begin
            barcode_flag = 0;
            barcode_position = 'bx;
            encode_data = 'bx;
        end
    endcase
    
end
//sequential part
always @(posedge i_clk or negedge i_rst_n) begin
    if(!i_rst_n)begin
        position_r <= 0;
        count_r <= 0;
        K_r <= 0;
        D_r <= 0;
        S_r <= 0;
    end
    else begin
        position_r <= position_w;
        count_r <= count_w; 
        K_r <= K_w;
        D_r <= D_w;
        S_r <= S_w;
    end
end
always @(posedge i_clk) begin
    for(i = 0;i<64;i=i+1)begin
        LSB_r[i] <= LSB_w[i]; 
    end
end
function automatic [1:0] Code_128_table;
    input [10:0] data;
    begin
        case (data)
            CODE_128_01: Code_128_table = 3'd1;
            CODE_128_02: Code_128_table = 3'd2;
            CODE_128_03: Code_128_table = 3'd3; 
            default: Code_128_table = 3'd0;
        endcase
    end
endfunction

endmodule