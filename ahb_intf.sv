module ahb_intf #(
    ADDR_WIDTH = 32,
    DATA_WIDTH = 32
)   (

    output logic                    HREADYOUT,
    output logic                    HRESP,
    output logic                    ram_wr_en,
    output logic [DATA_WIDTH-1:0]   ram_wr_data,
    input  logic                    HSEL,
    input  logic                    HWRITE,
    input  logic [DATA_WIDTH-1:0]   HWDATA,
    input  logic [2         -1:0]   HADDR_intf,
    input  logic [3         -1:0]   HSIZE,
    input  logic [3         -1:0]   HBURST,
    input  logic [2         -1:0]   HTRANS,
    input  logic                    clk,
    input  logic                    rstn
);


    //additional signals decleration
    logic HREADYOUT_comb,HRESP_comb;


    localparam  BUSY    = 2'b01,
                NONSEQ  = 2'b10,
                SEQ     = 2'b11;

    


    // FSM states
    typedef enum logic [1:0] {
        IDLE,
        WRITE,
        READ,
        ERROR
    } state_t;

    // State registers
    state_t current_state, next_state;

    always_ff @(posedge clk or negedge rstn) begin
        if (!rstn) begin
            current_state      <= IDLE;
            HREADYOUT          <= '0;
            HRESP              <= '0;
        end
        else begin
            if (HSEL) begin
                current_state <= next_state;
            end else begin
                current_state <= IDLE;
            end
            HREADYOUT          <= HREADYOUT_comb;
            HRESP              <= HRESP_comb;
        end
    end

    always_comb begin
        
        next_state      = current_state;
        HRESP_comb      = '0;
        HREADYOUT_comb  = '1;
        ram_wr_en = '0;
        case (current_state)
            IDLE: begin
                if (HTRANS == IDLE) begin
                    next_state = IDLE;
                    HREADYOUT_comb  = '1; /* this line is added as the Hready is deasserted only if it indicates wait state */
                end
                else if (HTRANS == NONSEQ) begin
                    if (HWRITE) begin
                       next_state = WRITE; 
                       HREADYOUT_comb  = '1;
                       ram_wr_en = 1;
                    end
                    else begin
                        next_state = READ;
                        HREADYOUT_comb  = '1;
                    end
                end
                else if (HTRANS == SEQ) begin
                    next_state = ERROR;
                    HRESP_comb = '1;
                    HREADYOUT_comb  = '1;
                    ram_wr_en = 1; 
                end
                else begin 
                    next_state = IDLE;
                end
            end

            WRITE: begin
                //HREADYOUT_comb  = '1;
                if (( HTRANS == SEQ ) | (HTRANS == NONSEQ)) begin
                    if (HWRITE == 1) begin
                        next_state = WRITE;
                        ram_wr_en = 1;
                        HREADYOUT_comb  = '1;
                    end
                    else begin
                        next_state = ERROR;
                        HRESP_comb = '1;
                    end
                end
                else if (HTRANS == BUSY) begin
                    next_state = WRITE;
                    HREADYOUT_comb  = '1;
                end
                else begin
                    next_state = IDLE;
                end
            end

            READ: begin
                
                if (( HTRANS == SEQ ) | (HTRANS == NONSEQ)) begin
                    if (HWRITE == 0) begin
                        next_state = READ;
                        HREADYOUT_comb  = '1;
                    end
                    else begin
                        next_state = ERROR;
                        HRESP_comb = '1;
                    end
                end
                else if (HTRANS == BUSY) begin
                    next_state = READ;
                    HREADYOUT_comb  = '1;
                end
                else begin
                    next_state = IDLE;
                end
            end

            ERROR: begin
                if (HTRANS == IDLE) begin
                    next_state = IDLE;
                end
                else begin
                    next_state = ERROR;
                    HRESP_comb = '1;
                end
            end
            default: begin 
                next_state      = IDLE;
                HRESP_comb      = '0;
                HREADYOUT_comb  = '0;
            end
        endcase
    end



logic [DATA_WIDTH-1:0] u0_mux_4x1_out,u0_mux_2x1_out;
mux_4x1 #(
    .WIDTH(DATA_WIDTH)
) u0_mux_4x1 (
    .out    (u0_mux_4x1_out),
    .in00   ({          HWDATA[31:24] , 24'd0   }),
    .in01   ({   8'd0,  HWDATA[23:16] , 16'd0   }),
    .in10   ({  16'd0,  HWDATA[15: 8] ,  8'd0   }),
    .in11   ({  24'd0,  HWDATA[7 : 0]           }),
    .sel    (HADDR_intf)
);

mux_2x1 #(
    .WIDTH(DATA_WIDTH)
) u0_mux_2x1 (
    .out    (u0_mux_2x1_out),
    .in0    ({          HWDATA[31:16] , 16'd0   }),
    .in1    ({  16'd0 , HWDATA[15: 0]           }),
    .sel    (HADDR_intf [0])
);

mux_4x1 #(
    .WIDTH(DATA_WIDTH)
) u1_mux_4x1 (
    .out    (ram_wr_data),
    .in00   (u0_mux_4x1_out ),
    .in01   (u0_mux_2x1_out ),
    .in10   (HWDATA[31:0]   ),
    .in11   ('d0            ),
    .sel    (HSIZE[1:0]     )
);

endmodule