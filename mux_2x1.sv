module mux_2x1 #(parameter WIDTH = 16) (
    output logic [WIDTH -1 :0] out,
    input  logic [WIDTH -1 :0] in0,
    input  logic [WIDTH -1 :0] in1,
    input  logic               sel
);


always_comb begin
    if (sel) begin
        out = in1;
    end
    else begin
        out = in0;
    end
end
endmodule