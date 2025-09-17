module configuration_register
(
    input             clk,
    input             rst_n,                      // active-low reset (kept consistent)
    input             req_i,
    input  [9:0]      request_address,          // low 10b within 1KB window
    input  [21:0]     request_slave,           // upper 22b (slave base)
    input  [2:0]      request_brust,          // HBURST encoding
    input             request_operation,     // 0=read,1=write
    input  [31:0]     requested_wrdata,     // try to find solution for this 
    input  [2:0]      request_transfer_data_size, // HSIZE

    input  [31:0]     HRDATA,                 // from slave
    input             HRESP,  
    input             busy,

    output reg [9:0] initial_address,
    output reg [21:0] requested_slave_reg,
    output reg [2:0] HBURST,
    output reg HWRITE,
    output reg [2:0] HSIZE
);

always @(posedge clk or negedge rst_n) begin
if (!rst_n) begin

    HSIZE <= 0;
    initial_address <= 0;
    requested_slave_reg <= 0;
    HWRITE <= 0;
    HBURST <= request_brust;

end else begin
    if (req_i) begin
    
    HSIZE <= request_transfer_data_size;
    initial_address <= request_address;
    requested_slave_reg <= request_slave;
    HWRITE <= request_operation;
    HBURST <= request_brust;
    
    end

end
end

endmodule