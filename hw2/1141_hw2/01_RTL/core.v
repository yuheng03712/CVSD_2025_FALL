 module core #( // DO NOT MODIFY INTERFACE!!!
    parameter DATA_WIDTH = 32,
    parameter ADDR_WIDTH = 32
) ( 
    input i_clk,
    input i_rst_n,

    // Testbench IOs
    output [2:0] o_status, 
    output       o_status_valid,

    // Memory IOs
    output [ADDR_WIDTH-1:0] o_addr,
    output [DATA_WIDTH-1:0] o_wdata,
    output                  o_we,
    input  [DATA_WIDTH-1:0] i_rdata
);


localparam IDLE = 3'd0,IF = 3'd1,ID = 3'd2 ,EX = 3'd3,MEM = 3'd4, WB = 3'd5,NEXT_PC = 3'd6, PROCESS_END = 3'd7;
// ---------------------------------------------------------------------------
// Wires and Registers
// ---------------------------------------------------------------------------
// ---- Add your own wires and registers here if needed ---- //
reg [2:0] cs,ns;
reg IF_cnt_r,IF_cnt_w;
reg [2:0] status_r,status_w;
reg status_valid_r,status_valid_w;
reg [ADDR_WIDTH-1:0] addr_r,addr_w;
reg [DATA_WIDTH-1:0] wdata_r;
wire [DATA_WIDTH-1:0] wdata_w;
reg we_r;
wire we_w;
//pc
reg [31:0] inst_r,inst_w;
wire [31:0] pc;
wire next_inst_flag;
wire pc_invalid;
//decoder
wire [6:0] funct7;
wire [2:0] funct3;
wire [6:0] opcode;
wire [4:0] rs1_addr;
wire [4:0] rs2_addr;
wire [4:0] rd_addr;
wire [31:0] imm_i;
wire [31:0] imm_s;
wire [31:0] imm_b;
wire [31:0] imm_u;
//alu
wire branch,jalr,alu_invalid;
wire [31:0] alu_out;
//regfile
reg [31:0] rs1_r,rs2_r,rs1_w,rs2_w;
wire [31:0] rs1_data,rs2_data;
wire reg_we,reg_w_Selct,rs1_Select,rs2_Select;
wire reg_writeSel;
wire [31:0] reg_wdata;
// ---------------------------------------------------------------------------
// Continuous Assignment
// ---------------------------------------------------------------------------
// ---- Add your own wire data assignments here if needed ---- //
assign o_status_valid = status_valid_r;
assign o_status = status_r;
assign o_addr = addr_r;
assign o_wdata = wdata_r;
assign o_we = we_r;
//mux 2to1
assign reg_wdata = (reg_writeSel)?i_rdata:alu_out;
assign wdata_w = (ns == MEM)?rs2_r:wdata_r;
// ---------------------------------------------------------------------------
// Combinational Blocks
// ---------------------------------------------------------------------------
// ---- Write your conbinational block design here ---- //

always @(*) begin
    case (cs)
        IDLE: ns = IF;
        IF: ns = (IF_cnt_r == 1'b1)?ID:IF;
        ID: ns = EX;
        EX: ns = (alu_invalid || opcode == `OP_EOF)?PROCESS_END:MEM;
        MEM: ns = WB;
        WB: ns = NEXT_PC;
        NEXT_PC: ns = (pc_invalid)?PROCESS_END:IDLE;
        PROCESS_END: ns = PROCESS_END;
        default: ns = IDLE;
    endcase
end
always @(*) begin
    IF_cnt_w = (cs == IF)? IF_cnt_r + 1:IF_cnt_r;
    inst_w = (cs == IF && IF_cnt_r)?i_rdata:inst_r;
    rs1_w = (cs == ID)?rs1_data:rs1_r;
    rs2_w = (cs == ID)?rs2_data:rs2_r;
    case (ns)
        IF: addr_w = pc;
        MEM: addr_w = alu_out;
        default: addr_w = addr_r;
    endcase
    
    if(cs == EX && (alu_invalid || opcode == `OP_EOF ))begin
        status_w = (alu_invalid)?3'd5:3'd6;
        status_valid_w = 1;
    end
    else if(cs == NEXT_PC && pc_invalid)begin
        status_w = 3'd5;
        status_valid_w = 1;
    end
    else if(cs == NEXT_PC)begin
        status_w = status_out(opcode);
        status_valid_w = 1;
    end
    else begin
        status_w = status_r;
        status_valid_w = 0;
    end
