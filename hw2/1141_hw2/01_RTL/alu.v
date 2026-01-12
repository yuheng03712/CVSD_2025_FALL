//`include "../00_TB/define.v"
module alu(
    input [6:0] opcode,
    input [6:0] funct7,
    input [2:0] funct3,
    input [31:0] operand_a,
    input [31:0] operand_b,
    input [31:0] pc,
    input [31:0] imm_i,
    input [31:0] imm_s,
    input [31:0] imm_u,
    output reg [31:0] alu_out,
    output reg branch,
    output reg invalid,
    output reg jalr
);
//fp_sub
wire [31:0] fp_sub_out;
wire fp_sub_Overflow,fp_sub_Underflow;
//fp_mult
wire [31:0] fp_mult_out;
wire fp_mult_Overflow,fp_mult_Underflow;
//fp2int
wire [31:0] fp2int_out;
wire fp2int_Overflow;
//fp_class
wire [31:0] fp_class_out;

reg [31:0] neg_operand_b;
always @(*) begin
    branch = 0;
    invalid = 0;
    jalr = 0;
    case (1'b1)
        (opcode == `OP_SUB && funct7 == `FUNCT7_SUB && funct3 == `FUNCT3_SUB):begin
            neg_operand_b = - operand_b;
            alu_out = operand_a + neg_operand_b;
            invalid = ((~operand_a[31]) && (~neg_operand_b[31]) && alu_out[31] ) || (operand_a[31] && neg_operand_b[31] && (~alu_out[31]) ); //Overflow

        end
        (opcode == `OP_ADDI && funct3 == `FUNCT3_ADDI):begin
            alu_out = operand_a + imm_i;
            invalid = ((~operand_a[31]) && (~imm_i[31]) && alu_out[31] ) || (operand_a[31] && imm_i[31] && (~alu_out[31]) ); //Overflow
            
        end
        (opcode == `OP_LW && funct3 == `FUNCT3_LW):begin
            alu_out = operand_a + imm_i;
            invalid = ($signed(alu_out) < 4096 || $signed(alu_out) > 8191 ); //check if address is in data section of mem
            
        end
        (opcode == `OP_SW && funct3 == `FUNCT3_SW):begin
            alu_out = operand_a + imm_s;
            invalid = ($signed(alu_out) < 4096 || $signed(alu_out) > 8191 ); //check if address is in data section of mem
        end
        (opcode == `OP_BEQ && funct3 == `FUNCT3_BEQ):begin
            alu_out = 0;
            branch = (operand_a == operand_b);
        end
        (opcode == `OP_BLT && funct3 == `FUNCT3_BLT):begin
            alu_out = 0;
            branch = ($signed(operand_a) < $signed(operand_b));
        end
        (opcode == `OP_JALR && funct3 == `FUNCT3_JALR):begin
            alu_out = pc + 4;
            jalr = 1;
        end
        (opcode == `OP_AUIPC):begin
            alu_out = pc + imm_u;
        end
        (opcode == `OP_SLT && funct7 == `FUNCT7_SLT && funct3 == `FUNCT3_SLT):begin
            alu_out = ($signed(operand_a) < $signed(operand_b))?32'b1:32'b0;
        end
        (opcode == `OP_SRL && funct7 == `FUNCT7_SRL && funct3 == `FUNCT3_SRL):begin
            alu_out = operand_a >> operand_b;
        end
        (opcode == `OP_FSUB && funct7 == `FUNCT7_FSUB && funct3 == `FUNCT3_FSUB):begin
            invalid = isNaNorINF(operand_a) || isNaNorINF(operand_b) || fp_sub_Overflow || fp_sub_Underflow;
            alu_out = fp_sub_out;
        end
        (opcode == `OP_FMUL && funct7 == `FUNCT7_FMUL && funct3 == `FUNCT3_FMUL):begin
            invalid = isNaNorINF(operand_a) || isNaNorINF(operand_b) || fp_mult_Overflow || fp_mult_Underflow;
            alu_out = fp_mult_out;
        end
        (opcode == `OP_FCVTWS && funct7 == `FUNCT7_FCVTWS && funct3 == `FUNCT3_FCVTWS):begin
            invalid = isNaNorINF(operand_a) || fp2int_Overflow;
            alu_out = fp2int_out;
        end
        (opcode == `OP_FCLASS && funct7 == `FUNCT7_FCLASS && funct3 == `FUNCT3_FCLASS):begin
            alu_out = fp_class_out;
        end
        (opcode == `OP_FLW && funct3 == `FUNCT3_FLW):begin
            alu_out = operand_a + imm_i;
            invalid = ($signed(alu_out) < 4096 || $signed(alu_out) > 8191 ); //check if address is in data section of mem
        end
        (opcode == `OP_FSW && funct3 == `FUNCT3_FSW):begin
            alu_out = operand_a + imm_s;
            invalid = ($signed(alu_out) < 4096 || $signed(alu_out) > 8191 ); //check if address is in data section of mem
        end
        //EOF
        default: alu_out = 0;
    endcase
end

fp_sub u_fp_sub(
    .a(operand_a),
    .b(operand_b),
    .result(fp_sub_out),
    .Overflow(fp_sub_Overflow),
    .Underflow(fp_sub_Underflow)
);
fp_mult u_fp_mult(
    .a(operand_a),
    .b(operand_b),
    .result(fp_mult_out),
    .Overflow(fp_mult_Overflow),
    .Underflow(fp_mult_Underflow)
);
fp_class u_fp_class(
    .fp_in(operand_a),
    .fclass_out(fp_class_out)
);
fp2int u_fp2int(
    .fp_in(operand_a),
    .int_out(fp2int_out),
    .Overflow(fp2int_Overflow)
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