module conv (
    input i_clk,
    input [7:0] weight_0,
    input [7:0] weight_1,
    input [7:0] weight_2,
    input [7:0] weight_3,
    input [7:0] weight_4,
    input [7:0] weight_5,
    input [7:0] weight_6,
    input [7:0] weight_7,
    input [7:0] weight_8,
    input [7:0] in_0,
    input [7:0] in_1,
    input [7:0] in_2,
    input [7:0] in_3,
    input [7:0] in_4,
    input [7:0] in_5,
    input [7:0] in_6,
    input [7:0] in_7,
    input [7:0] in_8,
    input [7:0] in_9,
    input [7:0] in_10,
    input [7:0] in_11,
    input conv_mode,
    output [7:0] out_0,
    output [7:0] out_1,
    output [7:0] out_2,
    output [7:0] out_3
);
//5 x 12 window   
reg [7:0] slide_window[4:0][11:0];
reg [8:0] conv_0_in[8:0],conv_1_in[8:0],conv_2_in[8:0],conv_3_in[8:0];
integer i,j;
//input mapping


always @(*) begin
    if(!conv_mode)begin
        conv_0_in[0] = slide_window[0][0]; conv_1_in[0] = slide_window[0][3];
        conv_0_in[1] = slide_window[0][1]; conv_1_in[1] = slide_window[0][4]; 
        conv_0_in[2] = slide_window[0][2]; conv_1_in[2] = slide_window[0][5];
        conv_0_in[3] = slide_window[1][0]; conv_1_in[3] = slide_window[1][3];
        conv_0_in[4] = slide_window[1][1]; conv_1_in[4] = slide_window[1][4];
        conv_0_in[5] = slide_window[1][2]; conv_1_in[5] = slide_window[1][5];
        conv_0_in[6] = slide_window[2][0]; conv_1_in[6] = slide_window[2][3];
        conv_0_in[7] = slide_window[2][1]; conv_1_in[7] = slide_window[2][4];
        conv_0_in[8] = slide_window[2][2]; conv_1_in[8] = slide_window[2][5]; 
        conv_2_in[0] = slide_window[0][6]; conv_3_in[0] = slide_window[0][9];
        conv_2_in[1] = slide_window[0][7]; conv_3_in[1] = slide_window[0][10]; 
        conv_2_in[2] = slide_window[0][8]; conv_3_in[2] = slide_window[0][11];
        conv_2_in[3] = slide_window[1][6]; conv_3_in[3] = slide_window[1][9];
        conv_2_in[4] = slide_window[1][7]; conv_3_in[4] = slide_window[1][10];
        conv_2_in[5] = slide_window[1][8]; conv_3_in[5] = slide_window[1][11];
        conv_2_in[6] = slide_window[2][6]; conv_3_in[6] = slide_window[2][9];
        conv_2_in[7] = slide_window[2][7]; conv_3_in[7] = slide_window[2][10];
        conv_2_in[8] = slide_window[2][8]; conv_3_in[8] = slide_window[2][11]; 
    end
    else begin
        conv_0_in[0] = slide_window[0][0]; conv_1_in[0] = slide_window[0][3];
        conv_0_in[1] = slide_window[0][1]; conv_1_in[1] = slide_window[0][4]; 
        conv_0_in[2] = slide_window[0][2]; conv_1_in[2] = slide_window[0][5];
        conv_0_in[3] = slide_window[2][0]; conv_1_in[3] = slide_window[2][3];
        conv_0_in[4] = slide_window[2][1]; conv_1_in[4] = slide_window[2][4];
        conv_0_in[5] = slide_window[2][2]; conv_1_in[5] = slide_window[2][5];
        conv_0_in[6] = slide_window[4][0]; conv_1_in[6] = slide_window[4][3];
        conv_0_in[7] = slide_window[4][1]; conv_1_in[7] = slide_window[4][4];
        conv_0_in[8] = slide_window[4][2]; conv_1_in[8] = slide_window[4][5]; 
        conv_2_in[0] = slide_window[0][6]; conv_3_in[0] = slide_window[0][9];
        conv_2_in[1] = slide_window[0][7]; conv_3_in[1] = slide_window[0][10]; 
        conv_2_in[2] = slide_window[0][8]; conv_3_in[2] = slide_window[0][11];
        conv_2_in[3] = slide_window[2][6]; conv_3_in[3] = slide_window[2][9];
        conv_2_in[4] = slide_window[2][7]; conv_3_in[4] = slide_window[2][10];
        conv_2_in[5] = slide_window[2][8]; conv_3_in[5] = slide_window[2][11];
        conv_2_in[6] = slide_window[4][6]; conv_3_in[6] = slide_window[4][9];
        conv_2_in[7] = slide_window[4][7]; conv_3_in[7] = slide_window[4][10];
        conv_2_in[8] = slide_window[4][8]; conv_3_in[8] = slide_window[4][11]; 
    end
    
