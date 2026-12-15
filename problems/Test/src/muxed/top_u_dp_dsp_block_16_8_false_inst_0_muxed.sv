
module top_u_dp_dsp_block_16_8_false_inst_0_muxed (
    input logic clk,
    input logic ena,
    input logic aclr,
    input logic[15:0] ax,
    input logic[7:0] ay,
    input logic[15:0] bx,
    input logic[7:0] by,
    input logic[63:0] chainin,
    output logic[63:0] chainout,
    output logic[23:0] resulta,input logic pc_sel0, pc_sel1, pc_sel2, pc_sel3, pc_sel4, pc_sel5, pc_sel6
);
    reg[15:0] ax_reg;
    reg [15:0] ax_reg_papercuts;
    assign ax_reg_papercuts = {(pc_sel2 ? 1'b0 : ax_reg[15]), ax_reg[14:0]};
    reg[7:0] ay_reg;
    reg [7:0] ay_reg_papercuts;
    assign ay_reg_papercuts = {(pc_sel3 ? 1'b0 : ay_reg[7]), ay_reg[6:0]};
    reg[15:0] bx_reg;
    reg [15:0] bx_reg_papercuts;
    assign bx_reg_papercuts = {(pc_sel4 ? 1'b0 : bx_reg[15]), bx_reg[14:0]};
    reg[7:0] by_reg;
    reg [7:0] by_reg_papercuts;
    assign by_reg_papercuts = {(pc_sel5 ? 1'b0 : by_reg[7]), by_reg[6:0]};
    reg[23:0] resulta_reg;
    reg [23:0] resulta_reg_papercuts;
    assign resulta_reg_papercuts = {(pc_sel6 ? 1'b0 : resulta_reg[23]), resulta_reg[22:0]};
    always @(posedge clk) begin
        if ((pc_sel1 || (!pc_sel0 && (aclr)))) begin
            resulta_reg <= 0;
            ax_reg <= 0;
            ay_reg <= 0;
            bx_reg <= 0;
            by_reg <= 0;
        end
        else begin
            ax_reg <= ax;
            ay_reg <= ay;
            bx_reg <= bx;
            by_reg <= by;
            resulta_reg <= (((ax_reg_papercuts * ay_reg_papercuts) + (bx_reg_papercuts * by_reg_papercuts)) + chainin);
        end
    end
    assign resulta = resulta_reg_papercuts;
    assign chainout = {40'h0, resulta};
endmodule