end
// ---------------------------------------------------------------------------
// Sequential Block
// ---------------------------------------------------------------------------
// ---- Write your sequential block design here ---- //
always @(posedge i_clk or negedge i_rst_n) begin
    if(!i_rst_n)begin
        cs <= IDLE;
        status_valid_r <= 0;
        status_r <= 0;
        addr_r <= 0;
        wdata_r <= 0;
        we_r <= 0;
        IF_cnt_r <= 0;
        inst_r <= 0;
        rs1_r <= 0;
        rs2_r <= 0;
    end
    else begin
        cs <= ns;
        status_r <= status_w;
        status_valid_r <= status_valid_w;
        addr_r <= addr_w;
        wdata_r <= wdata_w;
        we_r <= we_w;
        IF_cnt_r <= IF_cnt_w;
        inst_r <= inst_w;
        rs1_r <= rs1_w;
        rs2_r <= rs2_w;
    end
    
    
end

program_counter u_pc(
    .clk(i_clk),
    .imm_b(imm_b),
    .imm_i(imm_i),
    .rst_n(i_rst_n),
    .branch(branch),
    .next_inst_flag(next_inst_flag),
    .rs1(rs1_r),
    .jalr(jalr),
    .pc(pc),
    .pc_invalid(pc_invalid)
);
decoder u_decoder(
    .inst(inst_r),
    .funct3(funct3),
    .funct7(funct7),
    .opcode(opcode),
    .rs1_addr(rs1_addr),
    .rs2_addr(rs2_addr),
    .rd_addr(rd_addr),
    .imm_i(imm_i),
    .imm_s(imm_s),
    .imm_b(imm_b),
    .imm_u(imm_u)

);
alu u_alu(
    .opcode(opcode),
    .funct7(funct7),
    .funct3(funct3),
    .operand_a(rs1_r),
    .operand_b(rs2_r),
    .pc(pc),
    .imm_i(imm_i),
    .imm_s(imm_s),
    .imm_u(imm_u),
    .alu_out(alu_out),
    .branch(branch),
    .jalr(jalr),
    .invalid(alu_invalid)
);
regfile u_regfile(
    .clk(i_clk),
    .rst_n(i_rst_n),
    .we(reg_we),
    .reg_w_Selct(reg_w_Selct),
    .wdata(reg_wdata),
    .rs1_addr(rs1_addr),
    .rs2_addr(rs2_addr),
    .rd_addr(rd_addr),
    .rs1_data(rs1_data),
    .rs2_data(rs2_data),
    .rs1_Select(rs1_Select),
    .rs2_Select(rs2_Select)
);
control u_control(
    .opcode(opcode),
    .funct7(funct7),
    .funct3(funct3),
    .state(cs),
    .nxt_state(ns),
    .reg_we(reg_we),
    .reg_w_Selct(reg_w_Selct),
    .rs1_Select(rs1_Select),
    .rs2_Select(rs2_Select),
    .next_inst_flag(next_inst_flag),
    .reg_writeSel(reg_writeSel),
    .mem_we_w(we_w)
);

function automatic [2:0] status_out;
    input [6:0] opcode;
    begin
        case (opcode)
             7'b0110011,7'b1010011: status_out = 3'd0;
             7'b0010011,7'b0000011,7'b1100111,7'b0000111: status_out = 3'd1;
             7'b0100011,7'b0100111: status_out = 3'd2;
             7'b1100011: status_out = 3'd3;
             7'b0010111: status_out = 3'd4;
             7'b1110011: status_out = 3'd6;
            default: status_out = 0;
        endcase
    end
endfunction
endmodule