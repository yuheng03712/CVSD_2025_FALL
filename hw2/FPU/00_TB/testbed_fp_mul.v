`timescale 1ns/100ps
`define CYCLE       10.0
`define HCYCLE      (`CYCLE/2)
`define MAX_CYCLE   120000

`ifdef p0
    `define DATA_IN "../00_TB/FP_MUL_PATTERN/p0/data_in_mul.dat"
    `define DATA_OUT "../00_TB/FP_MUL_PATTERN/p0/data_out_mul.dat"
    `define OVERFLOW "../00_TB/FP_MUL_PATTERN/p0/overflow_mul.dat"
    `define Len 10000
`elsif p1
    `define DATA_IN "../00_TB/FP_MUL_PATTERN/p1/data_in_mul.dat"
    `define DATA_OUT "../00_TB/FP_MUL_PATTERN/p1/data_out_mul.dat"
    `define OVERFLOW "../00_TB/FP_MUL_PATTERN/p1/overflow_mul.dat"
    `define Len 10000
`elsif p2
    `define DATA_IN "../00_TB/FP_MUL_PATTERN/p2/data_in_mul.dat"
    `define DATA_OUT "../00_TB/FP_MUL_PATTERN/p2/data_out_mul.dat"
    `define OVERFLOW "../00_TB/FP_MUL_PATTERN/p2/overflow_mul.dat"
    `define Len 10000
`elsif p3
    `define DATA_IN "../00_TB/FP_MUL_PATTERN/p3/data_in_mul.dat"
    `define DATA_OUT "../00_TB/FP_MUL_PATTERN/p3/data_out_mul.dat"
    `define OVERFLOW "../00_TB/FP_MUL_PATTERN/p3/overflow_mul.dat"
    `define Len 10000
`elsif p4
    `define DATA_IN "../00_TB/FP_MUL_PATTERN/p4/data_in_mul.dat"
    `define DATA_OUT "../00_TB/FP_MUL_PATTERN/p4/data_out_mul.dat"
    `define OVERFLOW "../00_TB/FP_MUL_PATTERN/p4/overflow_mul.dat"
    `define Len 9000
`elsif p5
    `define DATA_IN "../00_TB/FP_MUL_PATTERN/p5/data_in_mul.dat"
    `define DATA_OUT "../00_TB/FP_MUL_PATTERN/p5/data_out_mul.dat"
    `define OVERFLOW "../00_TB/FP_MUL_PATTERN/p5/overflow_mul.dat"
    `define Len 9000
`elsif p6
    `define DATA_IN "../00_TB/FP_MUL_PATTERN/p6/data_in_mul.dat"
    `define DATA_OUT "../00_TB/FP_MUL_PATTERN/p6/data_out_mul.dat"
    `define OVERFLOW "../00_TB/FP_MUL_PATTERN/p6/overflow_mul.dat"
    `define Len 9000
`else
    `define DATA_IN "../00_TB/FP_MUL_PATTERN/p0/data_in_mul.dat"
    `define DATA_OUT "../00_TB/FP_MUL_PATTERN/p0/data_out_mul.dat"
    `define OVERFLOW "../00_TB/FP_MUL_PATTERN/p0/overflow_mul.dat"
    `define Len 10000
`endif

module testbed;

	reg  rst_n;
	reg  clk = 0;


    reg [63:0] data_in [0:`Len-1];
    reg [31:0] data_out [0:`Len-1];
    reg overflow [0:`Len-1];
    reg [31:0] ans_data_out;
    reg ans_overflow;

    integer i;
    reg [31:0] data_a, data_b;
    wire [31:0] result;
    wire overflow_flag;
    integer cal_error, overflow_error;

	always #(`HCYCLE) clk = ~clk;

    // instantiate fp sub module
    fp_multiplier fp_multiplier_inst (
        .a(data_a),
        .b(data_b),
        .result(result),
        .overflow(overflow_flag)
    );

    // dump wave
    initial begin
        $fsdbDumpfile("fp_mul.fsdb");
        $fsdbDumpvars(0, testbed, "+mda");
    end

    // load data
    initial begin
        $readmemb(`DATA_IN, data_in);
        $readmemb(`DATA_OUT, data_out);
        $readmemb(`OVERFLOW, overflow);
    end

    // main test
    initial begin
        i = 0;
        clk = 0;
        cal_error = 0;
        overflow_error = 0;
        for(i = 0; i < `Len; i = i + 1) begin
            data_a = data_in[i][63:32];
            data_b = data_in[i][31:0];
            ans_data_out = data_out[i];
            ans_overflow = overflow[i];
            @(negedge clk);
            if(result !== data_out[i] && overflow[i] !== 1) begin
                $display("Error at %d: %h * %h = %h, expected %h (overflow = %b)", i, data_a, data_b, result, data_out[i], overflow_flag);
                cal_error = cal_error + 1;
            end
            if(overflow_flag !== overflow[i]) begin
                $display("Overflow Error at %d: %h * %h = %h, expected overflow %b", i, data_a, data_b, result, overflow[i]);
                overflow_error = overflow_error + 1;
            end 
            @(posedge clk);
        end
        if(cal_error == 0 && overflow_error == 0) begin
            $display("==================================================================");
            $display("All tests passed!");
            $display("==================================================================");
        end else begin
            $display("==================================================================");
            $display("Total calculation errors: %d", cal_error);
            $display("Total overflow errors: %d", overflow_error);
            $display("==================================================================");
        end
        $finish;
    end


    // check timeout
    /* initial begin
        #(`CYCLE * `MAX_CYCLE);
        $display("==================================================================");
        $display("Error!!! The execution latency is too long, over %d cycles.", `MAX_CYCLE);
        $display("==================================================================");
        $finish;
    end */

endmodule
