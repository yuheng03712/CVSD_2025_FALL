// generator polynomial = x^3 + x^2 + 1
module CRC(
input   [10:0] i_crc,
output   [2:0] o_crc_out);

assign o_crc_out[2] =  i_crc[10] ^ i_crc[9] ^ i_crc[6] ^ i_crc[4] ^ i_crc[3] ^ i_crc[2];
assign o_crc_out[1] =  i_crc[8] ^ i_crc[6] ^ i_crc[5] ^ i_crc[4] ^ i_crc[1];
assign o_crc_out[0] =  i_crc[10] ^ i_crc[7] ^ i_crc[5] ^ i_crc[4] ^ i_crc[3] ^ i_crc[0];

endmodule