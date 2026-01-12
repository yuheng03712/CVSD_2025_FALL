module fp_class(
    input [31:0] fp_in,
    output reg [31:0] fclass_out
);

localparam NEG_INF = 32'b0000_0000_0000_0000_0000_0000_0000_0001;
localparam NEG_NORM = 32'b0000_0000_0000_0000_0000_0000_0000_0010;
localparam NEG_SUBNORM = 32'b0000_0000_0000_0000_0000_0000_0000_0100;
localparam NEG_ZERO = 32'b0000_0000_0000_0000_0000_0000_0000_1000;
localparam POS_ZERO = 32'b0000_0000_0000_0000_0000_0000_0001_0000;
localparam POS_SUBNORM = 32'b0000_0000_0000_0000_0000_0000_0010_0000;
localparam POS_NORM = 32'b0000_0000_0000_0000_0000_0000_0100_0000;
localparam POS_INF = 32'b0000_0000_0000_0000_0000_0000_1000_0000;
localparam SIG_NAN = 32'b0000_0000_0000_0000_0000_0001_0000_0000;
localparam QUI_NAN = 32'b0000_0000_0000_0000_0000_0010_0000_0000;
wire [7:0] e = fp_in[30:23];
wire [22:0] m = fp_in[22:0];
wire sign = fp_in[31];

always @(*) begin
    if (e == 8'hFF) begin // e == 255
        if (m == 0) begin // Infinity
            if (sign == 1)
                fclass_out = NEG_INF;
            else
                fclass_out = POS_INF;
        end else begin // NaN
            if (m[22] == 1)
                fclass_out = QUI_NAN; // Quiet NaN
            else
                fclass_out = SIG_NAN; // Signaling NaN 
        end
    end else if (e == 0) begin
        if (m == 0) begin // Zero
            if (sign == 1)
                fclass_out = NEG_ZERO;
            else
                fclass_out = POS_ZERO;
        end else begin // Subnormal
            if (sign == 1)
                fclass_out = NEG_SUBNORM;
            else
                fclass_out = POS_SUBNORM;
        end
    end else begin // e != 0 &&  e != 255
        if (sign == 1)
            fclass_out = NEG_NORM;
        else
            fclass_out = POS_NORM;
    end
end
endmodule