module ahb_slave #(
    ADDR_WIDTH = 32,
    DATA_WIDTH = 32
) (

    output logic                    HREADYOUT,
    output logic                    HRESP,
    output logic [DATA_WIDTH-1:0]   HRDATA,

    input  logic [DATA_WIDTH-1:0]   HWDATA,
    input  logic                    HSEL,
    input  logic [ADDR_WIDTH-1:0]   HADDR,
    input  logic                    HWRITE,
    input  logic [3         -1:0]   HSIZE,
    input  logic [3         -1:0]   HBURST,
    input  logic [2         -1:0]   HTRANS,
    input  logic                    clk,
    input  logic                    rstn
);

logic [31:0] ram_wr_data;
logic HRESP_comb;

ram #(
    .DATA_WIDTH(DATA_WIDTH),
    .ADDR_WIDTH(8)     
) u0_ram (
    .rd_data    (HRDATA), 
    .wr_data    (ram_wr_data),
    .wr_en      (ram_wr_en),
    .addr       (HADDR[9:2]), //byte (msb,2,1,Lsb)
    .clk        (clk),
    .rstn       (rstn)
);


ahb_intf #(
    .DATA_WIDTH(DATA_WIDTH),
    .ADDR_WIDTH(ADDR_WIDTH) 
) u0_ahb_intf (
.HREADYOUT      (HREADYOUT),
.HRESP          (HRESP),
.ram_wr_en      (ram_wr_en),
.ram_wr_data    (ram_wr_data),
.HSEL           (HSEL),
.HWDATA         (HWDATA),
.HADDR_intf     (HADDR[1:0]),
.HWRITE         (HWRITE),
.HSIZE          (HSIZE),
.HBURST         (HBURST),
.HTRANS         (HTRANS),
.clk            (clk),
.rstn           (rstn)    
);






  




endmodule