module HADDR_generator(
 input [9:0] initial_address,
 input [4:0] counter,
 input [2:0] transfer_size,
 input [2:0] request_brust_reg,

 output reg [9:0] Haddr,
 output reg  [3:0] address_inc_length
);



localparam SINGLE  = 3'b000;
localparam INCR    = 3'b001;
localparam WRAP4   = 3'b010;
localparam INCR4   = 3'b011;
localparam WRAP8   = 3'b100;
localparam INCR8   = 3'b101;
localparam WRAP16  = 3'b110;
localparam INCR16  = 3'b111;

localparam TR_IDLE   = 2'b00;
localparam TR_BUSY   = 2'b01;
localparam TR_NONSEQ = 2'b10;
localparam TR_SEQ    = 2'b11;


wire [9:0] base_boundry_addr;
wire [11:0] boundry_size;
reg  [4:0] wrapping_brusts;


always @(*) begin
    // defaults
    Haddr                = initial_address;
    
    case (request_brust_reg)
        SINGLE: begin
            wrapping_brusts = 5'd1;
        end

        INCR: begin
            // treat as long/undefined; here we still generate addresses by increment
            Haddr = initial_address + counter * address_inc_length;
        end

        INCR4: begin
            Haddr = initial_address + counter * address_inc_length;
        end

        INCR8: begin
            Haddr = initial_address + counter * address_inc_length;
        end

        INCR16: begin
            Haddr = initial_address + counter * address_inc_length;
        end

        WRAP4: begin
            Haddr = base_boundry_addr | ( (initial_address + counter * address_inc_length) & (boundry_size - 1) );
        end

        WRAP8: begin
          
            Haddr = base_boundry_addr | ( (initial_address + counter * address_inc_length) & (boundry_size - 1) );
        end

        WRAP16: begin
            Haddr = base_boundry_addr | ( (initial_address + counter * address_inc_length) & (boundry_size - 1) );
        end

        default: begin
            Haddr = initial_address;
        end
    endcase
end



always @(*) begin
    // defaults
    wrapping_brusts      = 5'd0;
      case (request_brust_reg)
        SINGLE: begin
            wrapping_brusts = 5'd1;
           end

        INCR: begin
            // treat as long/undefined; here we still generate addresses by increment
            wrapping_brusts = 5'd0; // meaning "undefined"
            end

        INCR4: begin
            wrapping_brusts = 5'd4;
            end

        INCR8: begin
            wrapping_brusts = 5'd8;
           end

        INCR16: begin
            wrapping_brusts = 5'd16;
           end

        WRAP4: begin
            wrapping_brusts = 5'd4;
         
        end

        WRAP8: begin
            wrapping_brusts = 5'd8;
          
        end

        WRAP16: begin
            wrapping_brusts = 5'd16;
           
        end

        default: begin
            wrapping_brusts = 5'd1;
          
        end
    endcase
end



//------------------------------------------------------------------------------
// compute address increment length from HSIZE
//------------------------------------------------------------------------------
always @(*) begin
    case (transfer_size)
        3'b000: address_inc_length = 4'd1; // 1 byte
        3'b001: address_inc_length = 4'd2; // 2 bytes
        3'b010: address_inc_length = 4'd4; // 4 bytes
        3'b011: address_inc_length = 4'd8; // 8 bytes
        default: address_inc_length = 4'd4;
    endcase
end
//------------------------------------------------------------------------------
// boundary helpers (within 1KB window)
//------------------------------------------------------------------------------
  
assign boundry_size      = address_inc_length * wrapping_brusts;        // in bytes
assign base_boundry_addr = initial_address & ~( (boundry_size - 1) );

endmodule