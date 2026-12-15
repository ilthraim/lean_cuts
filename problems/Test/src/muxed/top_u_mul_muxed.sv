
module top_u_mul_muxed (
    input logic[15:0] a,
    input logic[15:0] b,
    output logic[15:0] out,
    input logic reset,
    input logic clk,input logic pc_sel0, pc_sel1, pc_sel2, pc_sel3, pc_sel4, pc_sel5, pc_sel6, pc_sel7,input logic pc_sel_top_u_mul_u_FPMult_0, pc_sel_top_u_mul_u_FPMult_1, pc_sel_top_u_mul_u_FPMult_2, pc_sel_top_u_mul_u_FPMult_3, pc_sel_top_u_mul_u_FPMult_4, pc_sel_top_u_mul_u_FPMult_5, pc_sel_top_u_mul_u_FPMult_6, pc_sel_top_u_mul_u_FPMult_7, pc_sel_top_u_mul_u_FPMult_8, pc_sel_top_u_mul_u_FPMult_9, pc_sel_top_u_mul_u_FPMult_10, pc_sel_top_u_mul_u_FPMult_11, pc_sel_top_u_mul_u_FPMult_12, pc_sel_top_u_mul_u_FPMult_13, pc_sel_top_u_mul_u_FPMult_14, pc_sel_top_u_mul_u_FPMult_15, pc_sel_top_u_mul_u_FPMult_16, pc_sel_top_u_mul_u_FPMult_17, pc_sel_top_u_mul_u_FPMult_18, pc_sel_top_u_mul_u_FPMult_19, pc_sel_top_u_mul_u_FPMult_20, pc_sel_top_u_mul_u_FPMult_21, pc_sel_top_u_mul_u_FPMult_22, pc_sel_top_u_mul_u_FPMult_23, pc_sel_top_u_mul_u_FPMult_24, pc_sel_top_u_mul_u_FPMult_25, pc_sel_top_u_mul_u_FPMult_26, pc_sel_top_u_mul_u_FPMult_PrepModule_0, pc_sel_top_u_mul_u_FPMult_PrepModule_1, pc_sel_top_u_mul_u_FPMult_PrepModule_2, pc_sel_top_u_mul_u_FPMult_PrepModule_3, pc_sel_top_u_mul_u_FPMult_PrepModule_4, pc_sel_top_u_mul_u_FPMult_PrepModule_5, pc_sel_top_u_mul_u_FPMult_PrepModule_6, pc_sel_top_u_mul_u_FPMult_PrepModule_7, pc_sel_top_u_mul_u_FPMult_PrepModule_8, pc_sel_top_u_mul_u_FPMult_PrepModule_9, pc_sel_top_u_mul_u_FPMult_PrepModule_10, pc_sel_top_u_mul_u_FPMult_PrepModule_11, pc_sel_top_u_mul_u_FPMult_PrepModule_12, pc_sel_top_u_mul_u_FPMult_PrepModule_13, pc_sel_top_u_mul_u_FPMult_PrepModule_14, pc_sel_top_u_mul_u_FPMult_PrepModule_15, pc_sel_top_u_mul_u_FPMult_PrepModule_16, pc_sel_top_u_mul_u_FPMult_PrepModule_17, pc_sel_top_u_mul_u_FPMult_PrepModule_18, pc_sel_top_u_mul_u_FPMult_PrepModule_19, pc_sel_top_u_mul_u_FPMult_PrepModule_20, pc_sel_top_u_mul_u_FPMult_PrepModule_21, pc_sel_top_u_mul_u_FPMult_ExecuteModule_0, pc_sel_top_u_mul_u_FPMult_ExecuteModule_1, pc_sel_top_u_mul_u_FPMult_ExecuteModule_2, pc_sel_top_u_mul_u_FPMult_ExecuteModule_3, pc_sel_top_u_mul_u_FPMult_ExecuteModule_4, pc_sel_top_u_mul_u_FPMult_ExecuteModule_5, pc_sel_top_u_mul_u_FPMult_ExecuteModule_6, pc_sel_top_u_mul_u_FPMult_ExecuteModule_7, pc_sel_top_u_mul_u_FPMult_ExecuteModule_8, pc_sel_top_u_mul_u_FPMult_NormalizeModule_0, pc_sel_top_u_mul_u_FPMult_RoundModule_0, pc_sel_top_u_mul_u_FPMult_RoundModule_1, pc_sel_top_u_mul_u_FPMult_RoundModule_2, pc_sel_top_u_mul_u_FPMult_RoundModule_3, pc_sel_top_u_mul_u_FPMult_RoundModule_4, pc_sel_top_u_mul_u_FPMult_RoundModule_5, pc_sel_top_u_mul_u_FPMult_RoundModule_6, pc_sel_top_u_mul_u_FPMult_RoundModule_7, pc_sel_top_u_mul_u_FPMult_RoundModule_8
);
    reg[15:0] a_flopped;
    reg [15:0] a_flopped_papercuts;
    assign a_flopped_papercuts = {(pc_sel4 ? 1'b0 : a_flopped[15]), a_flopped[14:0]};
    reg[15:0] b_flopped;
    reg [15:0] b_flopped_papercuts;
    assign b_flopped_papercuts = {(pc_sel5 ? 1'b0 : b_flopped[15]), b_flopped[14:0]};
    wire logic[15:0] mul_out_temp;
    wire logic [15:0] mul_out_temp_papercuts;
    assign mul_out_temp_papercuts = {(pc_sel6 ? 1'b0 : mul_out_temp[15]), mul_out_temp[14:0]};
    reg[15:0] mul_out_temp_reg;
    reg [15:0] mul_out_temp_reg_papercuts;
    assign mul_out_temp_reg_papercuts = {(pc_sel7 ? 1'b0 : mul_out_temp_reg[15]), mul_out_temp_reg[14:0]};
    always @(posedge clk) begin
        if ((pc_sel1 || (!pc_sel0 && (reset)))) begin
            a_flopped <= 0;
            b_flopped <= 0;
        end
        else begin
            a_flopped <= a;
            b_flopped <= b;
        end
    end
    top_u_mul_u_FPMult_muxed u_FPMult (
        .clk(clk),
        .rst(1'b0),
        .a(a_flopped_papercuts),
        .b(b_flopped_papercuts),
        .result(mul_out_temp),
        .flags(),.pc_sel0(pc_sel_top_u_mul_u_FPMult_0),.pc_sel1(pc_sel_top_u_mul_u_FPMult_1),.pc_sel2(pc_sel_top_u_mul_u_FPMult_2),.pc_sel3(pc_sel_top_u_mul_u_FPMult_3),.pc_sel4(pc_sel_top_u_mul_u_FPMult_4),.pc_sel5(pc_sel_top_u_mul_u_FPMult_5),.pc_sel6(pc_sel_top_u_mul_u_FPMult_6),.pc_sel7(pc_sel_top_u_mul_u_FPMult_7),.pc_sel8(pc_sel_top_u_mul_u_FPMult_8),.pc_sel9(pc_sel_top_u_mul_u_FPMult_9),.pc_sel10(pc_sel_top_u_mul_u_FPMult_10),.pc_sel11(pc_sel_top_u_mul_u_FPMult_11),.pc_sel12(pc_sel_top_u_mul_u_FPMult_12),.pc_sel13(pc_sel_top_u_mul_u_FPMult_13),.pc_sel14(pc_sel_top_u_mul_u_FPMult_14),.pc_sel15(pc_sel_top_u_mul_u_FPMult_15),.pc_sel16(pc_sel_top_u_mul_u_FPMult_16),.pc_sel17(pc_sel_top_u_mul_u_FPMult_17),.pc_sel18(pc_sel_top_u_mul_u_FPMult_18),.pc_sel19(pc_sel_top_u_mul_u_FPMult_19),.pc_sel20(pc_sel_top_u_mul_u_FPMult_20),.pc_sel21(pc_sel_top_u_mul_u_FPMult_21),.pc_sel22(pc_sel_top_u_mul_u_FPMult_22),.pc_sel23(pc_sel_top_u_mul_u_FPMult_23),.pc_sel24(pc_sel_top_u_mul_u_FPMult_24),.pc_sel25(pc_sel_top_u_mul_u_FPMult_25),.pc_sel26(pc_sel_top_u_mul_u_FPMult_26),.pc_sel_top_u_mul_u_FPMult_PrepModule_0(pc_sel_top_u_mul_u_FPMult_PrepModule_0),.pc_sel_top_u_mul_u_FPMult_PrepModule_1(pc_sel_top_u_mul_u_FPMult_PrepModule_1),.pc_sel_top_u_mul_u_FPMult_PrepModule_2(pc_sel_top_u_mul_u_FPMult_PrepModule_2),.pc_sel_top_u_mul_u_FPMult_PrepModule_3(pc_sel_top_u_mul_u_FPMult_PrepModule_3),.pc_sel_top_u_mul_u_FPMult_PrepModule_4(pc_sel_top_u_mul_u_FPMult_PrepModule_4),.pc_sel_top_u_mul_u_FPMult_PrepModule_5(pc_sel_top_u_mul_u_FPMult_PrepModule_5),.pc_sel_top_u_mul_u_FPMult_PrepModule_6(pc_sel_top_u_mul_u_FPMult_PrepModule_6),.pc_sel_top_u_mul_u_FPMult_PrepModule_7(pc_sel_top_u_mul_u_FPMult_PrepModule_7),.pc_sel_top_u_mul_u_FPMult_PrepModule_8(pc_sel_top_u_mul_u_FPMult_PrepModule_8),.pc_sel_top_u_mul_u_FPMult_PrepModule_9(pc_sel_top_u_mul_u_FPMult_PrepModule_9),.pc_sel_top_u_mul_u_FPMult_PrepModule_10(pc_sel_top_u_mul_u_FPMult_PrepModule_10),.pc_sel_top_u_mul_u_FPMult_PrepModule_11(pc_sel_top_u_mul_u_FPMult_PrepModule_11),.pc_sel_top_u_mul_u_FPMult_PrepModule_12(pc_sel_top_u_mul_u_FPMult_PrepModule_12),.pc_sel_top_u_mul_u_FPMult_PrepModule_13(pc_sel_top_u_mul_u_FPMult_PrepModule_13),.pc_sel_top_u_mul_u_FPMult_PrepModule_14(pc_sel_top_u_mul_u_FPMult_PrepModule_14),.pc_sel_top_u_mul_u_FPMult_PrepModule_15(pc_sel_top_u_mul_u_FPMult_PrepModule_15),.pc_sel_top_u_mul_u_FPMult_PrepModule_16(pc_sel_top_u_mul_u_FPMult_PrepModule_16),.pc_sel_top_u_mul_u_FPMult_PrepModule_17(pc_sel_top_u_mul_u_FPMult_PrepModule_17),.pc_sel_top_u_mul_u_FPMult_PrepModule_18(pc_sel_top_u_mul_u_FPMult_PrepModule_18),.pc_sel_top_u_mul_u_FPMult_PrepModule_19(pc_sel_top_u_mul_u_FPMult_PrepModule_19),.pc_sel_top_u_mul_u_FPMult_PrepModule_20(pc_sel_top_u_mul_u_FPMult_PrepModule_20),.pc_sel_top_u_mul_u_FPMult_PrepModule_21(pc_sel_top_u_mul_u_FPMult_PrepModule_21),.pc_sel_top_u_mul_u_FPMult_ExecuteModule_0(pc_sel_top_u_mul_u_FPMult_ExecuteModule_0),.pc_sel_top_u_mul_u_FPMult_ExecuteModule_1(pc_sel_top_u_mul_u_FPMult_ExecuteModule_1),.pc_sel_top_u_mul_u_FPMult_ExecuteModule_2(pc_sel_top_u_mul_u_FPMult_ExecuteModule_2),.pc_sel_top_u_mul_u_FPMult_ExecuteModule_3(pc_sel_top_u_mul_u_FPMult_ExecuteModule_3),.pc_sel_top_u_mul_u_FPMult_ExecuteModule_4(pc_sel_top_u_mul_u_FPMult_ExecuteModule_4),.pc_sel_top_u_mul_u_FPMult_ExecuteModule_5(pc_sel_top_u_mul_u_FPMult_ExecuteModule_5),.pc_sel_top_u_mul_u_FPMult_ExecuteModule_6(pc_sel_top_u_mul_u_FPMult_ExecuteModule_6),.pc_sel_top_u_mul_u_FPMult_ExecuteModule_7(pc_sel_top_u_mul_u_FPMult_ExecuteModule_7),.pc_sel_top_u_mul_u_FPMult_ExecuteModule_8(pc_sel_top_u_mul_u_FPMult_ExecuteModule_8),.pc_sel_top_u_mul_u_FPMult_NormalizeModule_0(pc_sel_top_u_mul_u_FPMult_NormalizeModule_0),.pc_sel_top_u_mul_u_FPMult_RoundModule_0(pc_sel_top_u_mul_u_FPMult_RoundModule_0),.pc_sel_top_u_mul_u_FPMult_RoundModule_1(pc_sel_top_u_mul_u_FPMult_RoundModule_1),.pc_sel_top_u_mul_u_FPMult_RoundModule_2(pc_sel_top_u_mul_u_FPMult_RoundModule_2),.pc_sel_top_u_mul_u_FPMult_RoundModule_3(pc_sel_top_u_mul_u_FPMult_RoundModule_3),.pc_sel_top_u_mul_u_FPMult_RoundModule_4(pc_sel_top_u_mul_u_FPMult_RoundModule_4),.pc_sel_top_u_mul_u_FPMult_RoundModule_5(pc_sel_top_u_mul_u_FPMult_RoundModule_5),.pc_sel_top_u_mul_u_FPMult_RoundModule_6(pc_sel_top_u_mul_u_FPMult_RoundModule_6),.pc_sel_top_u_mul_u_FPMult_RoundModule_7(pc_sel_top_u_mul_u_FPMult_RoundModule_7),.pc_sel_top_u_mul_u_FPMult_RoundModule_8(pc_sel_top_u_mul_u_FPMult_RoundModule_8)
    );
    always @(posedge clk) begin
        if ((pc_sel3 || (!pc_sel2 && (reset)))) begin
            mul_out_temp_reg <= 0;
        end
        else begin
            mul_out_temp_reg <= mul_out_temp_papercuts;
        end
    end
    assign out = mul_out_temp_reg_papercuts;
endmodule