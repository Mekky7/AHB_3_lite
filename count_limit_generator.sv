module count_limit_generator(
    input [2:0] request_brust_reg,
    output reg [4:0] max_count_limit
);

localparam SINGLE  = 3'b000;
localparam INCR    = 3'b001;
localparam WRAP4   = 3'b010;
localparam INCR4   = 3'b011;
localparam WRAP8   = 3'b100;
localparam INCR8   = 3'b101;
localparam WRAP16  = 3'b110;
localparam INCR16  = 3'b111;


always @(*) begin
    // defaults
    max_count_limit      = 5'd0;

    case (request_brust_reg)
        SINGLE: begin

            max_count_limit = 5'd1;

        end

        INCR: begin
            // treat as long/undefined; here we still generate addresses by increment
            max_count_limit = 5'd31; // a practical cap (user may control length externally)
        end

        INCR4: begin
    
            max_count_limit = 5'd3;
    
        end

        INCR8: begin
           
            max_count_limit = 5'd7;
           
           end

        INCR16: begin
            
            max_count_limit = 5'd15;
            
            end

        WRAP4: begin
           
            max_count_limit = 5'd3;
           
           end

        WRAP8: begin

            max_count_limit = 5'd7;

        end

        WRAP16: begin
            
            max_count_limit = 5'd15;
            
            end

        default: begin

            max_count_limit = 5'd0;

        end
    endcase
end


endmodule