`timescale 1ns/1ps

module test;

// --------------------------
// parameters
parameter CYCLE = 5;
parameter PATTERN = 1;
integer NTEST = 1;
integer pattern_num = 0;
// --------------------------
// signals
reg clk, rstn;
reg mode;
reg [1:0] code;
reg set;
reg [63:0] idata;
wire ready;
wire finish;
wire [9:0] odata;

// --------------------------
// test data
reg [63:0] testdata [0:819100];
reg [9:0] testa [0:51100];
integer i1, i2, i3;
integer errcnt, correctcnt;

// --------------------------
// read files and dump files
initial begin

	// BCH(63,51,2) hard decision

	if (PATTERN == 100) begin 
		NTEST = 2;
		$readmemb("testdata/p100.txt", testdata);
		$readmemb("testdata/p100a.txt", testa);
	end

	if (PATTERN == 101) begin 
		NTEST = 1000;
		$readmemb("testdata/hard/bch63_hard/p101.txt", testdata);
		$readmemb("testdata/hard/bch63_hard/p101a.txt", testa);
	end

	if (PATTERN == 102) begin 
		NTEST = 1000;
		$readmemb("testdata/hard/bch63_hard/p101.txt", testdata);
		$readmemb("testdata/hard/bch63_hard/p101a.txt", testa);
	end

	// BCH(255,239,2) hard decision
	if (PATTERN == 200) begin
		NTEST = 2;
		$readmemb("testdata/p200.txt", testdata);
		$readmemb("testdata/p200a.txt", testa);
	end

	if (PATTERN == 201)begin 
		NTEST = 1000;
		$readmemb("testdata/hard/bch255_hard/p201.txt", testdata);
		$readmemb("testdata/hard/bch255_hard/p201a.txt", testa);
	end


	if (PATTERN == 202)begin 
		NTEST = 1000;
		$readmemb("testdata/hard/bch255_hard/p202.txt", testdata);
		$readmemb("testdata/hard/bch255_hard/p202a.txt", testa);
	end

	// BCH(1023,983,2) hard decision
	if (PATTERN == 300) begin
		NTEST = 2;
		$readmemb("testdata/p300.txt", testdata);
		$readmemb("testdata/p300a.txt", testa);
	end

	if (PATTERN == 301)begin 
		NTEST = 1000;
		$readmemb("testdata/hard/bch1023_hard/p301.txt", testdata);
		$readmemb("testdata/hard/bch1023_hard/p301a.txt", testa);
	end

	if (PATTERN == 302)begin 
		NTEST = 1000;
		$readmemb("testdata/hard/bch1023_hard/p302.txt", testdata);
		$readmemb("testdata/hard/bch1023_hard/p302a.txt", testa);
	end


	// BCH(63,51,2) soft decision

	if (PATTERN == 400)begin 
		NTEST = 1;
		$readmemb("testdata/soft/bch63_soft/p400.txt", testdata);
		$readmemb("testdata/soft/bch63_soft/p400a.txt", testa);
	end
	if (PATTERN == 401)begin 
		NTEST = 500;
		$readmemb("testdata/soft/bch63_soft/p401.txt", testdata);
		$readmemb("testdata/soft/bch63_soft/p401a.txt", testa);
	end
	if (PATTERN == 402)begin //coner case
		NTEST = 50;
		$readmemb("testdata/soft/bch63_soft/p402.txt", testdata);
		$readmemb("testdata/soft/bch63_soft/p402a.txt", testa);
	end

	
	// BCH(255,239,2) soft decision
	if (PATTERN == 500)begin 
		NTEST = 1;
		$readmemb("testdata/soft/bch255_soft/p500.txt", testdata);
		$readmemb("testdata/soft/bch255_soft/p500a.txt", testa);
	end
	if (PATTERN == 501)begin 
		NTEST = 500;
		$readmemb("testdata/soft/bch255_soft/p501.txt", testdata);
		$readmemb("testdata/soft/bch255_soft/p501a.txt", testa);
	end
	if (PATTERN == 502)begin //coner case
		NTEST = 50;
		$readmemb("testdata/soft/bch255_soft/p502.txt", testdata);
		$readmemb("testdata/soft/bch255_soft/p502a.txt", testa);
	end
	// BCH(1023,983,2) soft decision
	if(PATTERN == 600) begin 
		NTEST = 1;
		$readmemb("testdata/soft/bch1023_soft/p600.txt", testdata);
		$readmemb("testdata/soft/bch1023_soft/p600a.txt", testa);
	end
	if(PATTERN == 601) begin 
		NTEST = 500;
		$readmemb("testdata/soft/bch1023_soft/p601.txt", testdata);
		$readmemb("testdata/soft/bch1023_soft/p601a.txt", testa);
	end
	if(PATTERN == 602) begin //coner case 
		NTEST = 50;
		$readmemb("testdata/soft/bch1023_soft/p602.txt", testdata);
		$readmemb("testdata/soft/bch1023_soft/p602a.txt", testa);
	end


end

// initial begin
// 	$fsdbDumpfile("waveform.fsdb");
// 	$fsdbDumpvars("+mda");
// end

// --------------------------
// modules
bch U_bch(
	.clk(clk),
	.rstn(rstn),
	.mode(mode),
	.code(code),
	.set(set),
	.idata(idata),
	.ready(ready),
	.finish(finish),
	.odata(odata)
);
`ifdef SDF_GATE
	initial $sdf_annotate("../02_SYN/Netlist/bch_syn.sdf", U_bch);
