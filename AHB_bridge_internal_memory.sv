module internal_mem (
    input  clk,rst_n,
    input  wr_en,
    input  [3:0] rd_addr,wr_addr,
    input  [31:0] wr_data,
    output [31:0] rd_data
);
    integer i;
    reg [31:0] MEM [15:0];
always @(posedge clk or negedge rst_n) begin
    if (!rst_n) begin
        for (i = 0;i < 16 ; i = i + 1 ) begin
            MEM [i] <= 0;
        end
    end else begin
        if (wr_en) begin
            MEM [wr_addr] <= wr_data;
        end
    end
end

assign rd_data = MEM [rd_addr];
endmodule