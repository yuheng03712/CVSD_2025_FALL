`timescale 1ns/100ps
`define CYCLE       10.0
`define HCYCLE      (`CYCLE/2)
`define MAX_CYCLE   120000

`ifdef p0
    `define Inst "../00_TB/PATTERN/p0/inst.dat"
	`define Status "../00_TB/PATTERN/p0/status.dat"
	`define Data "../00_TB/PATTERN/p0/data.dat"
	`define S_len 69
`elsif p1
    `define Inst "../00_TB/PATTERN/p1/inst.dat"
	`define Status "../00_TB/PATTERN/p1/status.dat"
	`define Data "../00_TB/PATTERN/p1/data.dat"
	`define S_len 12
`elsif p2
	`define Inst "../00_TB/PATTERN/p2/inst.dat"
	`define Status "../00_TB/PATTERN/p2/status.dat"
	`define Data "../00_TB/PATTERN/p2/data.dat"
	`define S_len 45
`elsif p3
	`define Inst "../00_TB/PATTERN/p3/inst.dat"
	`define Status "../00_TB/PATTERN/p3/status.dat"
	`define Data "../00_TB/PATTERN/p3/data.dat"
	`define S_len 510
`elsif p4
	`define Inst "../00_TB/PATTERN/p4/inst.dat"
	`define Status "../00_TB/PATTERN/p4/status.dat"
	`define Data "../00_TB/PATTERN/p4/data.dat"
	`define S_len 11
`elsif p5
	`define Inst "../00_TB/PATTERN/p5/inst.dat"
	`define Status "../00_TB/PATTERN/p5/status.dat"
	`define Data "../00_TB/PATTERN/p5/data.dat"
	`define S_len 25
`elsif p6
	`define Inst "../00_TB/PATTERN/p6/inst.dat"
	`define Status "../00_TB/PATTERN/p6/status.dat"
	`define Data "../00_TB/PATTERN/p6/data.dat"
	`define S_len 65
`elsif p7
	`define Inst "../00_TB/PATTERN/p7/inst.dat"
	`define Status "../00_TB/PATTERN/p7/status.dat"
	`define Data "../00_TB/PATTERN/p7/data.dat"
	`define S_len 9
`elsif p8
	`define Inst "../00_TB/PATTERN/p8/inst.dat"
	`define Status "../00_TB/PATTERN/p8/status.dat"
	`define Data "../00_TB/PATTERN/p8/data.dat"
	`define S_len 8
`elsif p9
	`define Inst "../00_TB/PATTERN/p9/inst.dat"
	`define Status "../00_TB/PATTERN/p9/status.dat"
	`define Data "../00_TB/PATTERN/p9/data.dat"
	`define S_len 7
`elsif p10
	`define Inst "../00_TB/PATTERN/p10/inst.dat"
	`define Status "../00_TB/PATTERN/p10/status.dat"
	`define Data "../00_TB/PATTERN/p10/data.dat"
	`define S_len 7
`elsif p11
	`define Inst "../00_TB/PATTERN/p11/inst.dat"
	`define Status "../00_TB/PATTERN/p11/status.dat"
	`define Data "../00_TB/PATTERN/p11/data.dat"
	`define S_len 150
`elsif p12
	`define Inst "../00_TB/PATTERN/p12/inst.dat"
	`define Status "../00_TB/PATTERN/p12/status.dat"
	`define Data "../00_TB/PATTERN/p12/data.dat"
	`define S_len 2
`elsif h16
	`define Inst "../00_TB/PATTERN/h16/inst.dat"
	`define Status "../00_TB/PATTERN/h16/status.dat"
	`define Data "../00_TB/PATTERN/h16/data.dat"
	`define S_len 353
`else
	`define Inst "../00_TB/PATTERN/p0/inst.dat"
	`define Status "../00_TB/PATTERN/p0/status.dat"
	`define Data "../00_TB/PATTERN/p0/data.dat"
	`define S_len 69
