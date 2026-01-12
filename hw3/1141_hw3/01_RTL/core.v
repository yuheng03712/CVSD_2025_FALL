module core (                       //Don't modify interface
	input      		i_clk,
	input      		i_rst_n,
	input    	  	i_in_valid,
	input 	[31: 0] i_in_data,

	output			o_in_ready,

	output	[ 7: 0]	o_out_data1,
	output	[ 7: 0]	o_out_data2,
	output	[ 7: 0]	o_out_data3,
	output	[ 7: 0]	o_out_data4,

	output	[11: 0] o_out_addr1,
	output	[11: 0] o_out_addr2,
	output	[11: 0] o_out_addr3,
	output	[11: 0] o_out_addr4,

	output 			o_out_valid1,
	output 			o_out_valid2,
	output 			o_out_valid3,
	output 			o_out_valid4,

	output 			o_exe_finish
);

parameter sram_num = 8 , sram_width = 8 , sram_depth = 512;
localparam READ = 0,BARCODE = 1,LOAD_WEIGHT = 2, CONV = 3,TOP_PADDING = 4, TOP_PADDING_2 = 5, BOTTOM_PADDING = 6, BOTTOM_PADDING_2 = 7,FINISH = 8;
genvar gen_i;
integer i;
reg [3:0] cs,ns;
//sram
reg [8:0] addr1_r,addr2_r,addr1_w,addr2_w,addr0_r,addr0_w; //0 control 0 ,1 control 1 to 3 ,2 control,4 to 7 
reg [5:0] cnt_r,cnt_w;
//barcode
wire [1:0] K,S,D;
//control
wire row_done_w,conv_in_valid_w;
reg row_done_r,conv_in_valid_r;
//CONV
reg [5:0] row_r,row_w;
reg [3:0] col_r,col_w;
reg [7:0] conv_0,conv_1,conv_2,conv_3,conv_4,conv_5,conv_6,conv_7,conv_8,conv_9,conv_10,conv_11;
reg [7:0] weight_r[8:0],weight_w[8:0];
reg [7:0] col_buffer[63:0],col_buffer2[63:0];
wire conv_mode;
reg S1_D1_valid_r,S1_D1_valid_w;
reg S1_D2_valid_r,S1_D2_valid_w;
reg S2_D1_valid_r,S2_D1_valid_w;
reg S2_D2_valid_r,S2_D2_valid_w;

wire [7:0] conv_out_1,conv_out_2,conv_out_3,conv_out_4;
reg next_col_r,next_col_w;

//out
reg [7:0] out1_r,out2_r,out3_r,out4_r,out1_w,out2_w,out3_w,out4_w;
reg out_valid1_r,out_valid2_r,out_valid3_r,out_valid4_r,out_valid1_w,out_valid2_w,out_valid3_w,out_valid4_w;
reg [11:0] out_addr1_r,out_addr2_r,out_addr3_r,out_addr4_r;
reg [11:0] out_addr1_w,out_addr2_w,out_addr3_w,out_addr4_w;
reg finish_r,ready_r;
wire finish_w,ready_w;

//output pipeline
reg out_valid_r[2:0],out_valid_w[2:0];

