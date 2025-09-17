module ahb (

input  logic        clk,
input  logic        rst_n,                  
input  logic        req_i,
input  logic        master_valid_data,
input  logic [9:0]  request_address,         
input  logic [21:0] request_slave,          
input  logic [2:0]  request_brust,          
input  logic        request_operation,
input  logic [31:0] requested_wrdata,
input  logic [2:0]  request_transfer_data_size,
output logic [31:0] requested_rdata,
output logic [31:0] corresponding_address_of_rdata,
output logic        data_valid,
output logic        error_in_address,
output logic        slave_response
);


logic [31:0] HADDR;
logic [1:0]  HTRANS;
logic [2:0]  HSIZE;
logic [2:0]  HBURST;
logic        HWRITE;
logic [31:0] HWDATA;
logic        HREADYOUT;
logic [31:0] HRDATA;
logic        HRESP;


AHB_Bridge u0_AHB_Bridge (
.clk(clk),
.rst_n(rst_n),                  
.req_i(req_i),
.request_address(request_address),        
.request_slave(request_slave),          
.request_brust(request_brust),          
.request_operation(request_operation),     
.requested_wrdata(requested_wrdata),
.request_transfer_data_size(request_transfer_data_size),
.HREADY_i(HREADYOUT),              
.HRDATA(HRDATA),
.HRESP(HRESP),
.master_valid_data(master_valid_data),
.requested_rdata(requested_rdata),
.corresponding_address_of_rdata(corresponding_address_of_rdata),
.data_valid(data_valid),
.error_in_address(error_in_address),
.slave_response(slave_response),
.HADDR(HADDR),
.HTRANS(HTRANS),
.HSIZE(HSIZE),
.HBURST(HBURST),
.HWRITE(HWRITE),
.HWDATA(HWDATA)

);

ahb_slave #(
    .ADDR_WIDTH(32),
    .DATA_WIDTH(32)
) u0_ahb_slave (

.HREADYOUT(HREADYOUT),
.HRESP(HRESP),
.HRDATA(HRDATA),
.HWDATA(HWDATA),
.HSEL(HADDR[11]),
.HADDR(HADDR),
.HWRITE(HWRITE),
.HSIZE(HSIZE),
.HBURST(HBURST),
.HTRANS(HTRANS),
.clk(clk),
.rstn(rst_n)

);


    
endmodule