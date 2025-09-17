// AHB_Bridge.v
// Simplified AHB-Lite master bridge example
// - Accepts local requests (address low10 + slave upper22 + burst/size/op/data)
// - Drives AHB master signals (HADDR, HTRANS, HSIZE, HBURST, HWRITE, HWDATA)
// - Handles INCR/INCR4/8/16 and WRAP4/8/16, SINGLE
// - Basic alignment and 1KB boundary checks

module AHB_Bridge_ee (
    input             clk,
    input             rst_n,                  // active-low reset (kept consistent)
    input             req_i,
    input  [9:0]      request_address,        // low 10b within 1KB window
    input  [21:0]     request_slave,          // upper 22b (slave base)
    input  [2:0]      request_brust,          // HBURST encoding
    input             request_operation,      // 0=read,1=write
    input  [31:0]     requested_wrdata,
    input  [2:0]      request_transfer_data_size, // HSIZE
    input             HREADY_i,               // slave/interconnect HREADY
    input  [31:0]     HRDATA,                 // from slave
    input             HRESP,                  // 0 = OKAY, 1 = ERROR

    // Local outputs
    output reg [31:0] requested_rdata,
    output reg [31:0] corresponding_address_of_rdata,
    output reg        data_valid,
    output reg        error_in_address,
    output reg        slave_response,

    // AHB master signals (bus side)
    output reg [31:0] HADDR,
    output reg [1:0]  HTRANS,
    output reg [2:0]  HSIZE,
    output reg [2:0]  HBURST,
    output reg        HWRITE,
    output reg [31:0] HWDATA
);

//------------------------------------------------------------------------------
// local params
//------------------------------------------------------------------------------
localparam SINGLE  = 3'b000;
localparam INCR    = 3'b001;
localparam WRAP4   = 3'b010;
localparam INCR4   = 3'b011;
localparam WRAP8   = 3'b100;
localparam INCR8   = 3'b101;
localparam WRAP16  = 3'b110;
localparam INCR16  = 3'b111;

localparam TR_IDLE   = 2'b00;
localparam TR_BUSY   = 2'b01;
localparam TR_NONSEQ = 2'b10;
localparam TR_SEQ    = 2'b11;

//------------------------------------------------------------------------------
// internal regs/wires
//------------------------------------------------------------------------------
reg  [4:0] wrapping_brusts;         // number of beats for wrap
reg  [2:0] transfer_size;           // latched HSIZE
reg  [9:0] initial_address;         // latched low-10b
reg  [21:0] slave_selection;        // latched upper-22b
reg  [2:0] request_brust_reg;       // latched HBURST
reg        request_operation_reg;   // latched R/W
reg  [5:0] counter;                 // beat counter (enough for 16)
reg  [9:0] Haddr;                   // computed low-10b address
reg [10:0] address_with_overflow;   // for overflow/debugging
reg  [3:0] address_inc_length;      // bytes per beat: 1,2,4,8
reg  [4:0] max_count_limit;         // number of beats - 1 (for fixed bursts)

wire [11:0] boundry_size;           // in bytes (may be up to 1024)
wire [9:0]  base_boundry_addr;      // aligned start inside 1KB
wire        align_error;
wire        kb_cross_error;
wire        addr_error_wire;

//------------------------------------------------------------------------------
// Latch new request
//------------------------------------------------------------------------------
always @(posedge clk or negedge rst_n) begin
    if (!rst_n) begin
        initial_address        <= 10'd0;
        slave_selection        <= 22'd0;
        request_brust_reg      <= SINGLE;
        request_operation_reg  <= 1'b0;
        transfer_size          <= 3'd0;
        counter                <= 6'd0;
        data_valid             <= 1'b0;
        requested_rdata        <= 32'd0;
        corresponding_address_of_rdata <= 32'd0;
        error_in_address       <= 1'b0;
        slave_response         <= 1'b0;
        HADDR                  <= 32'd0;
        HTRANS                 <= TR_IDLE;
        HSIZE                  <= 3'd2; // default word
        HBURST                 <= SINGLE;
        HWRITE                 <= 1'b0;
        HWDATA                 <= 32'd0;
    end else begin
        // accept request when not busy (you may add a busy flag externally)
        if (req_i) begin
            initial_address       <= request_address;
            slave_selection       <= request_slave;
            request_brust_reg     <= request_brust;
            request_operation_reg <= request_operation;
            transfer_size         <= request_transfer_data_size;
            // reset counter for new request
            counter               <= 6'd0;
            // clear flags
            data_valid            <= 1'b0;
            slave_response        <= 1'b0;
            error_in_address      <= 1'b0;
            // latch write data
            HWDATA                <= requested_wrdata;
        end

        // capture read data on HREADY (i.e., beat completes)
        if (HREADY_i) begin
            // if read (operation=0) capture HRDATA when valid
            if (request_operation_reg == 1'b0) begin
                requested_rdata <= HRDATA;
                corresponding_address_of_rdata <= {slave_selection, Haddr};
                data_valid <= 1'b1;
            end else begin
                data_valid <= 1'b0;
            end

            // capture HRESP
            
        end else begin
            data_valid <= 1'b0;
        end
        slave_response <= HRESP;
        // update HADDR and bus outputs (HTRANS/HSIZE/HBURST/HWRITE/HWDATA)
        HADDR  <= {slave_selection, Haddr};
        HSIZE  <= transfer_size;
        HBURST <= request_brust_reg;
        HWRITE <= request_operation_reg;
        // HWDATA already latched above on request
    end
end

//------------------------------------------------------------------------------
// compute address increment length from HSIZE
//------------------------------------------------------------------------------


// aligned base inside 1KB

//------------------------------------------------------------------------------
// compute Haddr and max_count_limit
//------------------------------------------------------------------------------

//------------------------------------------------------------------------------
// beat counter (pos. edge clock)
//------------------------------------------------------------------------------


//------------------------------------------------------------------------------
// address error checks: alignment and 1KB crossing for fixed INCR bursts
//------------------------------------------------------------------------------


endmodule