`elsif SDF_POST
	initial $sdf_annotate("../04_APR/Netlist/bch_apr.sdf", U_bch);
`endif

// --------------------------
// clock
initial clk = 1;
always #(CYCLE/2.0) clk = ~clk;

// --------------------------
// test
initial begin
	i1 = 0;
	i2 = 0;
	i3 = 0;
	errcnt = 0;
	correctcnt = 0;

	rstn = 0;
	mode = 0;
	code = 0;
	set = 0;
	idata = 0;
	#(CYCLE*5);
	@(negedge clk);
	rstn = 1;

	@(negedge clk);
	#(CYCLE*5);
	for (i2 = 0; i2 < NTEST; i2 = i2 + 1) begin
		if (PATTERN <= 102) begin // BCH(63,51,2) hard decision
			code = 1;
			mode = 0;
		end else if (PATTERN <= 202) begin // BCH(255,239,2) hard decision
			code = 2;
			mode = 0;
		end else if (PATTERN <= 302) begin // BCH(1023,983,2) hard decision
			code = 3;
			mode = 0;
		end else if (PATTERN <= 405) begin // BCH(63,51,2) soft decision
			code = 1;
			mode = 1;
		end else if (PATTERN <= 502) begin // BCH(255,239,2) soft decision
			code = 2;
			mode = 1;
		end else if (PATTERN <= 603) begin // BCH(1023,983,2) soft decision
			code = 3;
			mode = 1;
		end
		set = 1;
		#(CYCLE);
		set = 0;

		wait(finish === 1);
		pattern_num = pattern_num + 1;
		@(negedge clk);
		#(CYCLE*10);
	end
end
always @(negedge clk) begin
	if (ready === 1) begin
		idata = testdata[i1];
		i1 = i1 + 1;
	end
end
always @(negedge clk) begin
	if (finish === 1 && $time >= CYCLE * 5) begin
		if (odata !== testa[i3]) begin
			errcnt = errcnt + 1;
			$write("design output = %4d, golden output = %4d. Error\n", odata, testa[i3]);
		end else begin
			correctcnt = correctcnt + 1;
			$write("design output = %4d, golden output = %4d\n", odata, testa[i3]);
		end
		i3 = i3 + 1;
	end
end
initial begin
	wait(i2 == NTEST);
	$write("Correct count = %0d\n", correctcnt);
	$write("Error count = %0d\n", errcnt);
	$write("Time = %0d\n", $time - CYCLE * 5);
	#(CYCLE*5);
	$finish;
end
initial begin
	#(CYCLE*1000000);
	$write("Timeout\n");
	$finish;
end

endmodule