generate
    wire [sram_width - 1:0] sram_D[sram_num-1:0];
    wire [sram_width - 1:0] sram_Q[sram_num-1:0];
    wire [8:0] sram_addr[sram_num-1:0];
    wire sram_WEN[sram_num-1:0];

    for(gen_i = 0;gen_i < sram_num ; gen_i = gen_i + 1)begin: GEN_SRAM
        if(gen_i < 4)begin
            assign sram_addr[gen_i] = (gen_i == 0)?addr0_r:addr1_r;
            assign sram_WEN[gen_i] = ~(cs == READ && !cnt_r[0]);
            assign sram_D[gen_i] = i_in_data[31-(gen_i)*8 -:8];
        end
        else begin
            assign sram_addr[gen_i] = addr2_r;
            assign sram_WEN[gen_i] = ~(cs == READ && cnt_r[0]);
            assign sram_D[gen_i] = i_in_data[31-(gen_i-4)*8 -:8];
        end
        sram_512x8 u_sram(
            .CLK(i_clk),
            .CEN(1'b0),
            .WEN(sram_WEN[gen_i]),
            .A(sram_addr[gen_i]),
            .D(sram_D[gen_i]),
            .Q(sram_Q[gen_i])
        );
    end
endgenerate

//continuous part
//assign output
assign o_out_data1 = out1_r;
assign o_out_data2 = out2_r;
assign o_out_data3 = out3_r;
assign o_out_data4 = out4_r;
assign o_in_ready = ready_r;
assign o_out_valid1 = out_valid1_r;
assign o_out_valid2 = out_valid2_r;
assign o_out_valid3 = out_valid3_r;
assign o_out_valid4 = out_valid4_r;
assign o_out_addr1 = out_addr1_r;
assign o_out_addr2 = out_addr2_r;
assign o_out_addr3 = out_addr3_r;
assign o_out_addr4 = out_addr4_r;
assign o_exe_finish = finish_r;


assign conv_mode = (D == 2);
assign finish_w = (ns == FINISH);
assign ready_w = 1'b1;
assign row_done_w = (cnt_r == 15 && cs == READ);
assign conv_in_valid_w = (cs == CONV)? 1'b1 : conv_in_valid_r;

always @(*) begin
	case (cs)
		READ: ns = (addr1_r == 511 && cnt_r[0])?BARCODE:READ;
        BARCODE: ns = (cnt_r == 2)? (out1_r == 0 && out2_r == 0 && out3_r == 0)? FINISH:LOAD_WEIGHT:BARCODE;
        LOAD_WEIGHT: ns = (cnt_r == 2)?CONV:LOAD_WEIGHT;
        CONV:begin
            if(S == 1 && (o_out_addr3 == 4095 || o_out_addr2 == 4095))begin //S1 D1 ,S1D2
                ns = FINISH;
            end
            else if( S == 2 && out_valid1_r && (o_out_addr4 == 1023))begin//S2 D1 ,S2 D2
                ns = FINISH;
            end
            else begin
                ns = (row_r == 63)?BOTTOM_PADDING:CONV; 
            end  
        end
        BOTTOM_PADDING: ns = (conv_mode)?BOTTOM_PADDING_2:TOP_PADDING;
        BOTTOM_PADDING_2: ns = TOP_PADDING;
        TOP_PADDING: ns = (conv_mode)?TOP_PADDING_2:CONV;
        TOP_PADDING_2: ns = CONV;
        FINISH: ns = FINISH;
		default: ns = 'bx;
	endcase
	
end
always @(*) begin
    //counter
    case (cs)
        READ: cnt_w = (i_in_valid)?(cnt_r == 15)? 0 :cnt_r + 1 : cnt_r;
        BARCODE: cnt_w = (cnt_r == 2)?0 : cnt_r + 1;
        LOAD_WEIGHT: cnt_w = (i_in_valid)? (cnt_r == 2)? 0 : cnt_r +1 :cnt_r;
        CONV,BOTTOM_PADDING,BOTTOM_PADDING_2,TOP_PADDING,TOP_PADDING_2: begin
            if(S == 1)begin
                cnt_w = (out_valid1_r)? cnt_r + 1: cnt_r;
            end
            else if(S == 2)begin
                cnt_w = (out_valid1_r)? (cnt_r == 31)? 0:cnt_r + 1 : cnt_r;
            end
            else begin
                cnt_w = cnt_r;
            end
        end
        default: cnt_w = cnt_r;
    endcase

    col_w = (conv_in_valid_r && row_r == 63 && cs == CONV)?col_r + 1: col_r;
    row_w = (conv_in_valid_r && cs == CONV)?row_r + 1: row_r;
    //address
    case (cs)
        READ:begin
            addr0_w = (i_in_valid && (cnt_r[0]))?addr0_r + 1: addr0_r;
            addr1_w = (i_in_valid && (cnt_r[0]))?addr1_r + 1: addr1_r;
            addr2_w = (i_in_valid && (cnt_r[0]))?addr2_r + 1: addr2_r;     
        end
        LOAD_WEIGHT:begin
            addr0_w = (conv_mode && S == 2)? 1 : addr0_r;
            addr1_w = addr1_r;
            addr2_w = addr2_r;
        end
        CONV:begin
            if(S == 1)begin
                if(row_r == 63)begin
                    addr0_w = (!col_r[0])? (addr0_r == 7)? 0:addr0_r + 1:addr0_r;
                    addr1_w = (!col_r[0])? (addr1_r == 7)? 0:addr1_r + 1:addr1_r;
                    addr2_w = (col_r[0])? addr2_r + 1:addr2_r;
                end
                else begin
                    addr0_w = addr0_r + 8;
                    addr1_w = addr1_r + 8;
                    addr2_w = addr2_r + 8;
                end
            end
            else begin
                if(row_r == 63)begin
                    addr0_w = addr0_r + 1;
                    addr1_w = addr1_r + 1;
                    addr2_w = addr2_r + 1;
                end
                else begin
                    addr0_w = addr0_r + 8;
                    addr1_w = addr1_r + 8;
                    addr2_w = addr2_r + 8;
                end
            end
            
        end
        TOP_PADDING:begin
            if(!conv_mode)begin
                addr0_w = addr0_r + 8;
                addr1_w = addr1_r + 8;
                addr2_w = addr2_r + 8;
            end
            else begin
                addr0_w = addr0_r;
                addr1_w = addr1_r;
                addr2_w = addr2_r;
            end            
        end
        TOP_PADDING_2:begin
            if(conv_mode)begin
                addr0_w = addr0_r + 8;
                addr1_w = addr1_r + 8;
                addr2_w = addr2_r + 8;
            end
            else begin
                addr0_w = addr0_r;
                addr1_w = addr1_r;
                addr2_w = addr2_r;
            end
        end
        default: begin
            addr0_w = addr0_r;
            addr1_w = addr1_r;
            addr2_w = addr2_r;
        end
    endcase
    //weight
    for(i = 0;i<9;i=i+1)begin
        weight_w[i] = weight_r[i];
    end
    if(cs == LOAD_WEIGHT && i_in_valid)begin
        if(cnt_r == 0)begin
            weight_w[6] = i_in_data[31:24];
            weight_w[7] = i_in_data[23:16];
            weight_w[8] = i_in_data[15:8];
            weight_w[3] = i_in_data[7:0];
        end
        else if(cnt_r == 1)begin
            weight_w[4] = i_in_data[31:24];
            weight_w[5] = i_in_data[23:16];
            weight_w[0] = i_in_data[15:8];
            weight_w[1] = i_in_data[7:0];
        end
        else if(cnt_r == 2)begin
            weight_w[2] = i_in_data[31:24];
        end
    end
end

//OUT
always @(*) begin
    out_valid_w[0] = out_valid_r[0];
    out_valid_w[1] = out_valid_r[1];
    out_valid_w[2] = out_valid_r[2];
    case (cs)
        BARCODE:begin
            out1_w = K;
            out2_w = S;
            out3_w = D;
            out4_w = 0;
            out_valid1_w = (cnt_r[0]);
            out_valid2_w = (cnt_r[0]);
            out_valid3_w = (cnt_r[0]);
            out_valid4_w = 0;
        end
        CONV,TOP_PADDING,TOP_PADDING_2,BOTTOM_PADDING,BOTTOM_PADDING_2:begin
            out1_w = conv_out_1;
            out2_w = conv_out_2;
            out3_w = conv_out_3;
            out4_w = conv_out_4;
            case ({S,D})
                {2'd1,2'd1}:begin
                    out_valid_w[0] = S1_D1_valid_r;
                    out_valid_w[1] = out_valid_r[0];
                    out_valid_w[2] = out_valid_r[1];
                    out_valid1_w = out_valid_r[2];
                    out_valid2_w = out_valid_r[2];
                    out_valid3_w = out_valid_r[2];
                    out_valid4_w = out_valid_r[2];
                end
                {2'd1,2'd2}:begin
                    out_valid_w[0] = S1_D2_valid_r;
                    out_valid_w[1] = out_valid_r[0];
                    out_valid_w[2] = out_valid_r[1];
                    out_valid1_w = out_valid_r[2];
                    out_valid2_w = out_valid_r[2];
                    out_valid3_w = out_valid_r[2];
                    out_valid4_w = out_valid_r[2];
                end
                {2'd2,2'd1}:begin
                    out_valid_w[0] = S2_D1_valid_r;
                    out_valid_w[1] = out_valid_r[0];
                    out_valid_w[2] = out_valid_r[1];
                    out_valid1_w = out_valid_r[2];
                    out_valid2_w = out_valid_r[2];
                    out_valid3_w = out_valid_r[2];
                    out_valid4_w = out_valid_r[2];
                end
                {2'd2,2'd2}:begin
                    out_valid_w[0] = S2_D2_valid_r;
                    out_valid_w[1] = out_valid_r[0];
                    out_valid_w[2] = out_valid_r[1];
                    out_valid1_w = out_valid_r[2];
                    out_valid2_w = out_valid_r[2];
                    out_valid3_w = out_valid_r[2];
                    out_valid4_w = out_valid_r[2];
                end
                default:begin
                    out_valid1_w = 0;
                    out_valid2_w = 0;
                    out_valid3_w = 0;
                    out_valid4_w = 0;
                end 
            endcase       
        end
        default:begin
            out1_w = 'bx;
            out2_w = 'bx;
            out3_w = 'bx;
            out4_w = 'bx;
            out_valid1_w = 0;
            out_valid2_w = 0;
            out_valid3_w = 0;
            out_valid4_w = 0;
        end
    endcase      
end

always @(*) begin
    case (cs)
        LOAD_WEIGHT:begin
            case ({S,D})
                {2'd1,2'd1}:begin
                    out_addr1_w = 1;
                    out_addr2_w = 2;
                    out_addr3_w = 3;
                    out_addr4_w = 4;
                end
                {2'd1,2'd2}:begin
                    out_addr1_w = 2;
                    out_addr2_w = 3;
                    out_addr3_w = 4;
                    out_addr4_w = 5;
                end
                {2'd2,2'd1}:begin
                    out_addr1_w = 0;
                    out_addr2_w = 1;
                    out_addr3_w = 2;
                    out_addr4_w = 3;
                end
                {2'd2,2'd2}:begin
                    out_addr1_w = 0;
                    out_addr2_w = 1;
                    out_addr3_w = 2;
                    out_addr4_w = 3;
                end
                default:begin
                    out_addr1_w = 'bx;
                    out_addr2_w = 'bx;
                    out_addr3_w = 'bx;
                    out_addr4_w = 'bx;
                end 
            endcase       
        end 
        CONV,TOP_PADDING,TOP_PADDING_2,BOTTOM_PADDING,BOTTOM_PADDING_2:begin
            if(out_valid1_r)begin
                out_addr1_w = (S == 2)?out_addr1_r + 32:out_addr1_r + 64;
                out_addr2_w = (S == 2)?out_addr2_r + 32:out_addr2_r + 64;
                out_addr3_w = (S == 2)?out_addr3_r + 32:out_addr3_r + 64;
                out_addr4_w = (S == 2)?out_addr4_r + 32:out_addr4_r + 64;
            end
            else if(next_col_r)begin
                if(conv_mode)begin
                    if(S == 2)begin
                        out_addr3_w = out_addr3_r - 1020;
                        out_addr1_w = out_addr1_r - 1020;
                        out_addr2_w = out_addr2_r - 1020;
                        out_addr4_w = out_addr4_r - 1020;
                    end
                    else begin
                        out_addr1_w = out_addr1_r + 4;
                        out_addr2_w = out_addr2_r + 4;
                        out_addr3_w = (out_addr3_r == 60)? 0:out_addr3_r + 4;
                        out_addr4_w = (out_addr4_r == 61)? 1 :out_addr4_r + 4;
                    end
                end
                    
                else begin
                    if(S == 2)begin
                        out_addr3_w = out_addr3_r - 1020;
                        out_addr1_w = out_addr1_r - 1020;
                        out_addr2_w = out_addr2_r - 1020;
                        out_addr4_w = out_addr4_r - 1020;
                    end
                    else begin
                        out_addr1_w = out_addr1_r + 4;
                        out_addr2_w = out_addr2_r + 4;
                        out_addr3_w = out_addr3_r + 4;
                        out_addr4_w = (out_addr4_r == 60)? 0 :out_addr4_r + 4;
                    end
                    
                end
                
            end
            else begin
                out_addr1_w = out_addr1_r;
                out_addr2_w = out_addr2_r;
                out_addr3_w = out_addr3_r;
                out_addr4_w = out_addr4_r;
            end
        end
        default:begin
            out_addr1_w = 'bx;
            out_addr2_w = 'bx;
            out_addr3_w = 'bx;
            out_addr4_w = 'bx;
        end
    endcase  
end
//valid signal
always @(*) begin
    if((cs == TOP_PADDING && !conv_mode) || (cs == BOTTOM_PADDING_2 && conv_mode))begin
        S1_D1_valid_w = 1'b0;
    end
    else if(row_r[0])begin
        S1_D1_valid_w = 1'b1;
    end
    else begin
        S1_D1_valid_w = S1_D1_valid_r;
    end

    next_col_w = ((S == 1 && cnt_r == 63) || (S == 2 && cnt_r == 31))?1'b1:1'b0;
    S1_D2_valid_w = S1_D1_valid_r;
    S2_D1_valid_w = (S1_D1_valid_w)? ~S2_D1_valid_r:S2_D1_valid_r;
    S2_D2_valid_w = (S1_D2_valid_w)? ~S2_D2_valid_r:S2_D2_valid_r;
end

//input mapping
always @(*) begin
    if(cs == CONV && conv_in_valid_r)begin
        if( S == 1)begin
            if(col_r == 15)begin
                if(conv_mode)begin //calculate col 63,64,1,2
                    conv_0 = sram_Q[4];
                    conv_1 = sram_Q[6];
                    conv_2 = 0;
                    conv_3 = sram_Q[5];
                    conv_4 = sram_Q[7];
                    conv_5 = 0;
                    conv_6 = 0;
                    conv_7 = sram_Q[0];
                    conv_8 = sram_Q[2];
                    conv_9 = 0;
                    conv_10 = sram_Q[1];
                    conv_11 = sram_Q[3];
                end
                else begin
                    conv_0 = sram_Q[4];//calculate col 62,63,64,1
                    conv_1 = sram_Q[5];
                    conv_2 = sram_Q[6];
                    conv_3 = sram_Q[5];
                    conv_4 = sram_Q[6];
                    conv_5 = sram_Q[7];
                    conv_6 = sram_Q[6];
                    conv_7 = sram_Q[7];
                    conv_8 = 0;
                    conv_9 = 0;
                    conv_10 = sram_Q[0];
                    conv_11 = sram_Q[1];  
                end
            end
            else if(!col_r[0])begin
                if(conv_mode)begin
                    conv_0 = sram_Q[0];
                    conv_1 = sram_Q[2];
                    conv_2 = sram_Q[4];
                    conv_3 = sram_Q[1];
                    conv_4 = sram_Q[3];
                    conv_5 = sram_Q[5];
                    conv_6 = sram_Q[2];
                    conv_7 = sram_Q[4];
                    conv_8 = sram_Q[6];
                    conv_9 = sram_Q[3];
                    conv_10 = sram_Q[5];
                    conv_11 = sram_Q[7];  
                end
                else begin
                    conv_0 = sram_Q[0];
                    conv_1 = sram_Q[1];
                    conv_2 = sram_Q[2];
                    conv_3 = sram_Q[1];
                    conv_4 = sram_Q[2];
                    conv_5 = sram_Q[3];
                    conv_6 = sram_Q[2];
                    conv_7 = sram_Q[3];
                    conv_8 = sram_Q[4];
                    conv_9 = sram_Q[3];
                    conv_10 = sram_Q[4];
                    conv_11 = sram_Q[5]; 
                end
            end
            else begin
                if(conv_mode)begin
                    conv_0 = sram_Q[4];
                    conv_1 = sram_Q[6];
                    conv_2 = sram_Q[0];
                    conv_3 = sram_Q[5];
                    conv_4 = sram_Q[7];
                    conv_5 = sram_Q[1];
                    conv_6 = sram_Q[6];
                    conv_7 = sram_Q[0];
                    conv_8 = sram_Q[2];
                    conv_9 = sram_Q[7];
                    conv_10 = sram_Q[1];
                    conv_11 = sram_Q[3];  
                end
                else begin
                    conv_0 = sram_Q[4];
                    conv_1 = sram_Q[5];
                    conv_2 = sram_Q[6];
                    conv_3 = sram_Q[5];
                    conv_4 = sram_Q[6];
                    conv_5 = sram_Q[7];
                    conv_6 = sram_Q[6];
                    conv_7 = sram_Q[7];
                    conv_8 = sram_Q[0];
                    conv_9 = sram_Q[7];
                    conv_10 = sram_Q[0];
                    conv_11 = sram_Q[1];
                end
            end
        end
        else begin //S = 2
            if(conv_mode)begin
                conv_0 = (col_r == 0)? 0 :col_buffer[63];
                conv_1 = col_buffer2[63];
                conv_2 = sram_Q[2];
                conv_3 = col_buffer2[63];
                conv_4 = sram_Q[2];
                conv_5 = sram_Q[4];
                conv_6 = sram_Q[2];
                conv_7 = sram_Q[4];
                conv_8 = sram_Q[6];
                conv_9 = sram_Q[4];
                conv_10 = sram_Q[6];
                conv_11 = (col_r == 7)? 0:sram_Q[0];
            end
            else begin
                conv_0 = (col_r == 0)? 0 :col_buffer[63];
                conv_1 = sram_Q[0];
                conv_2 = sram_Q[1];
                conv_3 = sram_Q[1];
                conv_4 = sram_Q[2];
                conv_5 = sram_Q[3];
                conv_6 = sram_Q[3];
                conv_7 = sram_Q[4];
                conv_8 = sram_Q[5];
                conv_9 = sram_Q[5];
                conv_10 = sram_Q[6];
                conv_11 = sram_Q[7];
            end
        end
    end
    else begin
        conv_0 = 0;
        conv_1 = 0;
        conv_2 = 0;
        conv_3 = 0;
        conv_4 = 0;
        conv_5 = 0;
        conv_6 = 0;
        conv_7 = 0;
        conv_8 = 0;
        conv_9 = 0;
        conv_10 = 0;
        conv_11 = 0;   
    end

end


//reset ff
always @(posedge i_clk or negedge i_rst_n) begin
	if(!i_rst_n)begin
		cs <= READ;
        cnt_r <= 0;
        addr0_r <= 0;
        addr1_r <= 0;
        addr2_r <= 0;
        out1_r <= 0;
        out2_r <= 0;
        out3_r <= 0;
        out4_r <= 0;
        out_valid1_r <= 0;
        out_valid2_r <= 0;
        out_valid3_r <= 0;
        out_valid4_r <= 0;
        out_addr1_r <= 0;
        out_addr2_r <= 0;
        out_addr3_r <= 0;
        out_addr4_r <= 0;
        row_r <= 0;
        col_r <= 0;
        S1_D1_valid_r <= 0;
        S1_D2_valid_r <= 0;
        S2_D1_valid_r <= 0;
        S2_D2_valid_r <= 0;
        row_done_r <= 0;
        conv_in_valid_r <= 0;
        next_col_r <= 0;
        finish_r <= 0;
        ready_r <= 0;
        out_valid_r[0] <= 0;
        out_valid_r[1] <= 0;
        out_valid_r[2] <= 0;    
	end
	else begin
		cs <= ns;
        cnt_r <= cnt_w;
        addr0_r <= addr0_w;
        addr1_r <= addr1_w;
        addr2_r <= addr2_w;
        out1_r <= out1_w;
        out2_r <= out2_w;
        out3_r <= out3_w;
        out4_r <= out4_w;
        out_valid1_r <= out_valid1_w;
        out_valid2_r <= out_valid2_w;
        out_valid3_r <= out_valid3_w;
        out_valid4_r <= out_valid4_w;
        row_r <= row_w;
        col_r <= col_w;
        row_done_r <= row_done_w;
        conv_in_valid_r <= conv_in_valid_w;
        S1_D1_valid_r <= S1_D1_valid_w;
        S1_D2_valid_r <= S1_D2_valid_w;
        S2_D1_valid_r <= S2_D1_valid_w;
        S2_D2_valid_r <= S2_D2_valid_w;
        next_col_r <= next_col_w;
        out_addr1_r <= out_addr1_w;
        out_addr2_r <= out_addr2_w;
        out_addr3_r <= out_addr3_w;
        out_addr4_r <= out_addr4_w;
        finish_r <= finish_w;
        ready_r <= ready_w;
        out_valid_r[0] <= out_valid_w[0];
        out_valid_r[1] <= out_valid_w[1];
        out_valid_r[2] <= out_valid_w[2];

	end
end
//non reset ff
always @(posedge i_clk ) begin
    for(i = 0;i<9;i=i+1)begin
        weight_r[i] <= weight_w[i];
    end
end

always @(posedge i_clk) begin
    if(cs == CONV && conv_in_valid_r)begin
        if(conv_mode)begin
           col_buffer[0] <= sram_Q[6]; 
        end
        else begin
            col_buffer[0] <= sram_Q[7];
        end
        for(i = 1;i<64;i=i+1)begin
            col_buffer[i] <= col_buffer[i-1];
        end      
    end
end

always @(posedge i_clk) begin
    if(cs == READ && i_in_valid && cnt_r == 0)begin
        col_buffer2[0] <= i_in_data[31:24];
        for(i = 1;i<64;i=i+1)begin
            col_buffer2[i] <= col_buffer2[i-1];
        end 
    end
    else if(cs == CONV && conv_in_valid_r)begin
        col_buffer2[0] <= sram_Q[0];
        for(i = 1;i<64;i=i+1)begin
            col_buffer2[i] <= col_buffer2[i-1];
        end       
    end
end
barcode u_barcode(
	.i_in1(i_in_data[0]),
	.i_in2(i_in_data[8]),
	.i_in3(i_in_data[16]),
	.i_in4(i_in_data[24]),
	.i_clk(i_clk),
	.i_in_valid(i_in_valid),
	.i_rst_n(i_rst_n),
    .i_row_done_flag(row_done_r),
    .o_K(K),
    .o_S(S),
    .o_D(D)
);



conv u_conv(
    .i_clk(i_clk),
    .in_0(conv_0),
    .in_1(conv_1),
    .in_2(conv_2),
    .in_3(conv_3),
    .in_4(conv_4),
    .in_5(conv_5),
    .in_6(conv_6),
    .in_7(conv_7),
    .in_8(conv_8),
    .in_9(conv_9),
    .in_10(conv_10),
    .in_11(conv_11),
    .weight_6(weight_r[6]),	
	.weight_7(weight_r[7]),
	.weight_8(weight_r[8]),
	.weight_3(weight_r[3]),
	.weight_4(weight_r[4]),
	.weight_5(weight_r[5]),
	.weight_0(weight_r[0]),
	.weight_1(weight_r[1]),
	.weight_2(weight_r[2]),
    .conv_mode(conv_mode),
    .out_0(conv_out_1),
    .out_1(conv_out_2),
    .out_2(conv_out_3),
    .out_3(conv_out_4)
);
endmodule
