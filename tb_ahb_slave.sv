`timescale 1ns/1ps

module tb_ahb_slave;

  // Parameters
  localparam DATA_WIDTH = 32;
  localparam ADDR_WIDTH = 32;

  // DUT signals
  logic                    HREADYOUT;
  logic                    HRESP;
  logic [DATA_WIDTH-1:0]   HRDATA;
  logic [DATA_WIDTH-1:0]   HWDATA;
  logic                    HSEL;
  logic [ADDR_WIDTH-1:0]   HADDR;
  logic                    HWRITE;
  logic [2:0]              HSIZE;
  logic [2:0]              HBURST;
  logic [1:0]              HTRANS;
  logic                    clk;
  logic                    rstn;

  // ----------------------------
  // Clock generation
  // ----------------------------
  localparam clk_period = 10;
  initial begin
    clk = 0;
    forever #(clk_period/2) clk = ~clk;   // 100 MHz
  end

  // ----------------------------
  // Reset generation
  // ----------------------------
  initial begin
    rstn = 0;
    #100;
    rstn = 1;
  end

  // ----------------------------
  // DUT instantiation
  // ----------------------------
  ahb_slave #(
    .DATA_WIDTH(DATA_WIDTH),
    .ADDR_WIDTH(ADDR_WIDTH)
  ) dut (
    .HREADYOUT(HREADYOUT),
    .HRESP    (HRESP),
    .HRDATA   (HRDATA),
    .HWDATA   (HWDATA),
    .HSEL     (HSEL),
    .HADDR    (HADDR),
    .HWRITE   (HWRITE),
    .HSIZE    (HSIZE),
    .HBURST   (HBURST),
    .HTRANS   (HTRANS),
    .clk      (clk),
    .rstn     (rstn)
  );

  // ----------------------------
  // Simple AHB Master driver tasks
  // ----------------------------

  // Single write
  task automatic ahb_write(input [ADDR_WIDTH-1:0] addr,
                           input [DATA_WIDTH-1:0] data);
    begin
      @(posedge clk);
      #(0.5*clk_period)
      HSEL   <= 1;
      HADDR  <= addr;
      HWRITE <= 1;
      HTRANS <= 2'b10;  // NONSEQ
      HSIZE  <= 3'b010; // word = 32-bit
      HBURST <= 3'b000; // SINGLE
      HWDATA <= data;

      @(posedge clk);
      #(0.5*clk_period)
      HSEL   <= 0;
      HWRITE <= 0;
      HTRANS <= 2'b00; // IDLE
    end
  endtask

  // Single read
  task automatic ahb_read(input  [ADDR_WIDTH-1:0] addr,
                          output [DATA_WIDTH-1:0] data);
    begin
      @(posedge clk);
      #(0.5*clk_period)
      HSEL   <= 1;
      HADDR  <= addr;
      HWRITE <= 0;
      HTRANS <= 2'b10;  // NONSEQ
      HSIZE  <= 3'b010;
      HBURST <= 3'b000;

      @(posedge clk);
      #(0.5*clk_period)
      HSEL   <= 0;
      HTRANS <= 2'b00;

      wait (HREADYOUT);
      data = HRDATA;
    end
  endtask

  // Burst write (INCR4/8/16)
  task automatic ahb_burst_write(input [ADDR_WIDTH-1:0] start_addr,
                                 input [2:0]            burst_type,
                                 input [DATA_WIDTH-1:0] data_array[0:15]);
    int beats;
    int i;
    begin
      case (burst_type)
        3'b001: beats = 4;   // INCR4
        3'b011: beats = 8;   // INCR8
        3'b101: beats = 16;  // INCR16
        default: beats = 1;
      endcase

      for (i = 0; i < beats; i++) begin
        @(posedge clk);
        #(0.5*clk_period)
        HSEL   <= 1;
        HADDR  <= start_addr + (i*4);
        HWRITE <= 1;
        HSIZE  <= 3'b010;   // word
        HBURST <= burst_type;
        HTRANS <= (i == 0) ? 2'b10 : 2'b11; // NONSEQ then SEQ
        HWDATA <= data_array[i];
      end

      @(posedge clk);
      #(0.5*clk_period)
      HSEL   <= 0;
      HWRITE <= 0;
      HTRANS <= 2'b00;
    end
  endtask

  // Burst read (INCR4/8/16)
  task automatic ahb_burst_read(input  [ADDR_WIDTH-1:0] start_addr,
                                input  [2:0]            burst_type,
                                output [DATA_WIDTH-1:0] data_array[0:15]);
    int beats;
    int i;
    begin
      case (burst_type)
        3'b001: beats = 4;
        3'b011: beats = 8;
        3'b101: beats = 16;
        default: beats = 1;
      endcase

      for (i = 0; i < beats; i++) begin
        @(posedge clk);
        #(0.5*clk_period)
        HSEL   <= 1;
        HADDR  <= start_addr + (i*4);
        HWRITE <= 0;
        HSIZE  <= 3'b010;
        HBURST <= burst_type;
        HTRANS <= (i == 0) ? 2'b10 : 2'b11;

        @(posedge clk);
        #(0.5*clk_period)
        wait (HREADYOUT);
        data_array[i] = HRDATA;
      end

      @(posedge clk);
      #(0.5*clk_period)
      HSEL   <= 0;
      HTRANS <= 2'b00;
    end
  endtask

  // ----------------------------
  // Stimulus
  // ----------------------------
  initial begin
    logic [31:0] rdata;
    logic [31:0] burst_wdata [0:15];
    logic [31:0] burst_rdata [0:15];

    // Initialize master signals
    HSEL   = 1;
    HADDR  = 0;
    HWRITE = 0;
    HSIZE  = 0;
    HBURST = 0;
    HTRANS = 0;
    HWDATA = 0;

    @(posedge rstn);
    @(posedge clk);
    #(0.5*clk_period)

    // --- Single transfer check ---
    ahb_write(32'h0000_0000, 32'hDEADBEEF);
    ahb_write(32'h0000_0004, 32'h12345678);

    ahb_read(32'h0000_0000, rdata);
    $display("Single read [0x0] = %h", rdata);
    if (rdata === 32'hDEADBEEF) begin
        $display("Test Case Passed");
    end else $error("Test Case Failed");
    ahb_read(32'h0000_0004, rdata);
    $display("Single read [0x4] = %h", rdata);
    if (rdata === 32'h12345678) begin
        $display("Test Case Passed");
    end else $error("Test Case Failed");

    // --- Incrementing burst check ---
    burst_wdata[0] =  32'hAAAA_0000;
    burst_wdata[1] =  32'hAAAA_0001;
    burst_wdata[2] =  32'hAAAA_0002;
    burst_wdata[3] =  32'hAAAA_0003;
    burst_wdata[4] =  32'hAAAA_0004;
    burst_wdata[5] =  32'hAAAA_0005;
    burst_wdata[6] =  32'hAAAA_0006;
    burst_wdata[7] =  32'hAAAA_0007;
    burst_wdata[8] =  32'hAAAA_0008;
    burst_wdata[9] =  32'hAAAA_0009;
    burst_wdata[10] = 32'hAAAA_000A;
    burst_wdata[11] = 32'hAAAA_000B;
    burst_wdata[12] = 32'hAAAA_000C;
    burst_wdata[13] = 32'hAAAA_000D;
    burst_wdata[14] = 32'hAAAA_000E;
    burst_wdata[15] = 32'hAAAA_000F;


    ahb_burst_write(32'h0000_0010, 3'b101, burst_wdata); // INCR4
    ahb_burst_read (32'h0000_0010, 3'b101, burst_rdata);

    foreach (burst_rdata[i]) begin
      $display("Burst read[%0d] = %h", i, burst_rdata[i]);
      if (burst_rdata[i] !== burst_wdata[i])
        $error("Burst mismatch at beat %0d!", i);
    end

    $finish;
  end

endmodule
