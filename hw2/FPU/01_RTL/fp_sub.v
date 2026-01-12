module fp_subtractor(
    input [31:0] a,
    input [31:0] b,
    output [31:0] result,
    output overflow

);

wire fp_Overflow,fp_Underflow;
assign  overflow = isNaNorINF(a) || isNaNorINF(b) || fp_Overflow || fp_Underflow;
fp_sub u_fp_sub(
    .a(a),
    .b(b),
    .result(result),
    .Overflow(fp_Overflow),
    .Underflow(fp_Underflow)
);
function automatic isNaNorINF;
    input [31:0] fp_data;
    reg [7:0] e;
    //reg [22:0] m;
    begin
        e = fp_data[30:23];
        //m = fp_data[22:0];
        isNaNorINF = (e == 255);
    end
endfunction


endmodule
module fp_sub(
    input [31:0] a,
    input [31:0] b,
    output [31:0] result,
    output reg Overflow,
    output reg Underflow
);
localparam PRECISION = 253;
wire [23:0] mant_a = (|a[30:23])? {1'b1,a[22:0]} : {1'b0,a[22:0]}; //Q1.23
wire [23:0] mant_b = (|b[30:23])? {1'b1,b[22:0]} : {1'b0,b[22:0]}; //Q1.23 
wire [7:0] exp_a = (a[30:23] == 0)? 1:a[30:23];
wire [7:0] exp_b = (b[30:23] == 0)? 1:b[30:23];
wire [7:0] exp_re = (exp_a > exp_b)? exp_a : exp_b; //exp reference
//wire [7:0] exp_diff = (exp_a > exp_b)? exp_a - exp_b:exp_b - exp_a;
wire sign_a = a[31];
wire sign_b = ~b[31]; //convert to sub
reg [8:0] sub_leading_zero;
reg [23+PRECISION:0] a_mant_ext,b_mant_ext;
reg [24+PRECISION:0] sub_result_ext;
reg [7:0] exp_sub_norm;
reg [24+PRECISION:0] norm_result;
reg preserve_bit,G,R,S;
reg [24:0] round_result;
reg sign_result;
reg [7:0] exp_result;
reg [22:0] mant_result;
reg [8:0] exp_diff_ext;
assign result = (sub_result_ext == 0)? 32'b0:{sign_result,exp_result,mant_result};
//extend and sub,decide sign_result
always @(*) begin
    if(exp_a < exp_b)begin
        a_mant_ext = {mant_a,{PRECISION{1'b0}}} >> (exp_b - exp_a);
        b_mant_ext = {mant_b,{PRECISION{1'b0}}};
    end
    else begin
        a_mant_ext = {mant_a,{PRECISION{1'b0}}} ;
        b_mant_ext = {mant_b,{PRECISION{1'b0}}} >> (exp_a - exp_b);
    end
    
    if(sign_a != sign_b)begin
        if(a_mant_ext > b_mant_ext)begin
            sub_result_ext = a_mant_ext - b_mant_ext;
            sign_result = sign_a;
        end
        else begin
            sub_result_ext = b_mant_ext - a_mant_ext;
            sign_result = sign_b;
        end
    end
    else begin
        sub_result_ext = a_mant_ext + b_mant_ext;
        sign_result = sign_a;
    end
end
//normalize and decide invalid
always @(*) begin
    sub_leading_zero = clz(sub_result_ext);
    if(sub_result_ext[24+PRECISION] == 1'b1)begin
        if(exp_re == 254)begin
            exp_sub_norm = 255;
            norm_result = 0;
            preserve_bit = 0;
        end
        else begin
            exp_sub_norm = exp_re + 1;
            norm_result = sub_result_ext >> 1;
            preserve_bit = sub_result_ext[0];
        end
        
    end
    else if(sub_result_ext[24+PRECISION-:2] == 2'b00)begin
        if({1'b0,exp_re} > sub_leading_zero)begin
            exp_diff_ext = exp_re - sub_leading_zero[7:0];
            exp_sub_norm = exp_diff_ext[7:0];
            norm_result = sub_result_ext << sub_leading_zero;
        end
        else begin 
            exp_sub_norm = 0; //the exp_is not enough for mantisaa shift to 1.xxx format.The smallest exp is -126 which is subnormal range.
            norm_result = sub_result_ext << (exp_re - 1);// exp_re "1","0" means 2^-126,so shift exp_re -1 and mantisaa should remain 0.xxxx.  
       end
       preserve_bit = 0;
    end
    else begin
        exp_sub_norm = exp_re;
        norm_result = sub_result_ext;
        preserve_bit = 0;
    end
end
//decide invalid before round
always @(*) begin
    if(sub_result_ext == 0)begin
        Overflow = 0;
        Underflow = 0;
    end
    else if(exp_sub_norm == 255)begin
        Overflow = 1;
        Underflow = 0;
    end
    else if(sub_result_ext[24+PRECISION-:2] == 2'b00 && {1'b0,exp_re} <= sub_leading_zero)begin
        Overflow = 0;
        Underflow = 1;
    end
    else begin
        Overflow = 0;
        Underflow = 0;
    end
    
end
//rounding and output
always @(*) begin
    G = norm_result[PRECISION];
    R = norm_result[PRECISION-1];
    S = |({norm_result[PRECISION-2:0],preserve_bit});
    round_result = ((S & R) || (R & G))?norm_result[24+PRECISION-:25] + 25'd1:norm_result[24+PRECISION-:25];
    //make sure after round is not INF,do normalize again
    if(round_result[24])begin
        if(exp_sub_norm >= 254)begin
            exp_result = 255;
            mant_result = 0;
        end
        else begin
            exp_result = exp_sub_norm + 1;
            mant_result = round_result[23:1];
        end
    end
    else begin
        exp_result = exp_sub_norm;
        mant_result = round_result[22:0];
    end
end

function automatic [8:0] clz;
    input [24+PRECISION:0] data;
    integer i;
    reg [8:0] LZ;
    begin
        LZ = 24 + PRECISION;
        for(i = 0 ; i < 24 + PRECISION;i = i+1)
            if(data[i] == 1)
                LZ = 23 + PRECISION - i;
        clz = LZ;
    end
endfunction
endmodule
