
module top_u_mul_u_FPMult_ExecuteModule_muxed (
    input logic[6:0] a,
    input logic[16:0] b,
    input logic[15:0] MpC,
    input logic[7:0] Ea,
    input logic[7:0] Eb,
    input logic Sa,
    input logic Sb,
    output logic Sp,
    output logic[8:0] NormE,
    output logic[6:0] NormM,
    output logic GRS,input logic pc_sel0, pc_sel1, pc_sel2, pc_sel3, pc_sel4, pc_sel5, pc_sel6, pc_sel7, pc_sel8
);
    wire logic[15:0] Mp;
    wire logic [15:0] Mp_papercuts;
    assign Mp_papercuts = {(pc_sel2 ? 1'b0 : Mp[15]), Mp[14:0]};
    assign Sp = ((pc_sel3 ? (Sa) :(pc_sel4 ? ( Sb) :(Sa ^ Sb))));
    assign Mp = MpC;
    assign NormM = ((pc_sel1 || (!pc_sel0 && (Mp_papercuts[15]))) ? Mp_papercuts[14:8] : Mp_papercuts[13:7]);
    assign NormE = ((Ea + Eb) + Mp_papercuts[15]);
    assign GRS = ((pc_sel5 ? (((pc_sel7 ? (Mp_papercuts[7]) :(pc_sel8 ? ( Mp_papercuts[8]) :(Mp_papercuts[7] & Mp_papercuts[8]))))) :(pc_sel6 ? ( |(Mp_papercuts[6:0])) :(((pc_sel7 ? (Mp_papercuts[7]) :(pc_sel8 ? ( Mp_papercuts[8]) :(Mp_papercuts[7] & Mp_papercuts[8])))) | |(Mp_papercuts[6:0])))));
endmodule