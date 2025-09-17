module ram #(
    ADDR_WIDTH = 32,
    DATA_WIDTH = 32
) (
    output logic [DATA_WIDTH-1:0]   rd_data,
    input  logic [DATA_WIDTH-1:0]   wr_data, 
    input  logic                    wr_en, 
    input  logic [ADDR_WIDTH-1:0]   addr,
    input  logic                    clk,
    input  logic                    rstn
);
//MEM declaration
logic [DATA_WIDTH-1:0] mem [2**ADDR_WIDTH-1:0];


//MEM initialization
initial begin
    $readmemh("mem_init.txt", mem);
end

always @(posedge clk or negedge rstn) begin : Async_activelow_rst
    if (!rstn) begin
        rd_data <= 'd0;
    end
    else begin
        if (wr_en) begin
            mem[addr] <= wr_data;
        end
        else begin
            rd_data   <= mem[addr];
        end
    end
end

endmodule