module bch(
	input clk,
	input rstn,
	input mode,
	input [1:0] code,
	input set,
	input [63:0] idata,
	output ready,
	output finish,
	output [9:0] odata
);
	
	localparam IDLE = 2'd0;
	localparam INPUT = 2'd1;
	localparam DECODE = 2'd2;

	reg [1:0] state, next_state;

	reg mode_r;
	reg [1:0] code_r;
	reg [63:0] idata_r;
	reg set_r;
	reg [6:0] counter, next_counter;
	reg [1:0] current_mode, next_current_mode; // sorry... 0: GF(2^6), 1: GF(2^8), 2: GF(2^10)
	reg current_soft_decode, next_current_soft_decode; // 0: hard-decision, 1: soft-decision
	wire done;

	// input registers
	always @(posedge clk) begin
		if(rstn == 0) begin
			mode_r <= 0;
			code_r <= 0;
			idata_r <= 0;
			set_r <= 0;
		end
		else begin
			mode_r <= mode;
			code_r <= code;
			idata_r <= idata;
			set_r <= set;
		end
	end

	

	// FSM
	always @(posedge clk) begin
		if(rstn == 0) begin
			state <= IDLE;
		end
		else begin
			state <= next_state;
		end
	end
	always @(*) begin
		next_state = state;
		case (state)
			IDLE: begin
				if(set_r) next_state = INPUT;
				else next_state = IDLE;
			end 
			INPUT: begin
				if(current_mode == 0 && counter == 7'd7) next_state = DECODE;
				else if(current_mode == 1 && counter == 7'd31) next_state = DECODE;
				else if(current_mode == 2 && counter == 7'd127) next_state = DECODE;
				else next_state = INPUT;
			end
			DECODE: begin
				if(done) next_state = IDLE;
				else next_state = DECODE;
			end
		endcase
	end
	
	// current mode and soft/hard decision
	always @(posedge clk) begin
		//if(rstn == 0) begin
		//	current_mode <= 0;
		//	current_soft_decode <= 0;
		//end
		//else begin
			current_mode <= next_current_mode;
			current_soft_decode <= next_current_soft_decode;
		//end
	end
	always @(*) begin
		next_current_mode = current_mode;
		next_current_soft_decode = current_soft_decode;
		case (state)
			IDLE: begin
				if(set_r) begin
					case (code_r)
						2'd1: next_current_mode = 2'd0; // GF(2^6)
						2'd2: next_current_mode = 2'd1; // GF(2^8)
						2'd3: next_current_mode = 2'd2; // GF(2^10)
						default: next_current_mode = 2'd0;
					endcase
					next_current_soft_decode = mode_r; // 0: hard-decision, 1: soft-decision
				end
				else begin
					next_current_mode = 0;
					next_current_soft_decode = 0;
				end
			end 
			INPUT: begin
				next_current_mode = current_mode;
				next_current_soft_decode = current_soft_decode;
			end
			DECODE: begin
				next_current_mode = current_mode;
				next_current_soft_decode = current_soft_decode;
			end
		endcase

	end

	// counter
	always @(posedge clk) begin
		//if(rstn == 0) begin
		//	counter <= 0;
		//end
		//else begin
			counter <= next_counter;
		//end
	end
	always @(*) begin
		next_counter = counter;
		case (state)
			IDLE: next_counter = 0;
			INPUT: begin
				next_counter = counter + 1;
			end
			DECODE: next_counter = 0;
		endcase
	end


	// decoder instance
	decoder decoder_inst(
		.clk(clk),
		.rst_n(rstn),
		.start((state == INPUT && counter == 1)),
		.mode(current_mode),
		.soft_decode(current_soft_decode),
		.i_data(idata_r),

		.valid(finish),
		.error_position(odata),
		.done(done)
	);
	// output 
	assign ready = (state == INPUT)	? 1'b1 : 1'b0;
endmodule

