module diffeq_f_systemC_muxed (
    input logic[31:0] aport,
    input logic[31:0] dxport,
    output reg[31:0] xport,
    output reg[31:0] yport,
    output reg[31:0] uport,
    input logic clk,
    input logic reset,input logic pc_sel0, pc_sel1, pc_sel2, pc_sel3, pc_sel4
);
    wire logic[31:0] temp;
    wire logic [31:0] temp_papercuts;
    assign temp_papercuts = {(pc_sel4 ? 1'b0 : temp[31]), temp[30:0]};
    assign temp = (uport * dxport);
    always @(posedge clk) begin
        if ((pc_sel1 || (!pc_sel0 && ((reset == 1'b1))))) begin
            xport <= 0;
            yport <= 0;
            uport <= 0;
        end
        else if ((pc_sel3 || (!pc_sel2 && ((xport < aport))))) begin
            xport <= (xport + dxport);
            yport <= (yport + temp_papercuts);
            uport <= ((uport - (temp_papercuts * (5 * xport))) - (dxport * (3 * yport)));
        end
    end
endmodule