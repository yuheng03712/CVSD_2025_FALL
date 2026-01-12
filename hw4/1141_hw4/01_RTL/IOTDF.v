`timescale 1ns/10ps
module IOTDF( clk, rst, in_en, iot_in, fn_sel, busy, valid, iot_out);
input          clk;
input          rst;
input          in_en;
input  [7:0]   iot_in;
input  [2:0]   fn_sel;
output         busy;
output         valid;
output [127:0] iot_out;


wire fn_F1 = ( fn_sel == 3'b001 );
wire fn_F2 = ( fn_sel == 3'b010 );
wire fn_F3 = ( fn_sel == 3'b011 );
wire fn_F4 = ( fn_sel == 3'b100 );

reg [3:0] cnt_r,cnt_w;

//F1、F2
reg [55:0] cipher_key_r,cipher_key_w;
wire [31:0] R,L,f_funct_out,L_xor_F;
wire [47:0] sub_key;
reg [127:0] in_r,in_w;
reg [127:0] data_r,data_w;
reg [2:0] circular_shift_mode;
wire [55:0] shift_out;
wire [63:0] DES_round_out ;
wire [63:0] DES_final_out; 
//F3
wire [2:0] crc_out;
reg [2:0] crc_out_r,crc_out_w;
reg [10:0] crc_in; 
//F4
wire [127:0] sort_out;
integer i;

//control
reg valid_r,valid_w;
reg input_flag_r,input_flag_w;
assign busy = 1'b0;
assign valid = valid_r;
//OUTPUT
reg [127:0] out_r,out_w;

assign iot_out = out_r;

assign sub_key = PC2(shift_out);
assign R = data_r[31:0];
assign L = data_r[63:32];
assign L_xor_F = L ^ f_funct_out;
assign DES_round_out = {R,L_xor_F};
assign DES_final_out = FP({DES_round_out[31:0],DES_round_out[63:32]});

//input buffer, input cnt
always @(*) begin
  cnt_w = cnt_r;
  in_w = in_r;
  if(in_en)begin
    cnt_w = cnt_r + 1;
    in_w[127 -:8] = iot_in;
    for(i = 119;i>= 0;i=i-1)
      in_w[i] = in_r[i+8];
  end

end


//control signal
always @(*) begin
  valid_w = (cnt_r == 15 && input_flag_r);
  input_flag_w = (cnt_r == 15)?1:input_flag_r;
end

//output
always @(*) begin
  out_w = out_r;
  if((fn_F1 || fn_F2) && cnt_r == 15)begin
    out_w = {data_r[127:64],DES_final_out};
  end
  else if(fn_F3 && cnt_r == 15) begin
    out_w = {125'd0,crc_out};
  end
  else if(fn_F4 && cnt_r == 15)begin
    out_w = sort_out;
  end
end

always @(*) begin
  data_w = data_r;
  if(cnt_r == 15)begin
    if(fn_F1 || fn_F2) data_w = {iot_in,in_r[127:72],IP(in_r[71:8])}; 
    else data_w = {iot_in,in_r[127:8]};
  end
  else if(fn_F1 || fn_F2)begin //63-0 bits is plaintext, 127-64 bits is key gen
    data_w[63:0] = DES_round_out;
  end
  else if(fn_F4)begin
    data_w = sort_out;
  end
end

always @(*) begin
  cipher_key_w = cipher_key_r;
  if(fn_F1 || fn_F2) begin
    if(cnt_r == 15) cipher_key_w = PC1({iot_in,in_r[127:72]});
    else begin
      cipher_key_w = shift_out;
    end
  end
  
end
always @(*) begin
  if(fn_F1) begin
    case (cnt_r)
      0,1,8,15: circular_shift_mode = 0; 
      default: circular_shift_mode = 1;
    endcase
  end
  else begin
    case (cnt_r)
      0: circular_shift_mode = 4; //UNCHANGE
      1,8,15: circular_shift_mode = 2;  //RIGHT 1 BITS 
      default: circular_shift_mode = 3; //RIGHT 2 BITS 
    endcase
  end
end

always @(*) begin
    crc_out_w = crc_out_r;
    if(fn_F3)begin
      crc_out_w = crc_out;
    end
  
end
always @(*) begin
  case(cnt_r)
    0: crc_in = data_r[127:117];                    
    1: crc_in = {crc_out_r, data_r[116:109]};      
    2: crc_in = {crc_out_r, data_r[108:101]};      
    3: crc_in = {crc_out_r, data_r[100:93]};       
    4: crc_in = {crc_out_r, data_r[92:85]};        
    5: crc_in = {crc_out_r, data_r[84:77]};        
    6: crc_in = {crc_out_r, data_r[76:69]};        
    7: crc_in = {crc_out_r, data_r[68:61]};        
    8: crc_in = {crc_out_r, data_r[60:53]};        
    9: crc_in = {crc_out_r, data_r[52:45]};        
    10: crc_in = {crc_out_r, data_r[44:37]};       
    11: crc_in = {crc_out_r, data_r[36:29]};       
    12: crc_in = {crc_out_r, data_r[28:21]};       
    13: crc_in = {crc_out_r, data_r[20:13]};       
    14: crc_in = {crc_out_r, data_r[12:5]};        
    15: crc_in = {crc_out_r, data_r[4:0], 3'b0};   
    default: crc_in = 'bx;
  endcase

  
end

//=====================
// sequential block
//=====================

//non reset ff 
always @(posedge clk ) begin
  in_r <= in_w;
  data_r <= data_w;
  cipher_key_r <= cipher_key_w;
  crc_out_r <= crc_out_w;
  out_r <= out_w;
end
//reset ff
always @(posedge clk or posedge rst) begin
  if(rst) begin
    cnt_r <= 0;
    valid_r <= 0;
    input_flag_r <= 0;
  end
  else begin
    cnt_r <= cnt_w;
    valid_r <= valid_w;
    input_flag_r <= input_flag_w;
  end
end

//====================
// instanece block
//====================

F_Funct u_F_Funct(
  .i_key(sub_key),
  .i_R(R),
  .o_F(f_funct_out)
);

circular_shifter u_circular_shifter(
  .in(cipher_key_r),
  .func(circular_shift_mode),
  .shift_out(shift_out)
);

CRC u_CRC(
  .i_crc(crc_in),
  .o_crc_out(crc_out)
);

odd_even_sort u_odd_even_sort(
  .i_in(data_r),
  .mode(cnt_r[0]),
  .o_out(sort_out)
);

//====================
// function block
//====================
function automatic [63:0] IP;
  input [63:0] IP_in;
  begin
    IP = {IP_in[6],  IP_in[14], IP_in[22], IP_in[30],  // bits 63:60
          IP_in[38], IP_in[46], IP_in[54], IP_in[62],  // bits 59:56
          IP_in[4],  IP_in[12], IP_in[20], IP_in[28],  // bits 55:52
          IP_in[36], IP_in[44], IP_in[52], IP_in[60],  // bits 51:48
          IP_in[2],  IP_in[10], IP_in[18], IP_in[26],  // bits 47:44
          IP_in[34], IP_in[42], IP_in[50], IP_in[58],  // bits 43:40
          IP_in[0],  IP_in[8],  IP_in[16], IP_in[24],  // bits 39:36
          IP_in[32], IP_in[40], IP_in[48], IP_in[56],  // bits 35:32
          IP_in[7],  IP_in[15], IP_in[23], IP_in[31],  // bits 31:28
          IP_in[39], IP_in[47], IP_in[55], IP_in[63],  // bits 27:24
          IP_in[5],  IP_in[13], IP_in[21], IP_in[29],  // bits 23:20
          IP_in[37], IP_in[45], IP_in[53], IP_in[61],  // bits 19:16
          IP_in[3],  IP_in[11], IP_in[19], IP_in[27],  // bits 15:12
          IP_in[35], IP_in[43], IP_in[51], IP_in[59],  // bits 11:8
          IP_in[1],  IP_in[9],  IP_in[17], IP_in[25],  // bits 7:4
          IP_in[33], IP_in[41], IP_in[49], IP_in[57]}; // bits 3:0
  end  
endfunction

function automatic [55:0] PC1;
  input [63:0] PC1_in;
  begin
    PC1 = {PC1_in[7],   PC1_in[15],  PC1_in[23],  PC1_in[31],  // bits 55:52
               PC1_in[39],  PC1_in[47],  PC1_in[55],  PC1_in[63],  // bits 51:48
               PC1_in[6],   PC1_in[14],  PC1_in[22],  PC1_in[30],  // bits 47:44
               PC1_in[38],  PC1_in[46],  PC1_in[54],  PC1_in[62],  // bits 43:40
               PC1_in[5],   PC1_in[13],  PC1_in[21],  PC1_in[29],  // bits 39:36
               PC1_in[37],  PC1_in[45],  PC1_in[53],  PC1_in[61],  // bits 35:32
               PC1_in[4],   PC1_in[12],  PC1_in[20],  PC1_in[28],  // bits 31:28
               PC1_in[1],   PC1_in[9],   PC1_in[17],  PC1_in[25],  // bits 27:24
               PC1_in[33],  PC1_in[41],  PC1_in[49],  PC1_in[57],  // bits 23:20
               PC1_in[2],   PC1_in[10],  PC1_in[18],  PC1_in[26],  // bits 19:16
               PC1_in[34],  PC1_in[42],  PC1_in[50],  PC1_in[58],  // bits 15:12
               PC1_in[3],   PC1_in[11],  PC1_in[19],  PC1_in[27],  // bits 11:8
               PC1_in[35],  PC1_in[43],  PC1_in[51],  PC1_in[59],  // bits 7:4
               PC1_in[36],  PC1_in[44],  PC1_in[52],  PC1_in[60]}; // bits 3:0
  end  
endfunction
 
function automatic [47:0] PC2;
  input [55:0] PC2_in;
  begin
    PC2 = {PC2_in[42], PC2_in[39], PC2_in[45], PC2_in[32],  // bits 47:44
               PC2_in[55], PC2_in[51], PC2_in[53], PC2_in[28],  // bits 43:40
               PC2_in[41], PC2_in[50], PC2_in[35], PC2_in[46],  // bits 39:36
               PC2_in[33], PC2_in[37], PC2_in[44], PC2_in[52],  // bits 35:32
               PC2_in[30], PC2_in[48], PC2_in[40], PC2_in[49],  // bits 31:28
               PC2_in[29], PC2_in[36], PC2_in[43], PC2_in[54],  // bits 27:24
               PC2_in[15], PC2_in[4],  PC2_in[25], PC2_in[19],  // bits 23:20
               PC2_in[9],  PC2_in[1],  PC2_in[26], PC2_in[16],  // bits 19:16
               PC2_in[5],  PC2_in[11], PC2_in[23], PC2_in[8],   // bits 15:12
               PC2_in[12], PC2_in[7],  PC2_in[17], PC2_in[0],   // bits 11:8
               PC2_in[22], PC2_in[3],  PC2_in[10], PC2_in[14],  // bits 7:4
               PC2_in[6],  PC2_in[20], PC2_in[27], PC2_in[24]}; // bits 3:0
  end  
endfunction


function automatic [63:0] FP;
  input [63:0] FP_in;
  begin
    FP = {FP_in[24], FP_in[56], FP_in[16], FP_in[48],  // bits 63:60
          FP_in[8],  FP_in[40], FP_in[0],  FP_in[32],  // bits 59:56
          FP_in[25], FP_in[57], FP_in[17], FP_in[49],  // bits 55:52
          FP_in[9],  FP_in[41], FP_in[1],  FP_in[33],  // bits 51:48
          FP_in[26], FP_in[58], FP_in[18], FP_in[50],  // bits 47:44
          FP_in[10], FP_in[42], FP_in[2],  FP_in[34],  // bits 43:40
          FP_in[27], FP_in[59], FP_in[19], FP_in[51],  // bits 39:36
          FP_in[11], FP_in[43], FP_in[3],  FP_in[35],  // bits 35:32
          FP_in[28], FP_in[60], FP_in[20], FP_in[52],  // bits 31:28
          FP_in[12], FP_in[44], FP_in[4],  FP_in[36],  // bits 27:24
          FP_in[29], FP_in[61], FP_in[21], FP_in[53],  // bits 23:20
          FP_in[13], FP_in[45], FP_in[5],  FP_in[37],  // bits 19:16
          FP_in[30], FP_in[62], FP_in[22], FP_in[54],  // bits 15:12
          FP_in[14], FP_in[46], FP_in[6],  FP_in[38],  // bits 11:8
          FP_in[31], FP_in[63], FP_in[23], FP_in[55],  // bits 7:4
          FP_in[15], FP_in[47], FP_in[7],  FP_in[39]}; // bits 3:0
  end  
endfunction

endmodule

