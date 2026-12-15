
module sbd_sqrt_fp_single_exp_adjust_adsu_muxed (
    input logic[7:0] A,
    input logic[7:0] B,
    input logic ADD,
    input logic C_IN,
    output logic C_OUT,
    output logic[7:0] S,input logic pc_sel0, pc_sel1, pc_sel2, pc_sel3
);
    wire logic[7:0] Bx;
    wire logic [7:0] Bx_papercuts;
    assign Bx_papercuts = {(pc_sel0 ? 1'b0 : Bx[7]), Bx[6:0]};
    wire logic[8:0] tmp;
    wire logic [8:0] tmp_papercuts;
    assign tmp_papercuts = {(pc_sel1 ? 1'b0 : tmp[8]), tmp[7:0]};
    assign Bx = ((pc_sel2 ? (B) :(pc_sel3 ? ( {8{~(ADD)}}) :(B ^ {8{~(ADD)}}))));
    assign tmp = ((A + Bx_papercuts) + C_IN);
    assign S = tmp_papercuts[7:0];
    assign C_OUT = tmp_papercuts[8];
endmodule