
module sbd_sqrt_fp_single_mant_iterations_adsu_inst (
    input logic[47:0] A,
    input logic[47:0] B,
    input logic ADD,
    input logic C_IN,
    output logic C_OUT,
    output logic[47:0] S
);
    wire logic[47:0] Bx;
    wire logic[48:0] tmp;
    assign Bx = (B ^ {48{~(ADD)}});
    assign tmp = ((A + Bx) + C_IN);
    assign S = tmp[47:0];
    assign C_OUT = tmp[48];
endmodule