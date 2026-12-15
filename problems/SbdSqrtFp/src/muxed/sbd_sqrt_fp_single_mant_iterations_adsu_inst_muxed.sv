
module sbd_sqrt_fp_single_mant_iterations_adsu_inst_muxed (
    input logic[47:0] A,
    input logic[47:0] B,
    input logic ADD,
    input logic C_IN,
    output logic C_OUT,
    output logic[47:0] S,input logic pc_sel0, pc_sel1, pc_sel2, pc_sel3
);
    wire logic[47:0] Bx;
    wire logic [47:0] Bx_papercuts;
    assign Bx_papercuts = {(pc_sel0 ? 1'b0 : Bx[47]), Bx[46:0]};
    wire logic[48:0] tmp;
    wire logic [48:0] tmp_papercuts;
    assign tmp_papercuts = {(pc_sel1 ? 1'b0 : tmp[48]), tmp[47:0]};
    assign Bx = ((pc_sel2 ? (B) :(pc_sel3 ? ( {48{~(ADD)}}) :(B ^ {48{~(ADD)}}))));
    assign tmp = ((A + Bx_papercuts) + C_IN);
    assign S = tmp_papercuts[47:0];
    assign C_OUT = tmp_papercuts[48];
endmodule