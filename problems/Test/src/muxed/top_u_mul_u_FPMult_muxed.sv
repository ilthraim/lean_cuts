
module top_u_mul_u_FPMult_muxed (
    input logic clk,
    input logic rst,
    input logic[15:0] a,
    input logic[15:0] b,
    output logic[15:0] result,
    output logic[4:0] flags,input logic pc_sel0, pc_sel1, pc_sel2, pc_sel3, pc_sel4, pc_sel5, pc_sel6, pc_sel7, pc_sel8, pc_sel9, pc_sel10, pc_sel11, pc_sel12, pc_sel13, pc_sel14, pc_sel15, pc_sel16, pc_sel17, pc_sel18, pc_sel19, pc_sel20, pc_sel21, pc_sel22, pc_sel23, pc_sel24, pc_sel25, pc_sel26,input logic pc_sel_top_u_mul_u_FPMult_PrepModule_0, pc_sel_top_u_mul_u_FPMult_PrepModule_1, pc_sel_top_u_mul_u_FPMult_PrepModule_2, pc_sel_top_u_mul_u_FPMult_PrepModule_3, pc_sel_top_u_mul_u_FPMult_PrepModule_4, pc_sel_top_u_mul_u_FPMult_PrepModule_5, pc_sel_top_u_mul_u_FPMult_PrepModule_6, pc_sel_top_u_mul_u_FPMult_PrepModule_7, pc_sel_top_u_mul_u_FPMult_PrepModule_8, pc_sel_top_u_mul_u_FPMult_PrepModule_9, pc_sel_top_u_mul_u_FPMult_PrepModule_10, pc_sel_top_u_mul_u_FPMult_PrepModule_11, pc_sel_top_u_mul_u_FPMult_PrepModule_12, pc_sel_top_u_mul_u_FPMult_PrepModule_13, pc_sel_top_u_mul_u_FPMult_PrepModule_14, pc_sel_top_u_mul_u_FPMult_PrepModule_15, pc_sel_top_u_mul_u_FPMult_PrepModule_16, pc_sel_top_u_mul_u_FPMult_PrepModule_17, pc_sel_top_u_mul_u_FPMult_PrepModule_18, pc_sel_top_u_mul_u_FPMult_PrepModule_19, pc_sel_top_u_mul_u_FPMult_PrepModule_20, pc_sel_top_u_mul_u_FPMult_PrepModule_21, pc_sel_top_u_mul_u_FPMult_ExecuteModule_0, pc_sel_top_u_mul_u_FPMult_ExecuteModule_1, pc_sel_top_u_mul_u_FPMult_ExecuteModule_2, pc_sel_top_u_mul_u_FPMult_ExecuteModule_3, pc_sel_top_u_mul_u_FPMult_ExecuteModule_4, pc_sel_top_u_mul_u_FPMult_ExecuteModule_5, pc_sel_top_u_mul_u_FPMult_ExecuteModule_6, pc_sel_top_u_mul_u_FPMult_ExecuteModule_7, pc_sel_top_u_mul_u_FPMult_ExecuteModule_8, pc_sel_top_u_mul_u_FPMult_NormalizeModule_0, pc_sel_top_u_mul_u_FPMult_RoundModule_0, pc_sel_top_u_mul_u_FPMult_RoundModule_1, pc_sel_top_u_mul_u_FPMult_RoundModule_2, pc_sel_top_u_mul_u_FPMult_RoundModule_3, pc_sel_top_u_mul_u_FPMult_RoundModule_4, pc_sel_top_u_mul_u_FPMult_RoundModule_5, pc_sel_top_u_mul_u_FPMult_RoundModule_6, pc_sel_top_u_mul_u_FPMult_RoundModule_7, pc_sel_top_u_mul_u_FPMult_RoundModule_8
);
    wire logic[15:0] Z_int;
    wire logic [15:0] Z_int_papercuts;
    assign Z_int_papercuts = {(pc_sel2 ? 1'b0 : Z_int[15]), Z_int[14:0]};
    wire logic[4:0] Flags_int;
    wire logic [4:0] Flags_int_papercuts;
    assign Flags_int_papercuts = {(pc_sel3 ? 1'b0 : Flags_int[4]), Flags_int[3:0]};
    wire logic Sa;
    wire logic  Sa_papercuts;
    assign Sa_papercuts = pc_sel20 ? 1'b1 : (pc_sel19 ? 1'b0 : Sa);
    wire logic Sb;
    wire logic  Sb_papercuts;
    assign Sb_papercuts = pc_sel22 ? 1'b1 : (pc_sel21 ? 1'b0 : Sb);
    wire logic Sp;
    wire logic  Sp_papercuts;
    assign Sp_papercuts = pc_sel24 ? 1'b1 : (pc_sel23 ? 1'b0 : Sp);
    wire logic[7:0] Ea;
    wire logic [7:0] Ea_papercuts;
    assign Ea_papercuts = {(pc_sel4 ? 1'b0 : Ea[7]), Ea[6:0]};
    wire logic[7:0] Eb;
    wire logic [7:0] Eb_papercuts;
    assign Eb_papercuts = {(pc_sel5 ? 1'b0 : Eb[7]), Eb[6:0]};
    wire logic[15:0] Mp;
    wire logic [15:0] Mp_papercuts;
    assign Mp_papercuts = {(pc_sel6 ? 1'b0 : Mp[15]), Mp[14:0]};
    wire logic[4:0] InputExc;
    wire logic [4:0] InputExc_papercuts;
    assign InputExc_papercuts = {(pc_sel7 ? 1'b0 : InputExc[4]), InputExc[3:0]};
    wire logic[6:0] NormM;
    wire logic [6:0] NormM_papercuts;
    assign NormM_papercuts = {(pc_sel8 ? 1'b0 : NormM[6]), NormM[5:0]};
    wire logic[8:0] NormE;
    wire logic [8:0] NormE_papercuts;
    assign NormE_papercuts = {(pc_sel9 ? 1'b0 : NormE[8]), NormE[7:0]};
    wire logic[7:0] RoundM;
    wire logic [7:0] RoundM_papercuts;
    assign RoundM_papercuts = {(pc_sel10 ? 1'b0 : RoundM[7]), RoundM[6:0]};
    wire logic[8:0] RoundE;
    wire logic [8:0] RoundE_papercuts;
    assign RoundE_papercuts = {(pc_sel11 ? 1'b0 : RoundE[8]), RoundE[7:0]};
    wire logic[7:0] RoundMP;
    wire logic [7:0] RoundMP_papercuts;
    assign RoundMP_papercuts = {(pc_sel12 ? 1'b0 : RoundMP[7]), RoundMP[6:0]};
    wire logic[8:0] RoundEP;
    wire logic [8:0] RoundEP_papercuts;
    assign RoundEP_papercuts = {(pc_sel13 ? 1'b0 : RoundEP[8]), RoundEP[7:0]};
    wire logic GRS;
    wire logic  GRS_papercuts;
    assign GRS_papercuts = pc_sel26 ? 1'b1 : (pc_sel25 ? 1'b0 : GRS);
    reg[31:0] pipe_0;
    reg [31:0] pipe_0_papercuts;
    assign pipe_0_papercuts = {(pc_sel14 ? 1'b0 : pipe_0[31]), pipe_0[30:0]};
    reg[55:0] pipe_1;
    reg [55:0] pipe_1_papercuts;
    assign pipe_1_papercuts = {(pc_sel15 ? 1'b0 : pipe_1[55]), pipe_1[54:0]};
    reg[22:0] pipe_2;
    reg [22:0] pipe_2_papercuts;
    assign pipe_2_papercuts = {(pc_sel16 ? 1'b0 : pipe_2[22]), pipe_2[21:0]};
    reg[40:0] pipe_3;
    reg [40:0] pipe_3_papercuts;
    assign pipe_3_papercuts = {(pc_sel17 ? 1'b0 : pipe_3[40]), pipe_3[39:0]};
    reg[20:0] pipe_4;
    reg [20:0] pipe_4_papercuts;
    assign pipe_4_papercuts = {(pc_sel18 ? 1'b0 : pipe_4[20]), pipe_4[19:0]};
    assign result = pipe_4_papercuts[20:5];
    assign flags = pipe_4_papercuts[4:0];
    top_u_mul_u_FPMult_PrepModule_muxed PrepModule (
        .clk(clk),
        .rst(rst),
        .a(pipe_0_papercuts[31:16]),
        .b(pipe_0_papercuts[15:0]),
        .Sa(Sa),
        .Sb(Sb),
        .Ea(Ea[7:0]),
        .Eb(Eb[7:0]),
        .Mp(Mp[15:0]),
        .InputExc(InputExc[4:0]),.pc_sel0(pc_sel_top_u_mul_u_FPMult_PrepModule_0),.pc_sel1(pc_sel_top_u_mul_u_FPMult_PrepModule_1),.pc_sel2(pc_sel_top_u_mul_u_FPMult_PrepModule_2),.pc_sel3(pc_sel_top_u_mul_u_FPMult_PrepModule_3),.pc_sel4(pc_sel_top_u_mul_u_FPMult_PrepModule_4),.pc_sel5(pc_sel_top_u_mul_u_FPMult_PrepModule_5),.pc_sel6(pc_sel_top_u_mul_u_FPMult_PrepModule_6),.pc_sel7(pc_sel_top_u_mul_u_FPMult_PrepModule_7),.pc_sel8(pc_sel_top_u_mul_u_FPMult_PrepModule_8),.pc_sel9(pc_sel_top_u_mul_u_FPMult_PrepModule_9),.pc_sel10(pc_sel_top_u_mul_u_FPMult_PrepModule_10),.pc_sel11(pc_sel_top_u_mul_u_FPMult_PrepModule_11),.pc_sel12(pc_sel_top_u_mul_u_FPMult_PrepModule_12),.pc_sel13(pc_sel_top_u_mul_u_FPMult_PrepModule_13),.pc_sel14(pc_sel_top_u_mul_u_FPMult_PrepModule_14),.pc_sel15(pc_sel_top_u_mul_u_FPMult_PrepModule_15),.pc_sel16(pc_sel_top_u_mul_u_FPMult_PrepModule_16),.pc_sel17(pc_sel_top_u_mul_u_FPMult_PrepModule_17),.pc_sel18(pc_sel_top_u_mul_u_FPMult_PrepModule_18),.pc_sel19(pc_sel_top_u_mul_u_FPMult_PrepModule_19),.pc_sel20(pc_sel_top_u_mul_u_FPMult_PrepModule_20),.pc_sel21(pc_sel_top_u_mul_u_FPMult_PrepModule_21)
    );
    top_u_mul_u_FPMult_ExecuteModule_muxed ExecuteModule (
        .a(pipe_1_papercuts[44:38]),
        .b(pipe_1_papercuts[37:21]),
        .MpC(pipe_1_papercuts[20:5]),
        .Ea(pipe_1_papercuts[36:29]),
        .Eb(pipe_1_papercuts[28:21]),
        .Sa(pipe_1_papercuts[38]),
        .Sb(pipe_1_papercuts[37]),
        .Sp(Sp),
        .NormE(NormE[8:0]),
        .NormM(NormM[6:0]),
        .GRS(GRS),.pc_sel0(pc_sel_top_u_mul_u_FPMult_ExecuteModule_0),.pc_sel1(pc_sel_top_u_mul_u_FPMult_ExecuteModule_1),.pc_sel2(pc_sel_top_u_mul_u_FPMult_ExecuteModule_2),.pc_sel3(pc_sel_top_u_mul_u_FPMult_ExecuteModule_3),.pc_sel4(pc_sel_top_u_mul_u_FPMult_ExecuteModule_4),.pc_sel5(pc_sel_top_u_mul_u_FPMult_ExecuteModule_5),.pc_sel6(pc_sel_top_u_mul_u_FPMult_ExecuteModule_6),.pc_sel7(pc_sel_top_u_mul_u_FPMult_ExecuteModule_7),.pc_sel8(pc_sel_top_u_mul_u_FPMult_ExecuteModule_8)
    );
    top_u_mul_u_FPMult_NormalizeModule_muxed NormalizeModule (
        .NormM(pipe_2_papercuts[6:0]),
        .NormE(pipe_2_papercuts[15:7]),
        .RoundE(RoundE[8:0]),
        .RoundEP(RoundEP[8:0]),
        .RoundM(RoundM[7:0]),
        .RoundMP(RoundMP[7:0]),.pc_sel0(pc_sel_top_u_mul_u_FPMult_NormalizeModule_0)
    );
    top_u_mul_u_FPMult_RoundModule_muxed RoundModule (
        .RoundM(pipe_3_papercuts[15:8]),
        .RoundMP(pipe_3_papercuts[7:0]),
        .RoundE(pipe_3_papercuts[33:25]),
        .RoundEP(pipe_3_papercuts[24:16]),
        .Sp(pipe_3_papercuts[34]),
        .GRS(pipe_3_papercuts[35]),
        .InputExc(pipe_3_papercuts[40:36]),
        .Z(Z_int[15:0]),
        .Flags(Flags_int[4:0]),.pc_sel0(pc_sel_top_u_mul_u_FPMult_RoundModule_0),.pc_sel1(pc_sel_top_u_mul_u_FPMult_RoundModule_1),.pc_sel2(pc_sel_top_u_mul_u_FPMult_RoundModule_2),.pc_sel3(pc_sel_top_u_mul_u_FPMult_RoundModule_3),.pc_sel4(pc_sel_top_u_mul_u_FPMult_RoundModule_4),.pc_sel5(pc_sel_top_u_mul_u_FPMult_RoundModule_5),.pc_sel6(pc_sel_top_u_mul_u_FPMult_RoundModule_6),.pc_sel7(pc_sel_top_u_mul_u_FPMult_RoundModule_7),.pc_sel8(pc_sel_top_u_mul_u_FPMult_RoundModule_8)
    );
    always @(posedge clk) begin
        if ((pc_sel1 || (!pc_sel0 && (rst)))) begin
            pipe_0 <= 0;
            pipe_1 <= 0;
            pipe_2 <= 0;
            pipe_3 <= 0;
            pipe_4 <= 0;
        end
        else begin
            pipe_0 <= {a, b};
            pipe_1 <= {pipe_0_papercuts[22:16], pipe_0_papercuts[8:0], Sa_papercuts, Sb_papercuts, Ea_papercuts[7:0], Eb_papercuts[7:0], Mp_papercuts[15:0], InputExc_papercuts[4:0]};
            pipe_2 <= {pipe_1_papercuts[4:0], GRS_papercuts, Sp_papercuts, NormE_papercuts[8:0], NormM_papercuts[6:0]};
            pipe_3 <= {pipe_2_papercuts[22:16], RoundE_papercuts[8:0], RoundEP_papercuts[8:0], RoundM_papercuts[7:0], RoundMP_papercuts[7:0]};
            pipe_4 <= {Z_int_papercuts[15:0], Flags_int_papercuts[4:0]};
        end
    end
endmodule