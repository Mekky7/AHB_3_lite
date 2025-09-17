module transfer_fsm (
    input        clk, rst_n, req_i, HREADY,
    input        master_busy,
    input  [4:0] max_count_limit,
    input  [4:0] count,
    input  [2:0] request_brust_reg,
    output  [1:0] HTRANS,
    output reg       count_incr,
    output reg       count_clr,
    output reg       busy
);

localparam TR_IDLE   = 2'b00;
localparam TR_BUSY   = 2'b01;
localparam TR_NONSEQ = 2'b10;
localparam TR_SEQ    = 2'b11;

localparam SINGLE    = 3'b000;

reg [1:0] next_transfer, current_transfer;

always @(posedge clk or negedge rst_n) begin
    if (!rst_n) begin
        current_transfer <= TR_IDLE;
    end else begin
        current_transfer <= next_transfer;
    end    
end

always @(*) begin
    count_clr     = 0;
    count_incr    = 0;
    busy          = 0;
    next_transfer = current_transfer;
    case (current_transfer) 
        TR_IDLE: begin
            if (req_i && HREADY) begin
                next_transfer = TR_NONSEQ;
            end else begin
                next_transfer = current_transfer;
                
            end
        end

        TR_NONSEQ: begin
             busy = 1;
            if (HREADY) begin
                if (request_brust_reg == SINGLE) begin
                    next_transfer = TR_IDLE;
                    count_clr     = 1; 
                end else begin
                    next_transfer = TR_SEQ;
                    count_incr    = 1;
                end 
            end else begin
                next_transfer = current_transfer;    
            end
        end

        TR_SEQ: begin
             busy = 1;
            if (HREADY) begin
                if (count < max_count_limit) begin
                    next_transfer = current_transfer;
                    count_incr    = 1;
                end else begin
                    next_transfer = TR_IDLE;
                    count_clr     = 1;
                end
            end else begin
                next_transfer = current_transfer;
            end 
        end
    endcase
end
assign HTRANS = current_transfer;

endmodule
