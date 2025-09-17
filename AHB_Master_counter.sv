module AHB_Master_counter (
    input  clk,rst_n,
    input count_incr,count_clr,
    output reg [4:0] counter
);

always @(posedge clk or negedge rst_n) begin
    if (!rst_n) begin
        counter <= 0;
    end else begin
        if (count_clr) begin
            
                    counter <= 0;
        end else if (count_incr) begin
            
                    counter <= counter +1;
        end
    end
end
endmodule