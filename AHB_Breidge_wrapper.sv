module AHB_Bridge (
    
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
    input             master_valid_data,
    // Local outputs
    output  [31:0] requested_rdata,
    output  [31:0] corresponding_address_of_rdata,
    output         data_valid,
    output         error_in_address, 
    output         slave_response,
    
    // AHB master signals (bus side)
    output  [31:0] HADDR,  
    output  [1:0]  HTRANS,
    output  [2:0]  HSIZE ,
    output  [2:0]  HBURST,
    output         HWRITE,
    output  [31:0] HWDATA
);

wire [9:0]  initial_address,slave_specific_addr;
wire [2:0]  transfer_size;
wire [4:0] counter,max_count_limit;
wire       count_incr,count_clr;
wire [3:0] address_inc_length;
wire [3:0] mem_rd_addr,mem_wr_addr;
HADDR_generator ADDR_Generator_block (
  .initial_address(initial_address),
  .counter(counter),
  .transfer_size(HSIZE),
  .request_brust_reg(HBURST),
  .Haddr(HADDR[9:0]),
  .address_inc_length(address_inc_length)
);

count_limit_generator Count_limit_generator_block
(
  .request_brust_reg(HBURST),
  .max_count_limit (max_count_limit)
);

transfer_fsm TRANSFER_FSM_BLOCK (
           .clk(clk), 
           .rst_n(rst_n), 
           .req_i(req_i), 
           .HREADY(HREADY_i),
           .master_busy(master_busy),
           .max_count_limit(max_count_limit),
           .count(counter),
           .request_brust_reg(HBURST),
           .HTRANS(HTRANS),
           .count_incr(count_incr),
           .count_clr(count_clr),
           .busy(busy)
);

AHB_Master_counter Counter_Block (
    .clk(clk),
    .rst_n(rst_n),
    .count_incr(count_incr),
    .count_clr(count_clr),
    .counter(counter)
);

error_detector ERROR_DETECTION_BLOCK (
 .clk(clk),
 .rst_n(rst_n),
 .initial_address(initial_address),
 .address_inc_length(address_inc_length),
 .request_brust_reg(HBURST),
 .max_count_limit(max_count_limit),
 .req_i(req_i),
 .align_error(align_error),
 .kb_cross_error(kb_cross_error),
 .error_in_address(error_in_address)
);

configuration_register CONF_REG_BLOCK
(
    .clk(clk),
    .rst_n(rst_n),
    .req_i(req_i),
    .request_address(request_address),
    .request_slave(request_slave),
    .request_brust(request_brust),
    .request_operation(request_operation),
    .requested_wrdata(requested_wrdata),
    .request_transfer_data_size(request_transfer_data_size),
    .initial_address(initial_address),
    .requested_slave_reg(HADDR[31:10]),
    .HBURST(HBURST),
    .HWRITE(HWRITE),
    .HSIZE(HSIZE)
);

AHB_bridge_control_unit AHB_bridge_control_unit_block
(
    .clk(clk),
    .rst_n(rst_n),
    .master_valid_data(master_valid_data),
    .addr_clr(req_i),
    .counter(counter),
    .rd_addr(mem_rd_addr),
    .wr_addr(mem_wr_addr),
    .wr_en(wr_en)
);

internal_mem AHB_Breidge_internal_mem 

(
    .clk(clk),
    .rst_n(rst_n),
    .wr_en(master_valid_data),
    .rd_addr(mem_rd_addr),
    .wr_addr(mem_wr_addr),
    .wr_data(requested_wrdata),
    .rd_data(HWDATA)
);

assign requested_rdata = HRDATA;

endmodule