`endif

module testbed;

	reg  rst_n;
	reg  clk = 0;
	wire            dmem_we;
	wire [ 31 : 0 ] dmem_addr;
	wire [ 31 : 0 ] dmem_wdata;
	wire [ 31 : 0 ] dmem_rdata;
	wire [  2 : 0 ] mips_status;
	wire            mips_status_valid;
	reg [2:0] gold_status[`S_len-1:0],state_out[`S_len-1:0];
	reg [31:0] gold_data[2047:0];
	wire [10:0] map_addrs = dmem_addr[12:2];
	integer i,k;
	integer file_status;
	integer S_error,D_error;
	integer status_num;
	core u_core (
		.i_clk(clk),
		.i_rst_n(rst_n),
		.o_status(mips_status),
		.o_status_valid(mips_status_valid),
		.o_we(dmem_we),
		.o_addr(dmem_addr),
		.o_wdata(dmem_wdata),
		.i_rdata(dmem_rdata)
	);

	data_mem  u_data_mem (
		.i_clk(clk),
		.i_rst_n(rst_n),
		.i_we(dmem_we),
		.i_addr(dmem_addr),
		.i_wdata(dmem_wdata),
		.o_rdata(dmem_rdata)
	);

	initial begin
       $fsdbDumpfile("core.fsdb");
       $fsdbDumpvars(0, testbed, "+mda");
    end

	always #(`HCYCLE) clk = ~clk;

	// load data memory
	initial begin 
		rst_n = 1;
		#(0.25 * `CYCLE) rst_n = 0;
		#(`CYCLE) rst_n = 1;
		$readmemb (`Inst, u_data_mem.mem_r);
	end
	
	initial begin
		k = 0;
		status_num = 0;
		while (k < `S_len)begin
			@(negedge clk);
			if(mips_status_valid === 1'b1)begin
				state_out[k] = mips_status;
				status_num = status_num + 1;
				k = k + 1;
			end
			
		end
	end
	initial begin
		while(1)begin
			if(mips_status_valid === 1'b1 && (mips_status == 3'd5 || mips_status == 3'd6))begin
				@(negedge clk);
				
				check_mem;
				#100;
				$finish;
			end
			@(negedge clk);
		end
	end
	initial begin
		wait(rst_n === 1'b0);
		wait(rst_n === 1'b1);
		#(`MAX_CYCLE * `CYCLE);
		$display("Error! Time limit exceeded!");
        $finish;
	end
	initial begin
		wait(rst_n === 1'b0);
		#(0.1 * `CYCLE);
		if(mips_status !== 0 || mips_status_valid !== 0 || dmem_we !== 0 || dmem_addr !== 0 ||dmem_wdata !== 0)begin
			$display("Reset: Error! Output not reset to 0 or 1");
			$finish;
		end
	end
	task check_mem;
		begin
			D_error = 0;
			$readmemb(`Data,gold_data);
			for(i= 0;i<2048;i=i+1)begin
				if(u_data_mem.mem_r[i] !== gold_data[i])begin
					D_error = D_error + 1;
					$display("[Data]Address %d error! golden:%b,your:%b",i,gold_data[i],u_data_mem.mem_r[i]);
				end
			end
			if(D_error == 0)begin
				$display("===========================================================");
				$display("	\n[Data] Congratulation! All result are correct\n");
				$display("===========================================================");
			end
			else begin
				$display("===========================================================");
				$display("	\n[Data] Error! There are total %d data errors QQ\n", D_error);
				$display("===========================================================");
			end
			S_error = 0;
			$readmemb(`Status,gold_status);
			for(i= 0;i<`S_len;i=i+1)begin
				if(gold_status[i] !== state_out[i])begin
					S_error = S_error + 1;
					$display("[Status]Status No. %d error! golden:%b,your:%b",i,gold_status[i],state_out[i]);
				end
			end
			if(S_error == 0)begin
				$display("===========================================================");
				$display("	\n[Status] Congratulation! All result are correct\n");
				$display("===========================================================");
			end
			else begin
				$display("===========================================================");
				$display("	\n[Status] Error! There are total %d stauts errors QQ\n", S_error);
				$display("===========================================================");
				
			end
		end
	endtask


// task display_inst;
// input [31:0] inst;
// string inst_assembly;
// reg signed [11:0] imm_i;
// reg signed [11:0] imm_s;
// reg signed [11:0] imm_b;
// reg [19:0] imm_u;
// reg [6:0] funct7;
// reg [2:0] funct3;
// reg [6:0] opcode;
// reg [4:0] r1;
// reg [4:0] r2;
// reg [4:0] rd;
// begin
// 	funct7 = inst[31:25];
// 	funct3 = inst[14:12];
// 	opcode = inst[6:0];
// 	r1 = inst[19:15];
// 	r2= inst[24:20];
// 	rd = inst[11:7];
// 	imm_i = $signed({inst[31:20]});
//     imm_s = $signed({inst[31:25],inst[11:7]});
//     imm_b = $signed({inst[31],inst[7],inst[30:25],inst[11:8]});
// 	imm_u = {inst[31:12]};
// 	case (1'b1)
//         (opcode == `OP_SUB && funct7 == `FUNCT7_SUB && funct3 == `FUNCT3_SUB):begin
//            inst_assembly = "sub";
// 		   $display("%s $%d $%d $%d",inst_assembly,rd,r1,r2);
//         end
//         (opcode == `OP_ADDI && funct3 == `FUNCT3_ADDI):begin
//             inst_assembly = "addi";
// 			$display("%s $%d $%d %d",inst_assembly,rd,r1,imm_i);
            
//         end
//         (opcode == `OP_LW && funct3 == `FUNCT3_LW):begin
//             inst_assembly = "lw";
// 			$display("%s $%d $%d %d",inst_assembly,rd,r1,imm_i);
//         end
//         (opcode == `OP_SW && funct3 == `FUNCT3_SW):begin
//             inst_assembly = "sw";
// 			$display("%s $%d $%d %d",inst_assembly,r2,r1,imm_s);
//         end
//         (opcode == `OP_BEQ && funct3 == `FUNCT3_BEQ):begin
//             inst_assembly = "beq";
// 			$display("%s $%d $%d %d",inst_assembly,r2,r1,imm_b);
//         end
//         (opcode == `OP_BLT && funct3 == `FUNCT3_BLT):begin
//             inst_assembly = "blt";
// 			$display("%s $%d $%d %d",inst_assembly,r2,r1,imm_b);
//         end
//         (opcode == `OP_JALR && funct3 == `FUNCT3_JALR):begin
//             inst_assembly = "jalr";
// 			$display("%s $%d $%d %d",inst_assembly,rd,r1,imm_i);
//         end
//         (opcode == `OP_AUIPC):begin
//             inst_assembly = "auipc";
// 			$display("%s $%d 0x%h",inst_assembly,rd,imm_u);
//         end
//         (opcode == `OP_SLT && funct7 == `FUNCT7_SLT && funct3 == `FUNCT3_SLT):begin
//             inst_assembly = "slt";
// 			$display("%s $%d $%d $%d",inst_assembly,rd,r1,r2);
//         end
//         (opcode == `OP_SRL && funct7 == `FUNCT7_SRL && funct3 == `FUNCT3_SRL):begin
//             inst_assembly = "srl";
// 			$display("%s $%d $%d $%d",inst_assembly,rd,r1,r2);
//         end
//         (opcode == `OP_FSUB && funct7 == `FUNCT7_FSUB && funct3 == `FUNCT3_FSUB):begin
//             inst_assembly = "fsub";
// 			$display("%s $%d $%d $%d",inst_assembly,rd,r1,r2);
//         end
//         (opcode == `OP_FMUL && funct7 == `FUNCT7_FMUL && funct3 == `FUNCT3_FMUL):begin
//             inst_assembly = "fmul";
// 			$display("%s $%d $%d $%d",inst_assembly,rd,r1,r2);
//         end
//         (opcode == `OP_FCVTWS && funct7 == `FUNCT7_FCVTWS && funct3 == `FUNCT3_FCVTWS):begin
//             inst_assembly = "fcvt.w.s";
// 			$display("%s $%d $%d ",inst_assembly,rd,r1);
//         end
//         (opcode == `OP_FCLASS && funct7 == `FUNCT7_FCLASS && funct3 == `FUNCT3_FCLASS):begin
//             inst_assembly = "fclass";
// 			$display("%s $%d $%d ",inst_assembly,rd,r1);
//         end
//         (opcode == `OP_FLW && funct3 == `FUNCT3_FLW):begin
//             inst_assembly = "flw";
// 			$display("%s $%d $%d %d",inst_assembly,rd,r1,imm_i);
//         end
//         (opcode == `OP_FSW && funct3 == `FUNCT3_FSW):begin
//             inst_assembly = "fwd";
// 			$display("%s $%d $%d %d",inst_assembly,r2,r1,imm_s);
//         end
//     endcase
// end
// endtask
endmodule