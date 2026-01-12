
module fp_multiplier(
    input [31:0] a,
    input [31:0] b,
    output [31:0] result,
    output overflow
);

wire Overflow_fp,Underflow_fp;
assign overflow = isNaNorINF(a) || isNaNorINF(b) || Overflow_fp || Underflow_fp;
fp_mult u_fp_mult(
    .a(a),
    .b(b),
    .result(result),
    .Overflow(Overflow_fp),
    .Underflow(Underflow_fp)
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

//wire test = isNaNorINF(a) || isNaNorINF(b);
endmodule

module fp_mult(
    input [31:0] a,
    input [31:0] b,
    output [31:0] result,
    output reg Overflow,
    output reg Underflow
);
wire [23:0] mant_a = (|a[30:23])? {1'b1,a[22:0]} : {1'b0,a[22:0]}; //Q1.23
wire [23:0] mant_b = (|b[30:23])? {1'b1,b[22:0]} : {1'b0,b[22:0]}; //Q1.23 
wire [7:0] exp_a = (a[30:23] == 0)? 1:a[30:23];
wire [7:0] exp_b = (b[30:23] == 0)? 1:b[30:23];
wire [8:0] exp_mult = exp_a + exp_b; //bias = 127 + 127 = 254
wire [47:0] mant_mult = mant_a * mant_b; //Q2.46
reg preserve_bit;
reg [8:0] exp_mult_norm;
reg [47:0] mant_mult_norm;
reg [47:0] mant_before_round;
reg [24:0] mant_round;
reg [5:0] mult_leading_zero;
reg sign_result;
reg [7:0] exp_result;
reg [22:0] mant_result;
assign result = (mant_mult == 0)? 32'b0:{sign_result,exp_result,mant_result};
//normalize
always @(*) begin
    mult_leading_zero = clz(mant_mult);
    if(mant_mult[47] == 1'b1)begin
        exp_mult_norm = exp_mult + 1;
        mant_mult_norm = mant_mult >> 1;
        preserve_bit = mant_mult[0];
    end
    else if(mant_mult[47:46] == 2'b00)begin 
        if(exp_mult > mult_leading_zero + 1)begin
            exp_mult_norm = exp_mult - mult_leading_zero;
            mant_mult_norm = mant_mult << mult_leading_zero;
        end
        else begin
            exp_mult_norm = 2;
            mant_mult_norm = mant_mult << (exp_mult - 2);
        end
        preserve_bit = 1'b0;
    end
    else begin
        exp_mult_norm = exp_mult;
        mant_mult_norm = mant_mult;
        preserve_bit = 1'b0;
    end
    
end
//decide invalid before rounding
always @(*) begin
    if(mant_mult == 0)begin //0 is valid
        Overflow = 0; Underflow = 0;
    end
    else if(exp_mult_norm > 381)begin
        Overflow = 1; Underflow = 0;
    end
    else if(exp_mult_norm < 128)begin
        Overflow = 0; Underflow = 1;
    end
    else begin
        Overflow = 0; Underflow = 0;
    end
end

//rounding and output
always @(*)begin
    sign_result = a[31] ^ b[31];
    if(exp_mult_norm > 381)begin
        exp_result = 255;
        mant_result = 0;
    end
    else if(exp_mult_norm < 128)begin //output subnormal, smaller than min subnormal will output 0;
        mant_before_round = mant_mult_norm >> (128 - exp_mult_norm);
        exp_result = 0;
        mant_round = round_mant(mant_before_round,preserve_bit);
        mant_result = mant_round[22:0];
    end
    else begin
        mant_before_round = mant_mult_norm;
        mant_round = round_mant(mant_before_round,preserve_bit);
        if(mant_round[24])begin
            if(exp_mult_norm == 380)begin
                exp_result = 255;
                mant_result = 0;
            end
            else begin
                exp_result = exp_mult_norm - 126;
                mant_result = mant_round[23:1];
            end
            
        end
        else begin
            exp_result = exp_mult_norm - 127;
            mant_result =  mant_round[22:0];
        end
    end
end
function automatic [5:0] clz;
    input [47:0] data; //Q2.46
    integer i;
    reg [5:0] LZ;
    begin
        LZ = 6'd47;
        for(i = 0 ; i <47;i = i+1)
            if( data[i] == 1'b1)begin
                LZ = 6'd46 - i;
            end
        clz = LZ;
    end
endfunction
function automatic [24:0] round_mant; //Q2.23
    input [47:0] data;//Q2.46
    input preserve_bit;
    reg G,R,S;
    begin
        G = data[23];
        R = data[22];
        S = |{data[21:0],preserve_bit};
        round_mant = ((S & R) || (R & G))?data[47:23] + 25'd1:data[47:23];
    end
endfunction
endmodule