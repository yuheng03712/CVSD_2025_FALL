module fp_signed_converter(
    input [31:0] a,
    output [31:0] result,
    output overflow
);
wire int_overflow;
assign overflow = isNaNorINF(a) || int_overflow;
fp2int u_fp2int(
    .fp_in(a),
    .int_out(result),
    .Overflow(int_overflow)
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

module fp2int (
    input [31:0] fp_in,
    output reg [31:0] int_out,
    output reg Overflow
);
wire [7:0] e = fp_in[30:23];
wire [22:0] m = fp_in[22:0];
wire sign = fp_in[31];
wire [23:0] mant = {1'b1,m};
reg [150:0] mant_shift;//151 bits ,24 bits + 127 bits Q128.23
reg G,S,R,preserve_bit;
reg [128:0] round_result; //Q129.0
reg [129:0] signed_round_result; //Q130.0
always @(*) begin
    if(e < 126)begin //< 0.5
        mant_shift = 0;//result must 0
        preserve_bit = 0;
    end
    else begin // >= 0.5
        if(e == 126)begin //2^-1
            mant_shift = mant >> 1;
            preserve_bit = mant[0];
        end
        else begin
            mant_shift = mant << (e - 127);//max need shift left 127 bits
            preserve_bit = 0;
        end
    end
    //rouding
    G = mant_shift[23];
    R = mant_shift[22];
    S = |{mant_shift[21:0],preserve_bit};// need mant[0] to preserve right shift 0.500001 -> 1
    round_result = ((S & R) || (R & G))?mant_shift[150:23]+128'd1:mant_shift[150:23];
    signed_round_result = (sign)? (-{1'b0,round_result}): {1'b0,round_result};

    if($signed(signed_round_result) > 32'sh7fff_ffff)begin
        int_out = 32'sh7fff_ffff;
        Overflow = 1;
    end
    else if($signed(signed_round_result) < 32'sh8000_0000)begin
        int_out = 32'sh8000_0000;
        Overflow = 1;
    end
    else begin
        int_out = signed_round_result[31:0];
        Overflow = 0;
    end
end
endmodule