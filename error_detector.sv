module error_detector(
input clk,rst_n,req_i,
input  [9:0] initial_address,
input  [3:0] address_inc_length,
input  [2:0] request_brust_reg,
input  [4:0] max_count_limit,
output  align_error,kb_cross_error,
output reg error_in_address
);

localparam SINGLE  = 3'b000;
localparam INCR    = 3'b001;
localparam WRAP4   = 3'b010;
localparam INCR4   = 3'b011;
localparam WRAP8   = 3'b100;
localparam INCR8   = 3'b101;
localparam WRAP16  = 3'b110;
localparam INCR16  = 3'b111;

wire addr_error_wire;

assign align_error = (initial_address % address_inc_length) != 0;

// For fixed-length INCRn, ensure last access within 1KB window (0..1023)
wire [10:0] last_offset = initial_address + (max_count_limit * address_inc_length);
assign kb_cross_error = ( (request_brust_reg == INCR4) || (request_brust_reg == INCR8) || (request_brust_reg == INCR16) )
                        && (last_offset > 11'd1023);

assign addr_error_wire = align_error | kb_cross_error;

always @(posedge clk or negedge rst_n) begin
    if (!rst_n) begin
        error_in_address <= 1'b0;
    end else begin
        if (req_i) begin
            error_in_address <= addr_error_wire;
        end
    end
end
endmodule