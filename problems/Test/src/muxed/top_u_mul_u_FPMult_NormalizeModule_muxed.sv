
module top_u_mul_u_FPMult_NormalizeModule_muxed (
    input logic[6:0] NormM,
    input logic[8:0] NormE,
    output logic[8:0] RoundE,
    output logic[8:0] RoundEP,
    output logic[7:0] RoundM,
    output logic[7:0] RoundMP,input logic pc_sel0
);
    wire logic[7:0] bias;
    wire logic [7:0] bias_papercuts;
    assign bias_papercuts = {(pc_sel0 ? 1'b0 : bias[7]), bias[6:0]};
    assign bias = 127;
    assign RoundE = (NormE - bias_papercuts);
    assign RoundEP = ((NormE - bias_papercuts) - 1);
    assign RoundM = NormM;
    assign RoundMP = NormM;
endmodule