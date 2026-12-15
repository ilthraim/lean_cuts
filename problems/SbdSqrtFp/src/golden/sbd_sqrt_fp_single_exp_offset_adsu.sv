
module sbd_sqrt_fp_single_exp_offset_adsu (
    input logic[7:0] A,
    input logic[7:0] B,
    input logic ADD,
    input logic C_IN,
    output logic C_OUT,
    output logic[7:0] S
);
    wire logic[7:0] Bx;
    wire logic[8:0] tmp;
    assign Bx = (B ^ {8{~(ADD)}});
    assign tmp = ((A + Bx) + C_IN);
    assign S = tmp[7:0];
    assign C_OUT = tmp[8];
endmodule