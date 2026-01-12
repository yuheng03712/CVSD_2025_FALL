`timescale 1ns/1ps

module test;

// --------------------------
// parameters
parameter CYCLE = 4;
parameter PATTERN = 1;
integer NTEST = 1;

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
reg [63:0] testdata [0:181910];
reg [9:0] testa [0:5110];
integer i1, i2, i3;
integer errcnt;

// --------------------------
// output log file
integer flog;
// --------------------------
// open output result file
initial begin                     // 立刻關閉
    flog = $fopen("all_result.txt", "a");  // 之後都用 append
end


// --------------------------
// read files and dump files
initial begin
		// --------------------------
	// new patterns (all under testdata/)
	if (PATTERN == 101) begin
		NTEST = 1000;
		$readmemb("testdata/p101.txt", testdata);
		$readmemb("testdata/p101a.txt", testa);
	end
	if (PATTERN == 102) begin
		NTEST = 1000;
        $readmemb("testdata/p102.txt", testdata);
		$readmemb("testdata/p102a.txt", testa);
	end

	if (PATTERN == 201) begin
		NTEST = 1000;
        $readmemb("testdata/p201.txt", testdata);
		$readmemb("testdata/p201a.txt", testa);
	end
	if (PATTERN == 202) begin
		NTEST = 1000;
        $readmemb("testdata/p202.txt", testdata);
		$readmemb("testdata/p202a.txt", testa);
	end

	if (PATTERN == 301) begin
		NTEST = 1000;
        $readmemb("testdata/p301.txt", testdata);
		$readmemb("testdata/p301a.txt", testa);
	end
	if (PATTERN == 302) begin
		NTEST = 1000;
        $readmemb("testdata/p302.txt", testdata);
		$readmemb("testdata/p302a.txt", testa);
	end

	if (PATTERN == 100) begin
		NTEST = 2;
		$readmemb("testdata/p100.txt", testdata);
		$readmemb("testdata/p100a.txt", testa);
	end
	if (PATTERN == 200) begin
		NTEST = 2;
		$readmemb("testdata/p200.txt", testdata);
		$readmemb("testdata/p200a.txt", testa);
	end
	if (PATTERN == 300) begin
		NTEST = 2;
		$readmemb("testdata/p300.txt", testdata);
		$readmemb("testdata/p300a.txt", testa);
	end
	if (PATTERN == 400) begin
		NTEST = 2;
		$readmemb("testdata/p400.txt", testdata);
		$readmemb("testdata/p400a.txt", testa);
	end
	if (PATTERN == 401) begin
		NTEST = 100;
		$readmemb("testdata/p401.txt", testdata);
		$readmemb("testdata/p401a.txt", testa);
	end
	if (PATTERN == 402) begin
		NTEST = 1000;
		$readmemb("testdata/p402.txt", testdata);
		$readmemb("testdata/p402a.txt", testa);
	end
	if (PATTERN == 500) begin
		NTEST = 2;
		$readmemb("testdata/p500.txt", testdata);
		$readmemb("testdata/p500a.txt", testa);
	end
	if (PATTERN == 600) begin
		NTEST = 2;
		$readmemb("testdata/p600.txt", testdata);
		$readmemb("testdata/p600a.txt", testa);
	end
	if (PATTERN == 501) begin
		NTEST = 100;
		$readmemb("testdata/p501.txt", testdata);
		$readmemb("testdata/p501a.txt", testa);
	end
	if (PATTERN == 601) begin
		NTEST = 100;
		$readmemb("testdata/p601.txt", testdata);
		$readmemb("testdata/p601a.txt", testa);
	end
	if (PATTERN == 502) begin
		NTEST = 1000;
		$readmemb("testdata/p502.txt", testdata);
		$readmemb("testdata/p502a.txt", testa);
	end
	if (PATTERN == 602) begin
		NTEST = 1000;
		$readmemb("testdata/p602.txt", testdata);
		$readmemb("testdata/p602a.txt", testa);
	end
	if (PATTERN == 700) begin
		NTEST = 4;
		$readmemb("testdata/p700.txt", testdata);
		$readmemb("testdata/p700a.txt", testa);
	end
	if (PATTERN == 800) begin
		NTEST = 4;
		$readmemb("testdata/p800.txt", testdata);
		$readmemb("testdata/p800a.txt", testa);
	end
	if (PATTERN == 900) begin
		NTEST = 4;
		$readmemb("testdata/p900.txt", testdata);
		$readmemb("testdata/p900a.txt", testa);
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
		if (PATTERN == 100) begin
			code = 1; mode = 0;
		end else if (PATTERN == 200) begin
			code = 2; mode = 0;
		end else if (PATTERN == 300) begin
			code = 3; mode = 0;
		end else if (PATTERN == 101) begin
            code = 1; mode = 0;
        end else if (PATTERN == 102) begin
            code = 1; mode = 0;
        end else if (PATTERN == 201) begin
            code = 2; mode = 0;
        end else if (PATTERN == 202) begin
            code = 2; mode = 0;
        end else if (PATTERN == 301) begin
            code = 3; mode = 0;
        end else if (PATTERN == 302) begin
            code = 3; mode = 0;
        end else if (PATTERN == 400) begin
			code = 1; mode = 1;
		end else if (PATTERN == 401) begin
			code = 1; mode = 1;
		end else if (PATTERN == 402) begin
			code = 1; mode = 1;
		end else if (PATTERN == 500) begin
			code = 2; mode = 1;
		end else if (PATTERN == 501) begin
			code = 2; mode = 1;
		end else if (PATTERN == 502) begin
			code = 2; mode = 1;
		end else if (PATTERN == 600) begin
			code = 3; mode = 1;
		end else if (PATTERN == 601) begin
			code = 3; mode = 1;
		end else if (PATTERN == 602) begin
			code = 3; mode = 1;
		end else if (PATTERN == 700) begin
			code = 1; mode = 0;
		end else if (PATTERN == 800) begin
			code = 2; mode = 0;
		end else if (PATTERN == 900) begin
			code = 3; mode = 0;
		end

		
		set = 1;
		#(CYCLE);
		set = 0;

		wait(finish === 1);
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

// --------------------------
// output checking (modified to fwrite + write)
always @(negedge clk) begin
	if (finish === 1 && $time >= CYCLE * 5) begin
		if (odata !== testa[i3]) begin
			errcnt = errcnt + 1;

			$write("design output = %4d, golden output = %4d. Error\n", odata, testa[i3]);
			$fwrite(flog, "design output = %4d, golden output = %4d. Error\n", odata, testa[i3]);

		end else begin
			$write("design output = %4d, golden output = %4d\n", odata, testa[i3]);
			$fwrite(flog, "design output = %4d, golden output = %4d\n", odata, testa[i3]);
		end
		i3 = i3 + 1;
	end
end

// --------------------------
// finish
initial begin
	wait(i2 == NTEST);

	$write("Error count = %0d\n", errcnt);
	$write("Time = %0d\n", $time - CYCLE * 5);

	$fwrite(flog, "Error count = %0d\n", errcnt);
	$fwrite(flog, "Time = %0d\n", $time - CYCLE * 5);
	$fwrite(flog, "[ DONE ] PATTERN %4d completed\n", PATTERN);
	$fclose(flog);

	#(CYCLE*5);
	$finish;
end

initial begin
	#(CYCLE*100000000);
	$write("Timeout\n");
	$fwrite(flog, "Timeout\n");
	$fclose(flog);
	$finish;
end

endmodule
