
module sbd_sqrt_fp_single_mant_iterations_muxed (
    input logic[23:0] MANT_IN,
    input logic CLK,
    input logic VAL_IN,
    output logic[23:0] MANT_OUT,
    output logic VAL_OUT,input logic pc_sel0, pc_sel1, pc_sel2, pc_sel3, pc_sel4, pc_sel5, pc_sel6, pc_sel7, pc_sel8, pc_sel9, pc_sel10, pc_sel11, pc_sel12, pc_sel13, pc_sel14, pc_sel15,input logic pc_sel_sbd_sqrt_fp_single_mant_iterations_shiftLeft1_0, pc_sel_sbd_sqrt_fp_single_mant_iterations_shiftLeft1_1, pc_sel_sbd_sqrt_fp_single_mant_iterations_shiftLeft1_2, pc_sel_sbd_sqrt_fp_single_mant_iterations_shiftLeft1_3, pc_sel_sbd_sqrt_fp_single_mant_iterations_shiftLeft1_4, pc_sel_sbd_sqrt_fp_single_mant_iterations_shiftLeft1_5, pc_sel_sbd_sqrt_fp_single_mant_iterations_shiftLeft1_6, pc_sel_sbd_sqrt_fp_single_mant_iterations_shiftLeft1_7, pc_sel_sbd_sqrt_fp_single_mant_iterations_shiftLeft1_8, pc_sel_sbd_sqrt_fp_single_mant_iterations_shiftLeft1_9, pc_sel_sbd_sqrt_fp_single_mant_iterations_adsu_inst_0, pc_sel_sbd_sqrt_fp_single_mant_iterations_adsu_inst_1, pc_sel_sbd_sqrt_fp_single_mant_iterations_adsu_inst_2, pc_sel_sbd_sqrt_fp_single_mant_iterations_adsu_inst_3, pc_sel_sbd_sqrt_fp_single_mant_iterations_shiftLeft2_0, pc_sel_sbd_sqrt_fp_single_mant_iterations_shiftLeft2_1, pc_sel_sbd_sqrt_fp_single_mant_iterations_shiftLeft2_2, pc_sel_sbd_sqrt_fp_single_mant_iterations_shiftLeft2_3, pc_sel_sbd_sqrt_fp_single_mant_iterations_shiftLeft2_4, pc_sel_sbd_sqrt_fp_single_mant_iterations_shiftLeft2_5, pc_sel_sbd_sqrt_fp_single_mant_iterations_shiftLeft2_6, pc_sel_sbd_sqrt_fp_single_mant_iterations_shiftLeft2_7, pc_sel_sbd_sqrt_fp_single_mant_iterations_shiftLeft2_8, pc_sel_sbd_sqrt_fp_single_mant_iterations_shiftLeft2_9, pc_sel_sbd_sqrt_fp_single_mant_iterations_shiftBI_0, pc_sel_sbd_sqrt_fp_single_mant_iterations_shiftBI_1, pc_sel_sbd_sqrt_fp_single_mant_iterations_shiftBI_2, pc_sel_sbd_sqrt_fp_single_mant_iterations_shiftBI_3, pc_sel_sbd_sqrt_fp_single_mant_iterations_shiftBI_4, pc_sel_sbd_sqrt_fp_single_mant_iterations_shiftBI_5, pc_sel_sbd_sqrt_fp_single_mant_iterations_shiftBI_6, pc_sel_sbd_sqrt_fp_single_mant_iterations_shiftBI_7, pc_sel_sbd_sqrt_fp_single_mant_iterations_shiftBI_8, pc_sel_sbd_sqrt_fp_single_mant_iterations_state_mach_0, pc_sel_sbd_sqrt_fp_single_mant_iterations_state_mach_1, pc_sel_sbd_sqrt_fp_single_mant_iterations_state_mach_2, pc_sel_sbd_sqrt_fp_single_mant_iterations_state_mach_3, pc_sel_sbd_sqrt_fp_single_mant_iterations_state_mach_4, pc_sel_sbd_sqrt_fp_single_mant_iterations_state_mach_5, pc_sel_sbd_sqrt_fp_single_mant_iterations_state_mach_6, pc_sel_sbd_sqrt_fp_single_mant_iterations_state_mach_7, pc_sel_sbd_sqrt_fp_single_mant_iterations_state_mach_8, pc_sel_sbd_sqrt_fp_single_mant_iterations_state_mach_9, pc_sel_sbd_sqrt_fp_single_mant_iterations_state_mach_10, pc_sel_sbd_sqrt_fp_single_mant_iterations_state_mach_11, pc_sel_sbd_sqrt_fp_single_mant_iterations_state_mach_12, pc_sel_sbd_sqrt_fp_single_mant_iterations_state_mach_13, pc_sel_sbd_sqrt_fp_single_mant_iterations_state_mach_14, pc_sel_sbd_sqrt_fp_single_mant_iterations_state_mach_15, pc_sel_sbd_sqrt_fp_single_mant_iterations_state_mach_16, pc_sel_sbd_sqrt_fp_single_mant_iterations_state_mach_17, pc_sel_sbd_sqrt_fp_single_mant_iterations_state_mach_18, pc_sel_sbd_sqrt_fp_single_mant_iterations_state_mach_19, pc_sel_sbd_sqrt_fp_single_mant_iterations_state_mach_20, pc_sel_sbd_sqrt_fp_single_mant_iterations_state_mach_21, pc_sel_sbd_sqrt_fp_single_mant_iterations_state_mach_22, pc_sel_sbd_sqrt_fp_single_mant_iterations_state_mach_23, pc_sel_sbd_sqrt_fp_single_mant_iterations_state_mach_24, pc_sel_sbd_sqrt_fp_single_mant_iterations_state_mach_25, pc_sel_sbd_sqrt_fp_single_mant_iterations_state_mach_26, pc_sel_sbd_sqrt_fp_single_mant_iterations_state_mach_27, pc_sel_sbd_sqrt_fp_single_mant_iterations_state_mach_28, pc_sel_sbd_sqrt_fp_single_mant_iterations_state_mach_29, pc_sel_sbd_sqrt_fp_single_mant_iterations_state_mach_30, pc_sel_sbd_sqrt_fp_single_mant_iterations_state_mach_31, pc_sel_sbd_sqrt_fp_single_mant_iterations_state_mach_32, pc_sel_sbd_sqrt_fp_single_mant_iterations_state_mach_33, pc_sel_sbd_sqrt_fp_single_mant_iterations_state_mach_34, pc_sel_sbd_sqrt_fp_single_mant_iterations_state_mach_35, pc_sel_sbd_sqrt_fp_single_mant_iterations_state_mach_36, pc_sel_sbd_sqrt_fp_single_mant_iterations_state_mach_37, pc_sel_sbd_sqrt_fp_single_mant_iterations_state_mach_38, pc_sel_sbd_sqrt_fp_single_mant_iterations_state_mach_39, pc_sel_sbd_sqrt_fp_single_mant_iterations_state_mach_40, pc_sel_sbd_sqrt_fp_single_mant_iterations_state_mach_41, pc_sel_sbd_sqrt_fp_single_mant_iterations_state_mach_42, pc_sel_sbd_sqrt_fp_single_mant_iterations_state_mach_43, pc_sel_sbd_sqrt_fp_single_mant_iterations_state_mach_44, pc_sel_sbd_sqrt_fp_single_mant_iterations_state_mach_45, pc_sel_sbd_sqrt_fp_single_mant_iterations_state_mach_46
);
    wire logic init;
    wire logic  init_papercuts;
    assign init_papercuts = pc_sel5 ? 1'b1 : (pc_sel4 ? 1'b0 : init);
    wire logic lsr;
    wire logic  lsr_papercuts;
    assign lsr_papercuts = pc_sel7 ? 1'b1 : (pc_sel6 ? 1'b0 : lsr);
    wire logic enr;
    wire logic  enr_papercuts;
    assign enr_papercuts = pc_sel9 ? 1'b1 : (pc_sel8 ? 1'b0 : enr);
    wire logic enl;
    wire logic  enl_papercuts;
    assign enl_papercuts = pc_sel11 ? 1'b1 : (pc_sel10 ? 1'b0 : enl);
    wire logic en_d;
    wire logic  en_d_papercuts;
    assign en_d_papercuts = pc_sel13 ? 1'b1 : (pc_sel12 ? 1'b0 : en_d);
    wire logic dleft;
    wire logic  dleft_papercuts;
    assign dleft_papercuts = pc_sel15 ? 1'b1 : (pc_sel14 ? 1'b0 : dleft);
    wire logic[1:0] shiftLeft1SerialOut;
    wire logic [1:0] shiftLeft1SerialOut_papercuts;
    assign shiftLeft1SerialOut_papercuts = {(pc_sel0 ? 1'b0 : shiftLeft1SerialOut[1]), shiftLeft1SerialOut[0]};
    wire logic[47:0] biPOUT;
    wire logic [47:0] biPOUT_papercuts;
    assign biPOUT_papercuts = {(pc_sel1 ? 1'b0 : biPOUT[47]), biPOUT[46:0]};
    wire logic[47:0] adsuOutput;
    wire logic [47:0] adsuOutput_papercuts;
    assign adsuOutput_papercuts = {(pc_sel2 ? 1'b0 : adsuOutput[47]), adsuOutput[46:0]};
    wire logic[47:0] shiftLeft2ParallelOut;
    wire logic [47:0] shiftLeft2ParallelOut_papercuts;
    assign shiftLeft2ParallelOut_papercuts = {(pc_sel3 ? 1'b0 : shiftLeft2ParallelOut[47]), shiftLeft2ParallelOut[46:0]};
    sbd_sqrt_fp_single_mant_iterations_shiftLeft1_muxed shiftLeft1 (
        .SIN(2'b0),
        .PIN(MANT_IN),
        .LOAD(init_papercuts),
        .RST(1'b0),
        .SHIFT(enl_papercuts),
        .CLK(CLK),
        .SOUT(shiftLeft1SerialOut),
        .POUT(),.pc_sel0(pc_sel_sbd_sqrt_fp_single_mant_iterations_shiftLeft1_0),.pc_sel1(pc_sel_sbd_sqrt_fp_single_mant_iterations_shiftLeft1_1),.pc_sel2(pc_sel_sbd_sqrt_fp_single_mant_iterations_shiftLeft1_2),.pc_sel3(pc_sel_sbd_sqrt_fp_single_mant_iterations_shiftLeft1_3),.pc_sel4(pc_sel_sbd_sqrt_fp_single_mant_iterations_shiftLeft1_4),.pc_sel5(pc_sel_sbd_sqrt_fp_single_mant_iterations_shiftLeft1_5),.pc_sel6(pc_sel_sbd_sqrt_fp_single_mant_iterations_shiftLeft1_6),.pc_sel7(pc_sel_sbd_sqrt_fp_single_mant_iterations_shiftLeft1_7),.pc_sel8(pc_sel_sbd_sqrt_fp_single_mant_iterations_shiftLeft1_8),.pc_sel9(pc_sel_sbd_sqrt_fp_single_mant_iterations_shiftLeft1_9)
    );
    sbd_sqrt_fp_single_mant_iterations_adsu_inst_muxed adsu_inst (
        .A(shiftLeft2ParallelOut_papercuts),
        .B(biPOUT_papercuts),
        .ADD(shiftLeft2ParallelOut_papercuts[47]),
        .C_IN(~(shiftLeft2ParallelOut_papercuts[47])),
        .C_OUT(),
        .S(adsuOutput),.pc_sel0(pc_sel_sbd_sqrt_fp_single_mant_iterations_adsu_inst_0),.pc_sel1(pc_sel_sbd_sqrt_fp_single_mant_iterations_adsu_inst_1),.pc_sel2(pc_sel_sbd_sqrt_fp_single_mant_iterations_adsu_inst_2),.pc_sel3(pc_sel_sbd_sqrt_fp_single_mant_iterations_adsu_inst_3)
    );
    sbd_sqrt_fp_single_mant_iterations_shiftLeft2_muxed shiftLeft2 (
        .SIN(shiftLeft1SerialOut_papercuts),
        .PIN(adsuOutput_papercuts),
        .LOAD(lsr_papercuts),
        .RST(init_papercuts),
        .SHIFT(enr_papercuts),
        .CLK(CLK),
        .SOUT(),
        .POUT(shiftLeft2ParallelOut),.pc_sel0(pc_sel_sbd_sqrt_fp_single_mant_iterations_shiftLeft2_0),.pc_sel1(pc_sel_sbd_sqrt_fp_single_mant_iterations_shiftLeft2_1),.pc_sel2(pc_sel_sbd_sqrt_fp_single_mant_iterations_shiftLeft2_2),.pc_sel3(pc_sel_sbd_sqrt_fp_single_mant_iterations_shiftLeft2_3),.pc_sel4(pc_sel_sbd_sqrt_fp_single_mant_iterations_shiftLeft2_4),.pc_sel5(pc_sel_sbd_sqrt_fp_single_mant_iterations_shiftLeft2_5),.pc_sel6(pc_sel_sbd_sqrt_fp_single_mant_iterations_shiftLeft2_6),.pc_sel7(pc_sel_sbd_sqrt_fp_single_mant_iterations_shiftLeft2_7),.pc_sel8(pc_sel_sbd_sqrt_fp_single_mant_iterations_shiftLeft2_8),.pc_sel9(pc_sel_sbd_sqrt_fp_single_mant_iterations_shiftLeft2_9)
    );
    sbd_sqrt_fp_single_mant_iterations_shiftBI_muxed shiftBI (
        .SINLSB({~(shiftLeft2ParallelOut_papercuts[47]), shiftLeft2ParallelOut_papercuts[47], 1'b1}),
        .SINMSB(2'b0),
        .PIN(48'h1),
        .LOAD(init_papercuts),
        .LR(~(dleft_papercuts)),
        .RST(1'b0),
        .SHIFT(en_d_papercuts),
        .CLK(CLK),
        .POUT(biPOUT),.pc_sel0(pc_sel_sbd_sqrt_fp_single_mant_iterations_shiftBI_0),.pc_sel1(pc_sel_sbd_sqrt_fp_single_mant_iterations_shiftBI_1),.pc_sel2(pc_sel_sbd_sqrt_fp_single_mant_iterations_shiftBI_2),.pc_sel3(pc_sel_sbd_sqrt_fp_single_mant_iterations_shiftBI_3),.pc_sel4(pc_sel_sbd_sqrt_fp_single_mant_iterations_shiftBI_4),.pc_sel5(pc_sel_sbd_sqrt_fp_single_mant_iterations_shiftBI_5),.pc_sel6(pc_sel_sbd_sqrt_fp_single_mant_iterations_shiftBI_6),.pc_sel7(pc_sel_sbd_sqrt_fp_single_mant_iterations_shiftBI_7),.pc_sel8(pc_sel_sbd_sqrt_fp_single_mant_iterations_shiftBI_8)
    );
    assign MANT_OUT = biPOUT_papercuts[23:0];
    sbd_sqrt_fp_single_mant_iterations_state_mach_muxed state_mach (
        .CLK(CLK),
        .VAL_IN(VAL_IN),
        .INIT(init),
        .LSR(lsr),
        .ENR(enr),
        .ENL(enl),
        .EN_D(en_d),
        .DLEFT(dleft),
        .VAL_OUT(VAL_OUT),.pc_sel0(pc_sel_sbd_sqrt_fp_single_mant_iterations_state_mach_0),.pc_sel1(pc_sel_sbd_sqrt_fp_single_mant_iterations_state_mach_1),.pc_sel2(pc_sel_sbd_sqrt_fp_single_mant_iterations_state_mach_2),.pc_sel3(pc_sel_sbd_sqrt_fp_single_mant_iterations_state_mach_3),.pc_sel4(pc_sel_sbd_sqrt_fp_single_mant_iterations_state_mach_4),.pc_sel5(pc_sel_sbd_sqrt_fp_single_mant_iterations_state_mach_5),.pc_sel6(pc_sel_sbd_sqrt_fp_single_mant_iterations_state_mach_6),.pc_sel7(pc_sel_sbd_sqrt_fp_single_mant_iterations_state_mach_7),.pc_sel8(pc_sel_sbd_sqrt_fp_single_mant_iterations_state_mach_8),.pc_sel9(pc_sel_sbd_sqrt_fp_single_mant_iterations_state_mach_9),.pc_sel10(pc_sel_sbd_sqrt_fp_single_mant_iterations_state_mach_10),.pc_sel11(pc_sel_sbd_sqrt_fp_single_mant_iterations_state_mach_11),.pc_sel12(pc_sel_sbd_sqrt_fp_single_mant_iterations_state_mach_12),.pc_sel13(pc_sel_sbd_sqrt_fp_single_mant_iterations_state_mach_13),.pc_sel14(pc_sel_sbd_sqrt_fp_single_mant_iterations_state_mach_14),.pc_sel15(pc_sel_sbd_sqrt_fp_single_mant_iterations_state_mach_15),.pc_sel16(pc_sel_sbd_sqrt_fp_single_mant_iterations_state_mach_16),.pc_sel17(pc_sel_sbd_sqrt_fp_single_mant_iterations_state_mach_17),.pc_sel18(pc_sel_sbd_sqrt_fp_single_mant_iterations_state_mach_18),.pc_sel19(pc_sel_sbd_sqrt_fp_single_mant_iterations_state_mach_19),.pc_sel20(pc_sel_sbd_sqrt_fp_single_mant_iterations_state_mach_20),.pc_sel21(pc_sel_sbd_sqrt_fp_single_mant_iterations_state_mach_21),.pc_sel22(pc_sel_sbd_sqrt_fp_single_mant_iterations_state_mach_22),.pc_sel23(pc_sel_sbd_sqrt_fp_single_mant_iterations_state_mach_23),.pc_sel24(pc_sel_sbd_sqrt_fp_single_mant_iterations_state_mach_24),.pc_sel25(pc_sel_sbd_sqrt_fp_single_mant_iterations_state_mach_25),.pc_sel26(pc_sel_sbd_sqrt_fp_single_mant_iterations_state_mach_26),.pc_sel27(pc_sel_sbd_sqrt_fp_single_mant_iterations_state_mach_27),.pc_sel28(pc_sel_sbd_sqrt_fp_single_mant_iterations_state_mach_28),.pc_sel29(pc_sel_sbd_sqrt_fp_single_mant_iterations_state_mach_29),.pc_sel30(pc_sel_sbd_sqrt_fp_single_mant_iterations_state_mach_30),.pc_sel31(pc_sel_sbd_sqrt_fp_single_mant_iterations_state_mach_31),.pc_sel32(pc_sel_sbd_sqrt_fp_single_mant_iterations_state_mach_32),.pc_sel33(pc_sel_sbd_sqrt_fp_single_mant_iterations_state_mach_33),.pc_sel34(pc_sel_sbd_sqrt_fp_single_mant_iterations_state_mach_34),.pc_sel35(pc_sel_sbd_sqrt_fp_single_mant_iterations_state_mach_35),.pc_sel36(pc_sel_sbd_sqrt_fp_single_mant_iterations_state_mach_36),.pc_sel37(pc_sel_sbd_sqrt_fp_single_mant_iterations_state_mach_37),.pc_sel38(pc_sel_sbd_sqrt_fp_single_mant_iterations_state_mach_38),.pc_sel39(pc_sel_sbd_sqrt_fp_single_mant_iterations_state_mach_39),.pc_sel40(pc_sel_sbd_sqrt_fp_single_mant_iterations_state_mach_40),.pc_sel41(pc_sel_sbd_sqrt_fp_single_mant_iterations_state_mach_41),.pc_sel42(pc_sel_sbd_sqrt_fp_single_mant_iterations_state_mach_42),.pc_sel43(pc_sel_sbd_sqrt_fp_single_mant_iterations_state_mach_43),.pc_sel44(pc_sel_sbd_sqrt_fp_single_mant_iterations_state_mach_44),.pc_sel45(pc_sel_sbd_sqrt_fp_single_mant_iterations_state_mach_45),.pc_sel46(pc_sel_sbd_sqrt_fp_single_mant_iterations_state_mach_46)
    );
endmodule