module regfile(
    input clk,
    input rst_n,
    input we,
    input reg_w_Selct,
    input rs1_Select,
    input rs2_Select,
    input [31:0] wdata,
    input [4:0] rs1_addr,
    input [4:0] rs2_addr,
    input [4:0] rd_addr,
    output [31:0] rs1_data,
    output [31:0] rs2_data
);

integer i ;
reg [31:0] intReg[31:0],floatReg[31:0];

assign rs1_data = (rs1_Select)?floatReg[rs1_addr]:intReg[rs1_addr];
assign rs2_data = (rs2_Select)?floatReg[rs2_addr]:intReg[rs2_addr];
always @(posedge clk or negedge rst_n) begin
    if(!rst_n)begin
        for(i = 0;i<32;i=i+1)begin
            intReg[i] <= 0;
            floatReg[i] <= 0;
        end
    end
    else begin
        if(we) begin
            if(reg_w_Selct) begin
                floatReg[rd_addr] <= wdata;
            end
            else begin
                intReg[rd_addr] <= wdata;
            end
        end
    end
    
end
endmodule