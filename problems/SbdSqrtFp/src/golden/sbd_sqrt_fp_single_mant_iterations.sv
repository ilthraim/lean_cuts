
module sbd_sqrt_fp_single_mant_iterations (
    input logic[23:0] MANT_IN,
    input logic CLK,
    input logic VAL_IN,
    output logic[23:0] MANT_OUT,
    output logic VAL_OUT
);
    wire logic init;
    wire logic lsr;
    wire logic enr;
    wire logic enl;
    wire logic en_d;
    wire logic dleft;
    wire logic[1:0] shiftLeft1SerialOut;
    wire logic[47:0] biPOUT;
    wire logic[47:0] adsuOutput;
    wire logic[47:0] shiftLeft2ParallelOut;
    sbd_sqrt_fp_single_mant_iterations_shiftLeft1 shiftLeft1 (
        .SIN(2'b0),
        .PIN(MANT_IN),
        .LOAD(init),
        .RST(1'b0),
        .SHIFT(enl),
        .CLK(CLK),
        .SOUT(shiftLeft1SerialOut),
        .POUT()
    );
    sbd_sqrt_fp_single_mant_iterations_adsu_inst adsu_inst (
        .A(shiftLeft2ParallelOut),
        .B(biPOUT),
        .ADD(shiftLeft2ParallelOut[47]),
        .C_IN(~(shiftLeft2ParallelOut[47])),
        .C_OUT(),
        .S(adsuOutput)
    );
    sbd_sqrt_fp_single_mant_iterations_shiftLeft2 shiftLeft2 (
        .SIN(shiftLeft1SerialOut),
        .PIN(adsuOutput),
        .LOAD(lsr),
        .RST(init),
        .SHIFT(enr),
        .CLK(CLK),
        .SOUT(),
        .POUT(shiftLeft2ParallelOut)
    );
    sbd_sqrt_fp_single_mant_iterations_shiftBI shiftBI (
        .SINLSB({~(shiftLeft2ParallelOut[47]), shiftLeft2ParallelOut[47], 1'b1}),
        .SINMSB(2'b0),
        .PIN(48'h1),
        .LOAD(init),
        .LR(~(dleft)),
        .RST(1'b0),
        .SHIFT(en_d),
        .CLK(CLK),
        .POUT(biPOUT)
    );
    assign MANT_OUT = biPOUT[23:0];
    sbd_sqrt_fp_single_mant_iterations_state_mach state_mach (
        .CLK(CLK),
        .VAL_IN(VAL_IN),
        .INIT(init),
        .LSR(lsr),
        .ENR(enr),
        .ENL(enl),
        .EN_D(en_d),
        .DLEFT(dleft),
        .VAL_OUT(VAL_OUT)
    );
endmodule