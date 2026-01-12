//`include "../00_TB/define.v"
module control(
    input [6:0] opcode,
    input [6:0] funct7,
    input [2:0] funct3,
    input [2:0] state,
    input [2:0] nxt_state,
    //output reg reg_re,
    output reg reg_we,
    output reg rs1_Select,
    output reg rs2_Select,
    output reg reg_w_Selct,
    output reg reg_writeSel,
    output reg next_inst_flag,
    
    output reg mem_we_w
);
localparam IDLE = 3'd0,IF = 3'd1,ID = 3'd2 ,EX = 3'd3,MEM = 3'd4, WB = 3'd5,NEXT_PC = 3'd6, PROCESS_END = 3'd7;
always @(*) begin

    rs1_Select = (opcode == `OP_FSUB && funct7 == `FUNCT7_FSUB && funct3 == `FUNCT3_FSUB) ||
                 (opcode == `OP_FMUL && funct7 == `FUNCT7_FMUL && funct3 == `FUNCT3_FMUL) ||
                 (opcode == `OP_FCVTWS && funct7 == `FUNCT7_FCVTWS && funct3 == `FUNCT3_FCVTWS)||
                 (opcode == `OP_FCLASS && funct7 == `FUNCT7_FCLASS && funct3 == `FUNCT3_FCLASS);
                 
    rs2_Select = (opcode == `OP_FSUB && funct7 == `FUNCT7_FSUB && funct3 == `FUNCT3_FSUB) ||
                 (opcode == `OP_FMUL && funct7 == `FUNCT7_FMUL && funct3 == `FUNCT3_FMUL) ||
                 (opcode == `OP_FSW && funct3 == `FUNCT3_FSW);
                 
    reg_w_Selct = (opcode == `OP_FSUB && funct7 == `FUNCT7_FSUB && funct3 == `FUNCT3_FSUB) ||
                  (opcode == `OP_FMUL && funct7 == `FUNCT7_FMUL && funct3 == `FUNCT3_FMUL) ||
                  (opcode == `OP_FLW && funct3 == `FUNCT3_FLW);
           
    reg_we =  (~(opcode == 7'b1100011 || opcode == 7'b0100011 || opcode == 7'b0100111)) && (state == WB) ; //only S B type dont need write to register

    next_inst_flag = (state == NEXT_PC);
    reg_writeSel = (opcode == `OP_LW && funct3 == `FUNCT3_LW) || (opcode == `OP_FLW && funct3 == `FUNCT3_FLW);
    mem_we_w = ((nxt_state == MEM) && opcode == `OP_FSW && funct3 == `FUNCT3_FSW) || ((nxt_state == MEM) && opcode == `OP_SW && funct3 == `FUNCT3_SW);
    //mem_we_w = ((state == EX) && opcode == `OP_FSW && funct3 == `FUNCT3_FSW) || ((state == EX) && opcode == `OP_SW && funct3 == `FUNCT3_SW);
end
endmodule