end
PE u_P0(
    .i_clk(i_clk),
    .weight_6(weight_6),	
	.weight_7(weight_7),
	.weight_8(weight_8),
	.weight_3(weight_3),
	.weight_4(weight_4),
	.weight_5(weight_5),
	.weight_0(weight_0),
	.weight_1(weight_1),
	.weight_2(weight_2),
    .in_0(conv_0_in[0]),
    .in_1(conv_0_in[1]),
    .in_2(conv_0_in[2]),
    .in_3(conv_0_in[3]),
    .in_4(conv_0_in[4]),
    .in_5(conv_0_in[5]),
    .in_6(conv_0_in[6]),
    .in_7(conv_0_in[7]),
    .in_8(conv_0_in[8]),
    .conv_out(out_0)

);
PE u_P1(
    .i_clk(i_clk),
    .weight_6(weight_6),	
	.weight_7(weight_7),
	.weight_8(weight_8),
	.weight_3(weight_3),
	.weight_4(weight_4),
	.weight_5(weight_5),
	.weight_0(weight_0),
	.weight_1(weight_1),
	.weight_2(weight_2),
    .in_0(conv_1_in[0]),
    .in_1(conv_1_in[1]),
    .in_2(conv_1_in[2]),
    .in_3(conv_1_in[3]),
    .in_4(conv_1_in[4]),
    .in_5(conv_1_in[5]),
    .in_6(conv_1_in[6]),
    .in_7(conv_1_in[7]),
    .in_8(conv_1_in[8]),
    .conv_out(out_1)

);
PE u_P2(
    .i_clk(i_clk),
    .weight_6(weight_6),	
	.weight_7(weight_7),
	.weight_8(weight_8),
	.weight_3(weight_3),
	.weight_4(weight_4),
	.weight_5(weight_5),
	.weight_0(weight_0),
	.weight_1(weight_1),
	.weight_2(weight_2),
    .in_0(conv_2_in[0]),
    .in_1(conv_2_in[1]),
    .in_2(conv_2_in[2]),
    .in_3(conv_2_in[3]),
    .in_4(conv_2_in[4]),
    .in_5(conv_2_in[5]),
    .in_6(conv_2_in[6]),
    .in_7(conv_2_in[7]),
    .in_8(conv_2_in[8]),
    .conv_out(out_2)

);
PE u_P3(
    .i_clk(i_clk),
    .weight_6(weight_6),	
	.weight_7(weight_7),
	.weight_8(weight_8),
	.weight_3(weight_3),
	.weight_4(weight_4),
	.weight_5(weight_5),
	.weight_0(weight_0),
	.weight_1(weight_1),
	.weight_2(weight_2),
    .in_0(conv_3_in[0]),
    .in_1(conv_3_in[1]),
    .in_2(conv_3_in[2]),
    .in_3(conv_3_in[3]),
    .in_4(conv_3_in[4]),
    .in_5(conv_3_in[5]),
    .in_6(conv_3_in[6]),
    .in_7(conv_3_in[7]),
    .in_8(conv_3_in[8]),
    .conv_out(out_3)

);

always @(posedge i_clk) begin
    slide_window[0][0] <= in_0; 
    slide_window[0][1] <= in_1;  
    slide_window[0][2] <= in_2;  
    slide_window[0][3] <= in_3;  
    slide_window[0][4] <= in_4;  
    slide_window[0][5] <= in_5; 
    slide_window[0][6] <= in_6;  
    slide_window[0][7] <= in_7;  
    slide_window[0][8] <= in_8;  
    slide_window[0][9] <= in_9;  
    slide_window[0][10] <= in_10;  
    slide_window[0][11] <= in_11;  
    for(i = 1;i<5;i=i+1)begin
        for(j = 0;j<12;j=j+1)begin
            slide_window[i][j] <= slide_window[i-1][j];
        end 
    end
end

endmodule


