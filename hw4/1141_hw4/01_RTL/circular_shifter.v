module circular_shifter(
    input  [55:0] in,
    input  [2:0]  func,
    output reg [55:0] shift_out
);

localparam LEFT_SHIFT_1  = 0,
           LEFT_SHIFT_2  = 1, 
           RIGHT_SHIFT_1 = 2,
           RIGHT_SHIFT_2 = 3,
           UNCHANGE = 4;


wire [27:0] msb_half = in[55:28];
wire [27:0] lsb_half = in[27:0];

always @(*) begin
    case(func)
        LEFT_SHIFT_1:  shift_out = {msb_half[26:0], msb_half[27], lsb_half[26:0], lsb_half[27]};
        LEFT_SHIFT_2:  shift_out = {msb_half[25:0], msb_half[27:26], lsb_half[25:0], lsb_half[27:26]};
        RIGHT_SHIFT_1: shift_out = {msb_half[0], msb_half[27:1], lsb_half[0], lsb_half[27:1]};
        RIGHT_SHIFT_2: shift_out = {msb_half[1:0], msb_half[27:2], lsb_half[1:0], lsb_half[27:2]};
        UNCHANGE:    shift_out = in;
        default:      shift_out = 56'bx;
    endcase
end

endmodule