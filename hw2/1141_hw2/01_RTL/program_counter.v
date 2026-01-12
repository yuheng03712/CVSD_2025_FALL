module program_counter(
    input [31:0] imm_i,
    input [31:0] imm_b,
    input clk,
    input rst_n,
    input next_inst_flag,
    input branch,
    input [31:0] rs1,
    input jalr,
    output reg [31:0] pc,
    output pc_invalid
);

reg [31:0] pc_w;
assign pc_invalid = ($signed(pc_w) > 4095 || $signed(pc_w) < 0);
always @(*) begin
    if(next_inst_flag)begin
        if(branch) begin
            pc_w = pc + imm_b;
        end
        else if(jalr) begin
            pc_w = (rs1 + imm_i) & (~(32'b1));
        end
        else pc_w = pc + 4;
    end
    else begin
        pc_w = pc;
    end
end



always @(posedge clk or negedge rst_n ) begin
    if(!rst_n)begin
        pc <= 0;
    end
    else begin
        pc <= pc_w;
    end
    
end
endmodule