module PE (
    input i_clk,
    input [7:0] weight_0,
    input [7:0] weight_1,
    input [7:0] weight_2,
    input [7:0] weight_3,
    input [7:0] weight_4,
    input [7:0] weight_5,
    input [7:0] weight_6,
    input [7:0] weight_7,
    input [7:0] weight_8,
    input [8:0] in_0,
    input [8:0] in_1,
    input [8:0] in_2,
    input [8:0] in_3,
    input [8:0] in_4,
    input [8:0] in_5,
    input [8:0] in_6,
    input [8:0] in_7,
    input [8:0] in_8,
   
    output [7:0] conv_out
);
    

genvar gen_i;
integer i;

// adder tree stage 0
wire [15:0] mult_result[8:0];
wire [16:0] add0 = $signed(mult_result[0]) + $signed(mult_result[1]);
wire [16:0] add1 = $signed(mult_result[2]) + $signed(mult_result[3]);
wire [16:0] add2 = $signed(mult_result[4]) + $signed(mult_result[5]);
wire [16:0] add3 = $signed(mult_result[6]) + $signed(mult_result[7]);
reg [16:0] add0_r,add1_r,add2_r,add3_r;
reg [15:0] mult8_r;
// stage 1
wire [18:0] add0_1 = $signed(add0_r) + $signed(add1_r) + $signed(mult8_r);
wire [17:0] add1_1 = $signed(add2_r) + $signed(add3_r);
reg [18:0] add0_1_r; 
reg [17:0] add1_1_r;
//stage 2
wire [19:0] out_sum;
wire [13:0] round_sum;
assign out_sum = $signed(add0_1_r) + $signed(add1_1_r);
assign round_sum = {out_sum[19],out_sum[19:7]} + out_sum[6];
assign conv_out = ($signed(round_sum ) < 0)? 0 : ($signed(round_sum ) > 255)? 255:round_sum ;

generate
    wire [8:0] in_sign_ext[8:0];
    wire [7:0] weight[8:0];
    wire [16:0] mult_out[8:0];
    assign in_sign_ext[0] = {1'b0,in_0}; assign weight[0] = weight_0;
    assign in_sign_ext[1] = {1'b0,in_1}; assign weight[1] = weight_1;
    assign in_sign_ext[2] = {1'b0,in_2}; assign weight[2] = weight_2;
    assign in_sign_ext[3] = {1'b0,in_3}; assign weight[3] = weight_3;
    assign in_sign_ext[4] = {1'b0,in_4}; assign weight[4] = weight_4;
    assign in_sign_ext[5] = {1'b0,in_5}; assign weight[5] = weight_5;
    assign in_sign_ext[6] = {1'b0,in_6}; assign weight[6] = weight_6;
    assign in_sign_ext[7] = {1'b0,in_7}; assign weight[7] = weight_7;
    assign in_sign_ext[8] = {1'b0,in_8}; assign weight[8] = weight_8;
    for(gen_i = 0;gen_i < 9;gen_i = gen_i + 1)begin
        assign mult_result[gen_i] = mult_out[gen_i][15:0];
        DW_mult_pipe_inst u_mult_pipe(
            .inst_clk(i_clk),
            .inst_rst_n(),
            .inst_en(1'b1),
            .inst_tc(1'b1),
            .inst_a(weight[gen_i]),
            .inst_b(in_sign_ext[gen_i]),
            .product_inst(mult_out[gen_i])
        );
    
end

always @(posedge i_clk) begin
    mult8_r <= mult_result[8];
    add0_r <= add0;
    add1_r <= add1;
    add2_r <= add2;
    add3_r <= add3;
    add0_1_r <= add0_1;
    add1_1_r <= add1_1;
end

endgenerate
endmodule




module DW_mult_pipe_inst(inst_clk, inst_rst_n, inst_en, inst_tc, inst_a,
inst_b, product_inst );
parameter inst_a_width = 8;
parameter inst_b_width = 9;
parameter inst_num_stages = 2;
parameter inst_stall_mode = 1;
parameter inst_rst_mode = 0;
parameter inst_op_iso_mode = 0;
input [inst_a_width-1 : 0] inst_a;
input [inst_b_width-1 : 0] inst_b;
input inst_tc;
input inst_clk;
input inst_en;
input inst_rst_n;
output [inst_a_width+inst_b_width-1 : 0] product_inst;
// Instance of DW_mult_pipe
DW_mult_pipe #(inst_a_width, inst_b_width, inst_num_stages,
inst_stall_mode, inst_rst_mode, inst_op_iso_mode)
U1 (.clk(inst_clk), .rst_n(inst_rst_n), .en(inst_en),
.tc(inst_tc), .a(inst_a), .b(inst_b),
.product(product_inst) );
endmodule