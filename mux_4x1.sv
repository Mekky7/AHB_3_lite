module mux_4x1 #(parameter WIDTH = 16) (
    output logic [WIDTH -1 :0] out,
    input  logic [WIDTH -1 :0] in00,
    input  logic [WIDTH -1 :0] in01,
    input  logic [WIDTH -1 :0] in10,
    input  logic [WIDTH -1 :0] in11,
    input  logic [2     -1 :0] sel
);


always_comb begin
    case (sel)
        2'b00: out = in00;
        2'b01: out = in01;
        2'b10: out = in10;
        2'b11: out = in11;
        default: out = '0; 
    endcase
end
endmodule