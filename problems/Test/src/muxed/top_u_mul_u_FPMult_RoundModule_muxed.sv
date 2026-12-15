
module top_u_mul_u_FPMult_RoundModule_muxed (
    input logic[7:0] RoundM,
    input logic[7:0] RoundMP,
    input logic[8:0] RoundE,
    input logic[8:0] RoundEP,
    input logic Sp,
    input logic GRS,
    input logic[4:0] InputExc,
    output logic[15:0] Z,
    output logic[4:0] Flags,input logic pc_sel0, pc_sel1, pc_sel2, pc_sel3, pc_sel4, pc_sel5, pc_sel6, pc_sel7, pc_sel8
);
    wire logic[8:0] FinalE;
    wire logic [8:0] FinalE_papercuts;
    assign FinalE_papercuts = {(pc_sel6 ? 1'b0 : FinalE[8]), FinalE[7:0]};
    wire logic[7:0] FinalM;
    wire logic [7:0] FinalM_papercuts;
    assign FinalM_papercuts = {(pc_sel7 ? 1'b0 : FinalM[7]), FinalM[6:0]};
    wire logic[7:0] PreShiftM;
    wire logic [7:0] PreShiftM_papercuts;
    assign PreShiftM_papercuts = {(pc_sel8 ? 1'b0 : PreShiftM[7]), PreShiftM[6:0]};
    assign PreShiftM = ((pc_sel1 || (!pc_sel0 && (GRS))) ? RoundMP : RoundM);
    assign FinalM = ((pc_sel3 || (!pc_sel2 && (PreShiftM_papercuts[7]))) ? {1'b0, PreShiftM_papercuts[7:1]} : PreShiftM_papercuts[7:0]);
    assign FinalE = ((pc_sel5 || (!pc_sel4 && (PreShiftM_papercuts[7]))) ? RoundEP : RoundE);
    assign Z = {Sp, FinalE_papercuts[7:0], FinalM_papercuts[6:0]};
    assign Flags = InputExc[4:0];
endmodule