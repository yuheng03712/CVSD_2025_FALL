module decoder (
    input [31:0] inst,
    output [6:0] funct7,
    output [2:0] funct3,
    output [6:0] opcode,
    output [4:0] rs1_addr,
    output [4:0] rs2_addr,
    output [4:0] rd_addr,
    output [31:0] imm_i,
    output [31:0] imm_s,
    output [31:0] imm_b,
    output [31:0] imm_u
);
    
assign funct7 = inst[31:25];
assign funct3 = inst[14:12];
assign opcode = inst[6:0];
assign rs1_addr = inst[19:15];
assign rs2_addr = inst[24:20];
assign rd_addr = inst[11:7];
assign imm_i = $signed({inst[31:20]});
assign imm_s = $signed({inst[31:25],inst[11:7]});
assign imm_b = $signed({inst[31],inst[7],inst[30:25],inst[11:8],1'b0});
assign imm_u = {inst[31:12],12'b0};


endmodule