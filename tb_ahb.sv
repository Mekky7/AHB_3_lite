`timescale 1ns/1ps

module tb_ahb;

  localparam DATA_WIDTH = 32;
  localparam ADDR_WIDTH = 32;
  localparam clk_period = 10;

  logic         req_i;
  logic [9:0]   request_address;         
  logic [21:0]  request_slave;        
  logic [2:0]   request_brust;          
  logic         request_operation;
  logic [31:0]  requested_wrdata;
  logic [2:0]   request_transfer_data_size;
  logic [2:0]   transfer;
  logic [31:0]  requested_rdata;
  logic [31:0]  corresponding_address_of_rdata;
  logic         data_valid;
  logic         error_in_address;
  logic         slave_response;
  logic         clk;
  logic         rst_n;
  logic         master_valid_data;

  ahb DUT (
    .clk(clk),
    .rst_n(rst_n),                  
    .req_i(req_i),
    .master_valid_data(master_valid_data),
    .request_address(request_address),         
    .request_slave(request_slave),          
    .request_brust(request_brust),          
    .request_operation(request_operation),
    .requested_wrdata(requested_wrdata),
    .request_transfer_data_size(request_transfer_data_size),
    .requested_rdata(requested_rdata),
    .corresponding_address_of_rdata(corresponding_address_of_rdata),
    .data_valid(data_valid),
    .error_in_address(error_in_address),
    .slave_response(slave_response)
  );

  initial begin
    clk = 0;
    forever #(clk_period/2) clk = ~clk;
  end

  initial begin
    rst_n = 0;
    master_valid_data = 0;
    req_i = 0;
    request_address = '0;
    request_slave = '0;
    request_brust = '0;
    request_operation = 0;
    requested_wrdata = '0;
    request_transfer_data_size = '0;
    #100;
    rst_n = 1;
  end

  task automatic ahb_write(input [ADDR_WIDTH-1:0] addr,
                           input [DATA_WIDTH-1:0] data);
    begin
      @(negedge clk);
      req_i = 1;
      master_valid_data = 1;
      request_address = addr;
      request_slave = 'b1;
      request_brust = 3'b000;
      request_operation = 1;
      requested_wrdata = data;
      request_transfer_data_size = 3'b010;
      @(negedge clk);
      req_i = 0;
      master_valid_data = 0;
    end
  endtask

  task automatic ahb_read(input [ADDR_WIDTH-1:0] addr);
    begin
      @(negedge clk);
      req_i = 1;
      master_valid_data = 1;
      request_address = addr;
      request_slave = 'b1;
      request_brust = 3'b000;
      request_operation = 0;
      request_transfer_data_size = 3'b010;
      @(negedge clk);
      req_i = 0;
      master_valid_data = 0;
    end
  endtask

  task automatic ahb_burst_write(input [ADDR_WIDTH-1:0] start_addr,
                                 input [2:0]            burst_type,
                                 input [DATA_WIDTH-1:0] data_array [0:15],
                                 input integer beats);
    integer i;
    begin
      for (i = 0; i < beats; i++) begin
        @(negedge clk);
        req_i = (i==0);
        master_valid_data = 1;
        request_address = start_addr + (i*4);
        request_slave = 'b1;
        request_brust = burst_type;
        request_operation = 1;
        requested_wrdata = data_array[i];
        request_transfer_data_size = 3'b010;
      end
      @(negedge clk);
      req_i = 0;
      master_valid_data = 0;
    end
  endtask

  task automatic ahb_burst_read(input [ADDR_WIDTH-1:0] start_addr,
                                input [2:0]            burst_type,
                                input integer          beats);
    integer i;
    begin
      for (i = 0; i < beats; i++) begin
        @(negedge clk);
        req_i = (i==0);
        master_valid_data = 1;
        request_address = start_addr + (i*4);
        request_slave = 'b1;
        request_brust = burst_type;
        request_operation = 0;
        request_transfer_data_size = 3'b010;
      end
      @(negedge clk);
      req_i = 0;
      master_valid_data = 0;
    end
  endtask

  initial begin
    logic [31:0] burst_wdata [0:15];
    integer i;

    @(posedge rst_n);
    @(posedge clk);

    $display("=== Single Write ===");
    ahb_write(32'h0000_0000, 32'hDEAD_BEEF);

    $display("=== Single Read ===");
    ahb_read(32'h0000_0000);

    for (i = 0; i < 4; i++) burst_wdata[i] = 32'h1000_0000 + i;
    $display("=== INCR4 Burst Write ===");
    ahb_burst_write(32'h0000_0010, 3'b011, burst_wdata, 4);

    $display("=== INCR4 Burst Read ===");
    ahb_burst_read(32'h0000_0010, 3'b011, 4);

    for (i = 0; i < 4; i++) burst_wdata[i] = 32'h2000_0000 + i;
    $display("=== WRAP4 Burst Write ===");
    ahb_burst_write(32'h0000_003C, 3'b010, burst_wdata, 4);

    $display("=== WRAP4 Burst Read ===");
    ahb_burst_read(32'h0000_003C, 3'b010, 4);

    #(10*clk_period);
    $stop;
  end

endmodule
