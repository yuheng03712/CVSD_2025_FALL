module alu #(
    parameter INST_W = 4,
    parameter INT_W  = 6,
    parameter FRAC_W = 10,
    parameter DATA_W = INT_W + FRAC_W
)(
    input                      i_clk,
    input                      i_rst_n,

    input                      i_in_valid,
    output                     o_busy,
    input         [INST_W-1:0] i_inst,
    input  signed [DATA_W-1:0] i_data_a,
    input  signed [DATA_W-1:0] i_data_b,

    output                     o_out_valid,
    output        [DATA_W-1:0] o_data
);
localparam IDLE = 2'd0,BUSY = 2'd1,DONE = 2'd2;
localparam MAX = 16'h7fff;
localparam MIN = 16'h8000;
localparam ACC_MAX = 36'h7ffffffff;
localparam ACC_MIN = 36'h800000000;
localparam FIX_NEG_1_6 = 16'hff55; //Q6.10
localparam FIX_1_120 = 16'h0009; //Q6.10
//FSM
reg [1:0] cs,ns;
//output FF & comb
reg out_valid,out_valid_nxt;
reg busy,busy_nxt;
reg [DATA_W-1:0] out_data,out_data_nxt;
//input FF & comb
reg [INST_W-1:0] inst_r,inst_r_nxt;
reg [DATA_W-1:0] op_a,op_b,op_a_nxt,op_b_nxt;
//add sub
reg [DATA_W:0] add,sub;
//mac
reg [36:0] mac;
reg [35:0] acc,acc_nxt; //Q16.20
//RR LRCW
reg [0:31] cont;
reg [31:0] cont_shfit;
reg [4:0] cnt;
//sin
reg [33:0] A_POWER_3;
reg [55:0] A_POWER_5;
reg [46:0] numerator_1;
reg [70:0] numerator_2;
reg [71:0] sin;
//matrix transpose
reg [2:0] mt_cnt,mt_cnt_nxt;
reg [15:0] mt_col[7:0],mt_col_nxt[7:0];
//others
integer i;
reg [27:0] before_sat;
wire maxtirx_in = (i_in_valid && i_inst == 4'b1001); //determine if the input is for matrix transpose
//connect output FF
assign o_out_valid = out_valid;
assign o_busy = busy;
assign o_data = out_data;
//FSM
always @(*)begin
    case (cs)
        IDLE: ns = (i_in_valid && (i_inst != 4'b1001 || mt_cnt == 7))?BUSY:IDLE;
        BUSY: ns = DONE;
        DONE: ns = (inst_r != 4'b1001 || (mt_cnt == 7))?IDLE:DONE;
        default: ns = IDLE;
    endcase
end
//output & input
always @(*) begin
    busy_nxt = (ns != IDLE);
    out_valid_nxt = (ns == DONE);
    inst_r_nxt = (i_in_valid)?i_inst:inst_r;
    op_a_nxt = (i_in_valid)?i_data_a:op_a;
    op_b_nxt = (i_in_valid)?i_data_b:op_b;
end
//operation
always @(*) begin
    acc_nxt = acc;
    case(inst_r)
        4'b0000:begin
            add = $signed(op_a) + $signed(op_b); //Q6.10 + Q6.10 = Q7.10
            before_sat = $signed({{11{add[DATA_W]}},add});
            out_data_nxt = saturate(before_sat);
        end
        4'b0001:begin//Q6.10 - Q6.10 = Q7.10
            sub = $signed(op_a) - $signed(op_b);
            before_sat = $signed({{11{sub[DATA_W]}},sub});
            out_data_nxt = saturate(before_sat);
        end
        4'b0010:begin
            mac =  $signed(op_a) * $signed(op_b) + $signed(acc); //Q12.20 + Q16.20 = Q17.20
            before_sat = round(mac);
            out_data_nxt = saturate(before_sat);
            if(cs == BUSY)begin
                acc_nxt = ($signed(mac) > $signed(ACC_MAX))?ACC_MAX:($signed(mac) < $signed(ACC_MIN))?ACC_MIN:mac[0+:36];
            end
            else 
                acc_nxt = acc;
        end
        4'b0011:begin
            //i_data_a is guaranteed to be between 1.0 and -1.0.then Q2.10 is enough
            A_POWER_3 = $signed(op_a[0+:12])*$signed(op_a[0+:12])*$signed(op_a[0+:12]); //Q2.10 -> Q4.30
            A_POWER_5 = $signed(op_a[0+:12])*$signed(op_a[0+:12])*$signed(op_a[0+:12])*$signed(op_a[0+:12])*$signed(op_a[0+:12]); //Q2.10 -> Q6.50
            numerator_1 = $signed(FIX_NEG_1_6[0+:11])*$signed(A_POWER_3); //$signed(FIX_NEG_1_6)*$signed(A_POWER_3) Q1.10 * Q6.30 = Q7.40
            numerator_2 = $signed(FIX_1_120[0+:11])*$signed(A_POWER_5); //$signed(FIX_1_120)*$signed(A_POWER_5) Q1.10 * Q10.50 = Q11.60
            sin = $signed({op_a[0+:12],{50{1'b0}}}) + $signed({numerator_1,{20{1'b0}}}) + $signed(numerator_2); //the sin result wont exceed [-2,2). Q12.60
            before_sat = round({{5{sin[71]}},sin[71:40]});//Q17.20
            out_data_nxt = saturate(before_sat);
        end
        4'b0100:begin
            out_data_nxt = (op_a >> 1) ^ op_a;
        end
        4'b0101:begin
            cnt = cpop(op_a);
            cont = {op_b,~op_b};
            cont_shfit = cont << cnt;
            out_data_nxt = cont_shfit[31-:16];
        end
        4'b0110:begin
            cont = {op_a,op_a};
            cont_shfit = cont >> op_b;
            out_data_nxt = cont_shfit[0+:16];
        end
        4'b0111:begin
            out_data_nxt = {11'b0,clz(op_a)};
        end
        4'b1000:begin
            for(i =0;i<DATA_W;i=i+1)begin
                if(i >= 0 && i <=12)
                    out_data_nxt[i] = (op_a[i+:4] == op_b[(15-i)-:4]);
                else out_data_nxt[i] = 0;
            end
        end
        4'b1001:begin
            for(i = 0;i<8;i=i+1)begin
                out_data_nxt[15-(i*2)-:2] = mt_col[i][15-:2];
            end
        end
        default:begin
            out_data_nxt = 0;
        end
    endcase
end
//counter for matrix transpose operation
always @(*) begin
    case (cs)
        IDLE: mt_cnt_nxt = (maxtirx_in) ? mt_cnt + 1 : mt_cnt;
        BUSY: mt_cnt_nxt = 0;
        DONE: mt_cnt_nxt = (inst_r == 4'b1001)?mt_cnt + 1 : 0;
        default: mt_cnt_nxt = mt_cnt;
    endcase
end
//matrix regs
always @(*) begin
    case (cs)
        IDLE:begin
            mt_col_nxt [7] = (maxtirx_in)?i_data_a:mt_col[7];
            for(i=0;i<7;i=i+1)
                mt_col_nxt[i] = (maxtirx_in)?mt_col[i+1]:mt_col[i];
        end
        BUSY,DONE:begin
            for(i=0;i<8;i=i+1)
                mt_col_nxt[i] = {mt_col[i][13:0],2'b0};
        end
        default:begin
            for(i=0;i<8;i=i+1)
                mt_col_nxt[i] = mt_col[i];
        end
    endcase
 
end
//Sequential part
always @(posedge i_clk or negedge i_rst_n ) begin
    if(!i_rst_n)begin
        //FSM
        cs <= IDLE;
        //output FF
        out_valid <= 0;
        busy <= 0;
        out_data <= 0;
        //others
        inst_r <= 0;
        acc <= 0;
        op_a <= 0;
        op_b <= 0;
        mt_cnt <= 0;
        for(i=0;i<8;i=i+1)
            mt_col[i] <= 0;
    end
    else begin
        //FSM
        cs <= ns;
        //output FF
        out_valid <= out_valid_nxt;
        out_data <= out_data_nxt;
        busy <= busy_nxt;
        //others
        inst_r <= inst_r_nxt; 
        op_a <= op_a_nxt;
        op_b <= op_b_nxt;
        acc <= acc_nxt;
        mt_cnt <= mt_cnt_nxt;
        mt_col[7] <= mt_col_nxt[7];
        for(i=0;i<7;i=i+1)
            mt_col[i] <= mt_col_nxt[i];
    end
end

function automatic [DATA_W-1:0] saturate;
    input [27:0] data; //Q18.10
    begin
        saturate = ($signed(data) > $signed(MAX))?MAX:($signed(data) < $signed(MIN))?MIN:data[0+:16];
    end
endfunction

function automatic [27:0] round; //Q18.10
    input [36:0] data; //Q17.20
    reg [28:0] round_tmp;
    begin
        round_tmp = {data[36],data[36-:27]} + data[FRAC_W-1];
        round = round_tmp[0+:28];
    end
endfunction

function automatic [4:0] clz;
    input [DATA_W-1:0] data;
    integer i;
    begin
       clz = DATA_W;
        for(i = 0;i<DATA_W ;i=i+1)begin
            if(data[i])
                clz = DATA_W - i - 1;
        end     
    end
endfunction

function automatic [4:0] cpop;
    input [DATA_W-1:0] data;
    reg [4:0] count;
    begin
        count = data[0] + data[1] + data[2] + data[3] +
                data[4] + data[5] + data[6] + data[7] +
                data[8] + data[9] + data[10] + data[11] +
                data[12] + data[13] + data[14] + data[15];
        cpop = count;
    end
endfunction
endmodule
