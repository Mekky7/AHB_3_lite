module AHB_bridge_control_unit
(
    input clk,rst_n,master_valid_data,addr_clr,
    input [4:0] counter,
    output reg [3:0] rd_addr,wr_addr,
    output reg wr_en
);

reg [5:0] prev_count_value;

always @(posedge clk or negedge rst_n) begin
    if (! rst_n) begin
        prev_count_value <= 0;
    end else begin
        prev_count_value <= counter;
    end
end

always @(posedge clk or negedge rst_n) begin
    if (! rst_n) begin
        rd_addr <= 0;
    end else begin
    if(addr_clr) begin
        rd_addr <= 0;
    end else begin
        if(counter != prev_count_value)
                
                rd_addr <= rd_addr + 1;
    
    end
    end
end


always @(posedge clk or negedge rst_n) begin
    if (! rst_n) begin
        wr_addr <= 0;
    end else begin
        if(addr_clr) begin
          wr_addr <= 0;
        end else if(master_valid_data)
        begin
        wr_addr <= wr_addr + 1;
       end
    end
end



endmodule