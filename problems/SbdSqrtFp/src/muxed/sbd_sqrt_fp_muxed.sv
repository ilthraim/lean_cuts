module sbd_sqrt_fp_muxed (
    input logic[31:0] D_IN,
    input logic VAL_IN,
    output logic RDY_IN,
    input logic CLK,
    output reg[31:0] D_OUT,
    output reg VAL_OUT,
    input logic RDY_OUT,input logic pc_sel0, pc_sel1, pc_sel2, pc_sel3, pc_sel4, pc_sel5, pc_sel6, pc_sel7, pc_sel8, pc_sel9, pc_sel10, pc_sel11, pc_sel12, pc_sel13, pc_sel14, pc_sel15, pc_sel16, pc_sel17, pc_sel18, pc_sel19, pc_sel20, pc_sel21, pc_sel22, pc_sel23, pc_sel24, pc_sel25, pc_sel26, pc_sel27, pc_sel28, pc_sel29, pc_sel30, pc_sel31, pc_sel32, pc_sel33, pc_sel34, pc_sel35, pc_sel36, pc_sel37, pc_sel38, pc_sel39,input logic pc_sel_sbd_sqrt_fp_single_exp_offset_adsu_0, pc_sel_sbd_sqrt_fp_single_exp_offset_adsu_1, pc_sel_sbd_sqrt_fp_single_exp_offset_adsu_2, pc_sel_sbd_sqrt_fp_single_exp_offset_adsu_3, pc_sel_sbd_sqrt_fp_single_exp_adjust_adsu_0, pc_sel_sbd_sqrt_fp_single_exp_adjust_adsu_1, pc_sel_sbd_sqrt_fp_single_exp_adjust_adsu_2, pc_sel_sbd_sqrt_fp_single_exp_adjust_adsu_3, pc_sel_sbd_sqrt_fp_single_mant_iterations_0, pc_sel_sbd_sqrt_fp_single_mant_iterations_1, pc_sel_sbd_sqrt_fp_single_mant_iterations_2, pc_sel_sbd_sqrt_fp_single_mant_iterations_3, pc_sel_sbd_sqrt_fp_single_mant_iterations_4, pc_sel_sbd_sqrt_fp_single_mant_iterations_5, pc_sel_sbd_sqrt_fp_single_mant_iterations_6, pc_sel_sbd_sqrt_fp_single_mant_iterations_7, pc_sel_sbd_sqrt_fp_single_mant_iterations_8, pc_sel_sbd_sqrt_fp_single_mant_iterations_9, pc_sel_sbd_sqrt_fp_single_mant_iterations_10, pc_sel_sbd_sqrt_fp_single_mant_iterations_11, pc_sel_sbd_sqrt_fp_single_mant_iterations_12, pc_sel_sbd_sqrt_fp_single_mant_iterations_13, pc_sel_sbd_sqrt_fp_single_mant_iterations_14, pc_sel_sbd_sqrt_fp_single_mant_iterations_15, pc_sel_sbd_sqrt_fp_single_mant_iterations_shiftLeft1_0, pc_sel_sbd_sqrt_fp_single_mant_iterations_shiftLeft1_1, pc_sel_sbd_sqrt_fp_single_mant_iterations_shiftLeft1_2, pc_sel_sbd_sqrt_fp_single_mant_iterations_shiftLeft1_3, pc_sel_sbd_sqrt_fp_single_mant_iterations_shiftLeft1_4, pc_sel_sbd_sqrt_fp_single_mant_iterations_shiftLeft1_5, pc_sel_sbd_sqrt_fp_single_mant_iterations_shiftLeft1_6, pc_sel_sbd_sqrt_fp_single_mant_iterations_shiftLeft1_7, pc_sel_sbd_sqrt_fp_single_mant_iterations_shiftLeft1_8, pc_sel_sbd_sqrt_fp_single_mant_iterations_shiftLeft1_9, pc_sel_sbd_sqrt_fp_single_mant_iterations_adsu_inst_0, pc_sel_sbd_sqrt_fp_single_mant_iterations_adsu_inst_1, pc_sel_sbd_sqrt_fp_single_mant_iterations_adsu_inst_2, pc_sel_sbd_sqrt_fp_single_mant_iterations_adsu_inst_3, pc_sel_sbd_sqrt_fp_single_mant_iterations_shiftLeft2_0, pc_sel_sbd_sqrt_fp_single_mant_iterations_shiftLeft2_1, pc_sel_sbd_sqrt_fp_single_mant_iterations_shiftLeft2_2, pc_sel_sbd_sqrt_fp_single_mant_iterations_shiftLeft2_3, pc_sel_sbd_sqrt_fp_single_mant_iterations_shiftLeft2_4, pc_sel_sbd_sqrt_fp_single_mant_iterations_shiftLeft2_5, pc_sel_sbd_sqrt_fp_single_mant_iterations_shiftLeft2_6, pc_sel_sbd_sqrt_fp_single_mant_iterations_shiftLeft2_7, pc_sel_sbd_sqrt_fp_single_mant_iterations_shiftLeft2_8, pc_sel_sbd_sqrt_fp_single_mant_iterations_shiftLeft2_9, pc_sel_sbd_sqrt_fp_single_mant_iterations_shiftBI_0, pc_sel_sbd_sqrt_fp_single_mant_iterations_shiftBI_1, pc_sel_sbd_sqrt_fp_single_mant_iterations_shiftBI_2, pc_sel_sbd_sqrt_fp_single_mant_iterations_shiftBI_3, pc_sel_sbd_sqrt_fp_single_mant_iterations_shiftBI_4, pc_sel_sbd_sqrt_fp_single_mant_iterations_shiftBI_5, pc_sel_sbd_sqrt_fp_single_mant_iterations_shiftBI_6, pc_sel_sbd_sqrt_fp_single_mant_iterations_shiftBI_7, pc_sel_sbd_sqrt_fp_single_mant_iterations_shiftBI_8, pc_sel_sbd_sqrt_fp_single_mant_iterations_state_mach_0, pc_sel_sbd_sqrt_fp_single_mant_iterations_state_mach_1, pc_sel_sbd_sqrt_fp_single_mant_iterations_state_mach_2, pc_sel_sbd_sqrt_fp_single_mant_iterations_state_mach_3, pc_sel_sbd_sqrt_fp_single_mant_iterations_state_mach_4, pc_sel_sbd_sqrt_fp_single_mant_iterations_state_mach_5, pc_sel_sbd_sqrt_fp_single_mant_iterations_state_mach_6, pc_sel_sbd_sqrt_fp_single_mant_iterations_state_mach_7, pc_sel_sbd_sqrt_fp_single_mant_iterations_state_mach_8, pc_sel_sbd_sqrt_fp_single_mant_iterations_state_mach_9, pc_sel_sbd_sqrt_fp_single_mant_iterations_state_mach_10, pc_sel_sbd_sqrt_fp_single_mant_iterations_state_mach_11, pc_sel_sbd_sqrt_fp_single_mant_iterations_state_mach_12, pc_sel_sbd_sqrt_fp_single_mant_iterations_state_mach_13, pc_sel_sbd_sqrt_fp_single_mant_iterations_state_mach_14, pc_sel_sbd_sqrt_fp_single_mant_iterations_state_mach_15, pc_sel_sbd_sqrt_fp_single_mant_iterations_state_mach_16, pc_sel_sbd_sqrt_fp_single_mant_iterations_state_mach_17, pc_sel_sbd_sqrt_fp_single_mant_iterations_state_mach_18, pc_sel_sbd_sqrt_fp_single_mant_iterations_state_mach_19, pc_sel_sbd_sqrt_fp_single_mant_iterations_state_mach_20, pc_sel_sbd_sqrt_fp_single_mant_iterations_state_mach_21, pc_sel_sbd_sqrt_fp_single_mant_iterations_state_mach_22, pc_sel_sbd_sqrt_fp_single_mant_iterations_state_mach_23, pc_sel_sbd_sqrt_fp_single_mant_iterations_state_mach_24, pc_sel_sbd_sqrt_fp_single_mant_iterations_state_mach_25, pc_sel_sbd_sqrt_fp_single_mant_iterations_state_mach_26, pc_sel_sbd_sqrt_fp_single_mant_iterations_state_mach_27, pc_sel_sbd_sqrt_fp_single_mant_iterations_state_mach_28, pc_sel_sbd_sqrt_fp_single_mant_iterations_state_mach_29, pc_sel_sbd_sqrt_fp_single_mant_iterations_state_mach_30, pc_sel_sbd_sqrt_fp_single_mant_iterations_state_mach_31, pc_sel_sbd_sqrt_fp_single_mant_iterations_state_mach_32, pc_sel_sbd_sqrt_fp_single_mant_iterations_state_mach_33, pc_sel_sbd_sqrt_fp_single_mant_iterations_state_mach_34, pc_sel_sbd_sqrt_fp_single_mant_iterations_state_mach_35, pc_sel_sbd_sqrt_fp_single_mant_iterations_state_mach_36, pc_sel_sbd_sqrt_fp_single_mant_iterations_state_mach_37, pc_sel_sbd_sqrt_fp_single_mant_iterations_state_mach_38, pc_sel_sbd_sqrt_fp_single_mant_iterations_state_mach_39, pc_sel_sbd_sqrt_fp_single_mant_iterations_state_mach_40, pc_sel_sbd_sqrt_fp_single_mant_iterations_state_mach_41, pc_sel_sbd_sqrt_fp_single_mant_iterations_state_mach_42, pc_sel_sbd_sqrt_fp_single_mant_iterations_state_mach_43, pc_sel_sbd_sqrt_fp_single_mant_iterations_state_mach_44, pc_sel_sbd_sqrt_fp_single_mant_iterations_state_mach_45, pc_sel_sbd_sqrt_fp_single_mant_iterations_state_mach_46
);
    reg[31:0] raw_data_reg;
    reg [31:0] raw_data_reg_papercuts;
    assign raw_data_reg_papercuts = {(pc_sel14 ? 1'b0 : raw_data_reg[31]), raw_data_reg[30:0]};
    reg beg_in_reg;
    reg  beg_in_reg_papercuts;
    assign beg_in_reg_papercuts = pc_sel29 ? 1'b1 : (pc_sel28 ? 1'b0 : beg_in_reg);
    reg d_rdy_reg;
    reg  d_rdy_reg_papercuts;
    assign d_rdy_reg_papercuts = pc_sel31 ? 1'b1 : (pc_sel30 ? 1'b0 : d_rdy_reg);
    wire logic mant_out;
    wire logic  mant_out_papercuts;
    assign mant_out_papercuts = pc_sel33 ? 1'b1 : (pc_sel32 ? 1'b0 : mant_out);
    reg mant_out_reg;
    reg  mant_out_reg_papercuts;
    assign mant_out_reg_papercuts = pc_sel35 ? 1'b1 : (pc_sel34 ? 1'b0 : mant_out_reg);
    wire logic[31:0] sqrt_final;
    wire logic [31:0] sqrt_final_papercuts;
    assign sqrt_final_papercuts = {(pc_sel15 ? 1'b0 : sqrt_final[31]), sqrt_final[30:0]};
    wire logic[7:0] single_exp_off;
    wire logic [7:0] single_exp_off_papercuts;
    assign single_exp_off_papercuts = {(pc_sel16 ? 1'b0 : single_exp_off[7]), single_exp_off[6:0]};
    wire logic[7:0] single_exp_adj;
    wire logic [7:0] single_exp_adj_papercuts;
    assign single_exp_adj_papercuts = {(pc_sel17 ? 1'b0 : single_exp_adj[7]), single_exp_adj[6:0]};
    wire logic[7:0] single_exp_final;
    wire logic [7:0] single_exp_final_papercuts;
    assign single_exp_final_papercuts = {(pc_sel18 ? 1'b0 : single_exp_final[7]), single_exp_final[6:0]};
    wire logic single_non_zero_exp = ~(!(raw_data_reg_papercuts[30:23]));
    wire logic  single_non_zero_exp_papercuts;
    assign single_non_zero_exp_papercuts = pc_sel37 ? 1'b1 : (pc_sel36 ? 1'b0 : single_non_zero_exp);
    wire logic[23:0] single_mant_final;
    wire logic [23:0] single_mant_final_papercuts;
    assign single_mant_final_papercuts = {(pc_sel19 ? 1'b0 : single_mant_final[23]), single_mant_final[22:0]};
    wire logic[22:0] single_mant_final_imp = single_mant_final_papercuts[22:0];
    wire logic [22:0] single_mant_final_imp_papercuts;
    assign single_mant_final_imp_papercuts = {(pc_sel20 ? 1'b0 : single_mant_final_imp[22]), single_mant_final_imp[21:0]};
    reg[23:0] single_mant_adj;
    sbd_sqrt_fp_single_exp_offset_adsu_muxed single_exp_offset_adsu (
        .A(raw_data_reg_papercuts[30:23]),
        .B(8'd127),
        .ADD(1'b0),
        .C_IN(1'b1),
        .C_OUT(),
        .S(single_exp_off),.pc_sel0(pc_sel_sbd_sqrt_fp_single_exp_offset_adsu_0),.pc_sel1(pc_sel_sbd_sqrt_fp_single_exp_offset_adsu_1),.pc_sel2(pc_sel_sbd_sqrt_fp_single_exp_offset_adsu_2),.pc_sel3(pc_sel_sbd_sqrt_fp_single_exp_offset_adsu_3)
    );
    sbd_sqrt_fp_single_exp_adjust_adsu_muxed single_exp_adjust_adsu (
        .A(8'd127),
        .B({single_exp_off_papercuts[7], single_exp_off_papercuts[7:1]}),
        .ADD(1'b1),
        .C_IN(1'b0),
        .C_OUT(),
        .S(single_exp_adj),.pc_sel0(pc_sel_sbd_sqrt_fp_single_exp_adjust_adsu_0),.pc_sel1(pc_sel_sbd_sqrt_fp_single_exp_adjust_adsu_1),.pc_sel2(pc_sel_sbd_sqrt_fp_single_exp_adjust_adsu_2),.pc_sel3(pc_sel_sbd_sqrt_fp_single_exp_adjust_adsu_3)
    );
    assign single_exp_final = ((pc_sel22 ? (single_exp_adj_papercuts) :(pc_sel23 ? ( {8{single_non_zero_exp_papercuts}}) :(single_exp_adj_papercuts & {8{single_non_zero_exp_papercuts}}))));
    always @(raw_data_reg_papercuts or single_non_zero_exp_papercuts) begin
        if ((pc_sel1 || (!pc_sel0 && (raw_data_reg_papercuts[23])))) begin
            single_mant_adj = {1'b0, single_non_zero_exp_papercuts, raw_data_reg_papercuts[22:1]};
        end
        else begin
            single_mant_adj = {single_non_zero_exp_papercuts, raw_data_reg_papercuts[22:0]};
        end
    end
    sbd_sqrt_fp_single_mant_iterations_muxed single_mant_iterations (
        .MANT_IN(single_mant_adj),
        .CLK(CLK),
        .VAL_IN(beg_in_reg_papercuts),
        .MANT_OUT(single_mant_final),
        .VAL_OUT(mant_out),.pc_sel0(pc_sel_sbd_sqrt_fp_single_mant_iterations_0),.pc_sel1(pc_sel_sbd_sqrt_fp_single_mant_iterations_1),.pc_sel2(pc_sel_sbd_sqrt_fp_single_mant_iterations_2),.pc_sel3(pc_sel_sbd_sqrt_fp_single_mant_iterations_3),.pc_sel4(pc_sel_sbd_sqrt_fp_single_mant_iterations_4),.pc_sel5(pc_sel_sbd_sqrt_fp_single_mant_iterations_5),.pc_sel6(pc_sel_sbd_sqrt_fp_single_mant_iterations_6),.pc_sel7(pc_sel_sbd_sqrt_fp_single_mant_iterations_7),.pc_sel8(pc_sel_sbd_sqrt_fp_single_mant_iterations_8),.pc_sel9(pc_sel_sbd_sqrt_fp_single_mant_iterations_9),.pc_sel10(pc_sel_sbd_sqrt_fp_single_mant_iterations_10),.pc_sel11(pc_sel_sbd_sqrt_fp_single_mant_iterations_11),.pc_sel12(pc_sel_sbd_sqrt_fp_single_mant_iterations_12),.pc_sel13(pc_sel_sbd_sqrt_fp_single_mant_iterations_13),.pc_sel14(pc_sel_sbd_sqrt_fp_single_mant_iterations_14),.pc_sel15(pc_sel_sbd_sqrt_fp_single_mant_iterations_15),.pc_sel_sbd_sqrt_fp_single_mant_iterations_shiftLeft1_0(pc_sel_sbd_sqrt_fp_single_mant_iterations_shiftLeft1_0),.pc_sel_sbd_sqrt_fp_single_mant_iterations_shiftLeft1_1(pc_sel_sbd_sqrt_fp_single_mant_iterations_shiftLeft1_1),.pc_sel_sbd_sqrt_fp_single_mant_iterations_shiftLeft1_2(pc_sel_sbd_sqrt_fp_single_mant_iterations_shiftLeft1_2),.pc_sel_sbd_sqrt_fp_single_mant_iterations_shiftLeft1_3(pc_sel_sbd_sqrt_fp_single_mant_iterations_shiftLeft1_3),.pc_sel_sbd_sqrt_fp_single_mant_iterations_shiftLeft1_4(pc_sel_sbd_sqrt_fp_single_mant_iterations_shiftLeft1_4),.pc_sel_sbd_sqrt_fp_single_mant_iterations_shiftLeft1_5(pc_sel_sbd_sqrt_fp_single_mant_iterations_shiftLeft1_5),.pc_sel_sbd_sqrt_fp_single_mant_iterations_shiftLeft1_6(pc_sel_sbd_sqrt_fp_single_mant_iterations_shiftLeft1_6),.pc_sel_sbd_sqrt_fp_single_mant_iterations_shiftLeft1_7(pc_sel_sbd_sqrt_fp_single_mant_iterations_shiftLeft1_7),.pc_sel_sbd_sqrt_fp_single_mant_iterations_shiftLeft1_8(pc_sel_sbd_sqrt_fp_single_mant_iterations_shiftLeft1_8),.pc_sel_sbd_sqrt_fp_single_mant_iterations_shiftLeft1_9(pc_sel_sbd_sqrt_fp_single_mant_iterations_shiftLeft1_9),.pc_sel_sbd_sqrt_fp_single_mant_iterations_adsu_inst_0(pc_sel_sbd_sqrt_fp_single_mant_iterations_adsu_inst_0),.pc_sel_sbd_sqrt_fp_single_mant_iterations_adsu_inst_1(pc_sel_sbd_sqrt_fp_single_mant_iterations_adsu_inst_1),.pc_sel_sbd_sqrt_fp_single_mant_iterations_adsu_inst_2(pc_sel_sbd_sqrt_fp_single_mant_iterations_adsu_inst_2),.pc_sel_sbd_sqrt_fp_single_mant_iterations_adsu_inst_3(pc_sel_sbd_sqrt_fp_single_mant_iterations_adsu_inst_3),.pc_sel_sbd_sqrt_fp_single_mant_iterations_shiftLeft2_0(pc_sel_sbd_sqrt_fp_single_mant_iterations_shiftLeft2_0),.pc_sel_sbd_sqrt_fp_single_mant_iterations_shiftLeft2_1(pc_sel_sbd_sqrt_fp_single_mant_iterations_shiftLeft2_1),.pc_sel_sbd_sqrt_fp_single_mant_iterations_shiftLeft2_2(pc_sel_sbd_sqrt_fp_single_mant_iterations_shiftLeft2_2),.pc_sel_sbd_sqrt_fp_single_mant_iterations_shiftLeft2_3(pc_sel_sbd_sqrt_fp_single_mant_iterations_shiftLeft2_3),.pc_sel_sbd_sqrt_fp_single_mant_iterations_shiftLeft2_4(pc_sel_sbd_sqrt_fp_single_mant_iterations_shiftLeft2_4),.pc_sel_sbd_sqrt_fp_single_mant_iterations_shiftLeft2_5(pc_sel_sbd_sqrt_fp_single_mant_iterations_shiftLeft2_5),.pc_sel_sbd_sqrt_fp_single_mant_iterations_shiftLeft2_6(pc_sel_sbd_sqrt_fp_single_mant_iterations_shiftLeft2_6),.pc_sel_sbd_sqrt_fp_single_mant_iterations_shiftLeft2_7(pc_sel_sbd_sqrt_fp_single_mant_iterations_shiftLeft2_7),.pc_sel_sbd_sqrt_fp_single_mant_iterations_shiftLeft2_8(pc_sel_sbd_sqrt_fp_single_mant_iterations_shiftLeft2_8),.pc_sel_sbd_sqrt_fp_single_mant_iterations_shiftLeft2_9(pc_sel_sbd_sqrt_fp_single_mant_iterations_shiftLeft2_9),.pc_sel_sbd_sqrt_fp_single_mant_iterations_shiftBI_0(pc_sel_sbd_sqrt_fp_single_mant_iterations_shiftBI_0),.pc_sel_sbd_sqrt_fp_single_mant_iterations_shiftBI_1(pc_sel_sbd_sqrt_fp_single_mant_iterations_shiftBI_1),.pc_sel_sbd_sqrt_fp_single_mant_iterations_shiftBI_2(pc_sel_sbd_sqrt_fp_single_mant_iterations_shiftBI_2),.pc_sel_sbd_sqrt_fp_single_mant_iterations_shiftBI_3(pc_sel_sbd_sqrt_fp_single_mant_iterations_shiftBI_3),.pc_sel_sbd_sqrt_fp_single_mant_iterations_shiftBI_4(pc_sel_sbd_sqrt_fp_single_mant_iterations_shiftBI_4),.pc_sel_sbd_sqrt_fp_single_mant_iterations_shiftBI_5(pc_sel_sbd_sqrt_fp_single_mant_iterations_shiftBI_5),.pc_sel_sbd_sqrt_fp_single_mant_iterations_shiftBI_6(pc_sel_sbd_sqrt_fp_single_mant_iterations_shiftBI_6),.pc_sel_sbd_sqrt_fp_single_mant_iterations_shiftBI_7(pc_sel_sbd_sqrt_fp_single_mant_iterations_shiftBI_7),.pc_sel_sbd_sqrt_fp_single_mant_iterations_shiftBI_8(pc_sel_sbd_sqrt_fp_single_mant_iterations_shiftBI_8),.pc_sel_sbd_sqrt_fp_single_mant_iterations_state_mach_0(pc_sel_sbd_sqrt_fp_single_mant_iterations_state_mach_0),.pc_sel_sbd_sqrt_fp_single_mant_iterations_state_mach_1(pc_sel_sbd_sqrt_fp_single_mant_iterations_state_mach_1),.pc_sel_sbd_sqrt_fp_single_mant_iterations_state_mach_2(pc_sel_sbd_sqrt_fp_single_mant_iterations_state_mach_2),.pc_sel_sbd_sqrt_fp_single_mant_iterations_state_mach_3(pc_sel_sbd_sqrt_fp_single_mant_iterations_state_mach_3),.pc_sel_sbd_sqrt_fp_single_mant_iterations_state_mach_4(pc_sel_sbd_sqrt_fp_single_mant_iterations_state_mach_4),.pc_sel_sbd_sqrt_fp_single_mant_iterations_state_mach_5(pc_sel_sbd_sqrt_fp_single_mant_iterations_state_mach_5),.pc_sel_sbd_sqrt_fp_single_mant_iterations_state_mach_6(pc_sel_sbd_sqrt_fp_single_mant_iterations_state_mach_6),.pc_sel_sbd_sqrt_fp_single_mant_iterations_state_mach_7(pc_sel_sbd_sqrt_fp_single_mant_iterations_state_mach_7),.pc_sel_sbd_sqrt_fp_single_mant_iterations_state_mach_8(pc_sel_sbd_sqrt_fp_single_mant_iterations_state_mach_8),.pc_sel_sbd_sqrt_fp_single_mant_iterations_state_mach_9(pc_sel_sbd_sqrt_fp_single_mant_iterations_state_mach_9),.pc_sel_sbd_sqrt_fp_single_mant_iterations_state_mach_10(pc_sel_sbd_sqrt_fp_single_mant_iterations_state_mach_10),.pc_sel_sbd_sqrt_fp_single_mant_iterations_state_mach_11(pc_sel_sbd_sqrt_fp_single_mant_iterations_state_mach_11),.pc_sel_sbd_sqrt_fp_single_mant_iterations_state_mach_12(pc_sel_sbd_sqrt_fp_single_mant_iterations_state_mach_12),.pc_sel_sbd_sqrt_fp_single_mant_iterations_state_mach_13(pc_sel_sbd_sqrt_fp_single_mant_iterations_state_mach_13),.pc_sel_sbd_sqrt_fp_single_mant_iterations_state_mach_14(pc_sel_sbd_sqrt_fp_single_mant_iterations_state_mach_14),.pc_sel_sbd_sqrt_fp_single_mant_iterations_state_mach_15(pc_sel_sbd_sqrt_fp_single_mant_iterations_state_mach_15),.pc_sel_sbd_sqrt_fp_single_mant_iterations_state_mach_16(pc_sel_sbd_sqrt_fp_single_mant_iterations_state_mach_16),.pc_sel_sbd_sqrt_fp_single_mant_iterations_state_mach_17(pc_sel_sbd_sqrt_fp_single_mant_iterations_state_mach_17),.pc_sel_sbd_sqrt_fp_single_mant_iterations_state_mach_18(pc_sel_sbd_sqrt_fp_single_mant_iterations_state_mach_18),.pc_sel_sbd_sqrt_fp_single_mant_iterations_state_mach_19(pc_sel_sbd_sqrt_fp_single_mant_iterations_state_mach_19),.pc_sel_sbd_sqrt_fp_single_mant_iterations_state_mach_20(pc_sel_sbd_sqrt_fp_single_mant_iterations_state_mach_20),.pc_sel_sbd_sqrt_fp_single_mant_iterations_state_mach_21(pc_sel_sbd_sqrt_fp_single_mant_iterations_state_mach_21),.pc_sel_sbd_sqrt_fp_single_mant_iterations_state_mach_22(pc_sel_sbd_sqrt_fp_single_mant_iterations_state_mach_22),.pc_sel_sbd_sqrt_fp_single_mant_iterations_state_mach_23(pc_sel_sbd_sqrt_fp_single_mant_iterations_state_mach_23),.pc_sel_sbd_sqrt_fp_single_mant_iterations_state_mach_24(pc_sel_sbd_sqrt_fp_single_mant_iterations_state_mach_24),.pc_sel_sbd_sqrt_fp_single_mant_iterations_state_mach_25(pc_sel_sbd_sqrt_fp_single_mant_iterations_state_mach_25),.pc_sel_sbd_sqrt_fp_single_mant_iterations_state_mach_26(pc_sel_sbd_sqrt_fp_single_mant_iterations_state_mach_26),.pc_sel_sbd_sqrt_fp_single_mant_iterations_state_mach_27(pc_sel_sbd_sqrt_fp_single_mant_iterations_state_mach_27),.pc_sel_sbd_sqrt_fp_single_mant_iterations_state_mach_28(pc_sel_sbd_sqrt_fp_single_mant_iterations_state_mach_28),.pc_sel_sbd_sqrt_fp_single_mant_iterations_state_mach_29(pc_sel_sbd_sqrt_fp_single_mant_iterations_state_mach_29),.pc_sel_sbd_sqrt_fp_single_mant_iterations_state_mach_30(pc_sel_sbd_sqrt_fp_single_mant_iterations_state_mach_30),.pc_sel_sbd_sqrt_fp_single_mant_iterations_state_mach_31(pc_sel_sbd_sqrt_fp_single_mant_iterations_state_mach_31),.pc_sel_sbd_sqrt_fp_single_mant_iterations_state_mach_32(pc_sel_sbd_sqrt_fp_single_mant_iterations_state_mach_32),.pc_sel_sbd_sqrt_fp_single_mant_iterations_state_mach_33(pc_sel_sbd_sqrt_fp_single_mant_iterations_state_mach_33),.pc_sel_sbd_sqrt_fp_single_mant_iterations_state_mach_34(pc_sel_sbd_sqrt_fp_single_mant_iterations_state_mach_34),.pc_sel_sbd_sqrt_fp_single_mant_iterations_state_mach_35(pc_sel_sbd_sqrt_fp_single_mant_iterations_state_mach_35),.pc_sel_sbd_sqrt_fp_single_mant_iterations_state_mach_36(pc_sel_sbd_sqrt_fp_single_mant_iterations_state_mach_36),.pc_sel_sbd_sqrt_fp_single_mant_iterations_state_mach_37(pc_sel_sbd_sqrt_fp_single_mant_iterations_state_mach_37),.pc_sel_sbd_sqrt_fp_single_mant_iterations_state_mach_38(pc_sel_sbd_sqrt_fp_single_mant_iterations_state_mach_38),.pc_sel_sbd_sqrt_fp_single_mant_iterations_state_mach_39(pc_sel_sbd_sqrt_fp_single_mant_iterations_state_mach_39),.pc_sel_sbd_sqrt_fp_single_mant_iterations_state_mach_40(pc_sel_sbd_sqrt_fp_single_mant_iterations_state_mach_40),.pc_sel_sbd_sqrt_fp_single_mant_iterations_state_mach_41(pc_sel_sbd_sqrt_fp_single_mant_iterations_state_mach_41),.pc_sel_sbd_sqrt_fp_single_mant_iterations_state_mach_42(pc_sel_sbd_sqrt_fp_single_mant_iterations_state_mach_42),.pc_sel_sbd_sqrt_fp_single_mant_iterations_state_mach_43(pc_sel_sbd_sqrt_fp_single_mant_iterations_state_mach_43),.pc_sel_sbd_sqrt_fp_single_mant_iterations_state_mach_44(pc_sel_sbd_sqrt_fp_single_mant_iterations_state_mach_44),.pc_sel_sbd_sqrt_fp_single_mant_iterations_state_mach_45(pc_sel_sbd_sqrt_fp_single_mant_iterations_state_mach_45),.pc_sel_sbd_sqrt_fp_single_mant_iterations_state_mach_46(pc_sel_sbd_sqrt_fp_single_mant_iterations_state_mach_46)
    );
    assign sqrt_final = {raw_data_reg_papercuts[31], single_exp_final_papercuts, single_mant_final_imp_papercuts};
    assign RDY_IN = ~(d_rdy_reg_papercuts);
    wire logic beg_in = ((pc_sel24 ? (VAL_IN) :(pc_sel25 ? ( RDY_IN) :(VAL_IN & RDY_IN))));
    wire logic  beg_in_papercuts;
    assign beg_in_papercuts = pc_sel39 ? 1'b1 : (pc_sel38 ? 1'b0 : beg_in);
    initial begin
        D_OUT <= 0;
        VAL_OUT <= 0;
        raw_data_reg <= 0;
        beg_in_reg <= 0;
        d_rdy_reg <= 0;
        mant_out_reg <= 0;
    end
    always @(posedge CLK) begin
        if ((pc_sel3 || (!pc_sel2 && (beg_in_papercuts)))) begin
            raw_data_reg <= D_IN;
        end
        beg_in_reg <= beg_in_papercuts;
        if ((pc_sel5 || (!pc_sel4 && (mant_out_papercuts)))) begin
            d_rdy_reg <= 0;
        end
        else if ((pc_sel7 || (!pc_sel6 && (beg_in_papercuts)))) begin
            d_rdy_reg <= 1;
        end
        if ((pc_sel9 || (!pc_sel8 && (mant_out_reg_papercuts)))) begin
            D_OUT <= sqrt_final_papercuts;
        end
        if ((pc_sel11 || (!pc_sel10 && (((pc_sel26 ? (VAL_OUT) :(pc_sel27 ? ( RDY_OUT) :(VAL_OUT && RDY_OUT)))))))) begin
            VAL_OUT <= 0;
        end
        else if ((pc_sel13 || (!pc_sel12 && (mant_out_reg_papercuts)))) begin
            VAL_OUT <= 1;
        end
        mant_out_reg <= mant_out_papercuts;
    end
endmodule