
module top_u_dp_muxed (
    input logic clk,
    input logic i_reset,
    input logic[15:0] i_features_0,
    input logic[7:0] i_weights_0,
    input logic[15:0] i_features_1,
    input logic[7:0] i_weights_1,
    input logic[15:0] i_features_2,
    input logic[7:0] i_weights_2,
    input logic[15:0] i_features_3,
    input logic[7:0] i_weights_3,
    output logic[23:0] o_result,input logic pc_sel0, pc_sel1, pc_sel2, pc_sel3, pc_sel4, pc_sel5, pc_sel6, pc_sel7, pc_sel8, pc_sel9, pc_sel10, pc_sel11, pc_sel12, pc_sel13, pc_sel14, pc_sel15, pc_sel16, pc_sel17, pc_sel18, pc_sel19, pc_sel20, pc_sel21,input logic pc_sel_top_u_dp_dsp_block_16_8_false_inst_0_0, pc_sel_top_u_dp_dsp_block_16_8_false_inst_0_1, pc_sel_top_u_dp_dsp_block_16_8_false_inst_0_2, pc_sel_top_u_dp_dsp_block_16_8_false_inst_0_3, pc_sel_top_u_dp_dsp_block_16_8_false_inst_0_4, pc_sel_top_u_dp_dsp_block_16_8_false_inst_0_5, pc_sel_top_u_dp_dsp_block_16_8_false_inst_0_6, pc_sel_top_u_dp_dsp_block_16_8_true_inst_2_0, pc_sel_top_u_dp_dsp_block_16_8_true_inst_2_1, pc_sel_top_u_dp_dsp_block_16_8_true_inst_2_2, pc_sel_top_u_dp_dsp_block_16_8_true_inst_2_3, pc_sel_top_u_dp_dsp_block_16_8_true_inst_2_4, pc_sel_top_u_dp_dsp_block_16_8_true_inst_2_5, pc_sel_top_u_dp_dsp_block_16_8_true_inst_2_6
);
    wire logic[63:0] chains_0;
    wire logic [63:0] chains_0_papercuts;
    assign chains_0_papercuts = {(pc_sel2 ? 1'b0 : chains_0[63]), chains_0[62:0]};
    wire logic[63:0] chains_1;
    wire logic [63:0] chains_1_papercuts;
    assign chains_1_papercuts = {(pc_sel3 ? 1'b0 : chains_1[63]), chains_1[62:0]};
    wire logic[23:0] res;
    wire logic [23:0] res_papercuts;
    assign res_papercuts = {(pc_sel4 ? 1'b0 : res[23]), res[22:0]};
    reg[15:0] f_pipeline_0_0;
    reg [15:0] f_pipeline_0_0_papercuts;
    assign f_pipeline_0_0_papercuts = {(pc_sel5 ? 1'b0 : f_pipeline_0_0[15]), f_pipeline_0_0[14:0]};
    reg[7:0] w_pipeline_0_0;
    reg [7:0] w_pipeline_0_0_papercuts;
    assign w_pipeline_0_0_papercuts = {(pc_sel6 ? 1'b0 : w_pipeline_0_0[7]), w_pipeline_0_0[6:0]};
    reg[15:0] f_pipeline_1_0;
    reg [15:0] f_pipeline_1_0_papercuts;
    assign f_pipeline_1_0_papercuts = {(pc_sel7 ? 1'b0 : f_pipeline_1_0[15]), f_pipeline_1_0[14:0]};
    reg[7:0] w_pipeline_1_0;
    reg [7:0] w_pipeline_1_0_papercuts;
    assign w_pipeline_1_0_papercuts = {(pc_sel8 ? 1'b0 : w_pipeline_1_0[7]), w_pipeline_1_0[6:0]};
    reg[15:0] f_pipeline_2_0;
    reg [15:0] f_pipeline_2_0_papercuts;
    assign f_pipeline_2_0_papercuts = {(pc_sel9 ? 1'b0 : f_pipeline_2_0[15]), f_pipeline_2_0[14:0]};
    reg[7:0] w_pipeline_2_0;
    reg [7:0] w_pipeline_2_0_papercuts;
    assign w_pipeline_2_0_papercuts = {(pc_sel10 ? 1'b0 : w_pipeline_2_0[7]), w_pipeline_2_0[6:0]};
    reg[15:0] f_pipeline_2_1;
    reg [15:0] f_pipeline_2_1_papercuts;
    assign f_pipeline_2_1_papercuts = {(pc_sel11 ? 1'b0 : f_pipeline_2_1[15]), f_pipeline_2_1[14:0]};
    reg[7:0] w_pipeline_2_1;
    reg [7:0] w_pipeline_2_1_papercuts;
    assign w_pipeline_2_1_papercuts = {(pc_sel12 ? 1'b0 : w_pipeline_2_1[7]), w_pipeline_2_1[6:0]};
    reg[15:0] f_pipeline_3_0;
    reg [15:0] f_pipeline_3_0_papercuts;
    assign f_pipeline_3_0_papercuts = {(pc_sel13 ? 1'b0 : f_pipeline_3_0[15]), f_pipeline_3_0[14:0]};
    reg[7:0] w_pipeline_3_0;
    reg [7:0] w_pipeline_3_0_papercuts;
    assign w_pipeline_3_0_papercuts = {(pc_sel14 ? 1'b0 : w_pipeline_3_0[7]), w_pipeline_3_0[6:0]};
    reg[15:0] f_pipeline_3_1;
    reg [15:0] f_pipeline_3_1_papercuts;
    assign f_pipeline_3_1_papercuts = {(pc_sel15 ? 1'b0 : f_pipeline_3_1[15]), f_pipeline_3_1[14:0]};
    reg[7:0] w_pipeline_3_1;
    reg [7:0] w_pipeline_3_1_papercuts;
    assign w_pipeline_3_1_papercuts = {(pc_sel16 ? 1'b0 : w_pipeline_3_1[7]), w_pipeline_3_1[6:0]};
    reg r_pipeline_0;
    reg  r_pipeline_0_papercuts;
    assign r_pipeline_0_papercuts = pc_sel19 ? 1'b1 : (pc_sel18 ? 1'b0 : r_pipeline_0);
    reg r_pipeline_1;
    reg  r_pipeline_1_papercuts;
    assign r_pipeline_1_papercuts = pc_sel21 ? 1'b1 : (pc_sel20 ? 1'b0 : r_pipeline_1);
    always @(posedge clk) begin
        r_pipeline_0 <= i_reset;
        if ((pc_sel1 || (!pc_sel0 && ((i_reset == 1'b1))))) begin
            f_pipeline_0_0 <= 0;
            w_pipeline_0_0 <= 0;
            f_pipeline_1_0 <= 0;
            w_pipeline_1_0 <= 0;
            f_pipeline_2_0 <= 0;
            w_pipeline_2_0 <= 0;
            f_pipeline_3_0 <= 0;
            w_pipeline_3_0 <= 0;
            f_pipeline_2_1 <= 0;
            w_pipeline_2_1 <= 0;
            f_pipeline_3_1 <= 0;
            w_pipeline_3_1 <= 0;
            r_pipeline_1 <= 1'b1;
        end
        else begin
            f_pipeline_0_0 <= i_features_0;
            w_pipeline_0_0 <= i_weights_0;
            f_pipeline_1_0 <= i_features_1;
            w_pipeline_1_0 <= i_weights_1;
            f_pipeline_2_0 <= i_features_2;
            w_pipeline_2_0 <= i_weights_2;
            f_pipeline_3_0 <= i_features_3;
            w_pipeline_3_0 <= i_weights_3;
            r_pipeline_1 <= r_pipeline_0_papercuts;
            f_pipeline_2_1 <= f_pipeline_2_0_papercuts;
            w_pipeline_2_1 <= w_pipeline_2_0_papercuts;
            f_pipeline_3_1 <= f_pipeline_3_0_papercuts;
            w_pipeline_3_1 <= w_pipeline_3_0_papercuts;
        end
    end
    wire logic[23:0] dummy_res_0;
    wire logic [23:0] dummy_res_0_papercuts;
    assign dummy_res_0_papercuts = {(pc_sel17 ? 1'b0 : dummy_res_0[23]), dummy_res_0[22:0]};
    top_u_dp_dsp_block_16_8_false_inst_0_muxed dsp_block_16_8_false_inst_0 (
        .clk(clk),
        .ena(1'b1),
        .aclr(1'b0),
        .ax(f_pipeline_0_0_papercuts),
        .ay(w_pipeline_0_0_papercuts),
        .bx(f_pipeline_1_0_papercuts),
        .by(w_pipeline_1_0_papercuts),
        .chainin(64'h0),
        .chainout(chains_0),
        .resulta(dummy_res_0),.pc_sel0(pc_sel_top_u_dp_dsp_block_16_8_false_inst_0_0),.pc_sel1(pc_sel_top_u_dp_dsp_block_16_8_false_inst_0_1),.pc_sel2(pc_sel_top_u_dp_dsp_block_16_8_false_inst_0_2),.pc_sel3(pc_sel_top_u_dp_dsp_block_16_8_false_inst_0_3),.pc_sel4(pc_sel_top_u_dp_dsp_block_16_8_false_inst_0_4),.pc_sel5(pc_sel_top_u_dp_dsp_block_16_8_false_inst_0_5),.pc_sel6(pc_sel_top_u_dp_dsp_block_16_8_false_inst_0_6)
    );
    top_u_dp_dsp_block_16_8_true_inst_2_muxed dsp_block_16_8_true_inst_2 (
        .clk(clk),
        .ena(1'b1),
        .aclr(r_pipeline_1_papercuts),
        .ax(f_pipeline_2_1_papercuts),
        .ay(w_pipeline_2_1_papercuts),
        .bx(f_pipeline_3_1_papercuts),
        .by(w_pipeline_3_1_papercuts),
        .chainin(chains_0_papercuts),
        .chainout(chains_1),
        .resulta(res),.pc_sel0(pc_sel_top_u_dp_dsp_block_16_8_true_inst_2_0),.pc_sel1(pc_sel_top_u_dp_dsp_block_16_8_true_inst_2_1),.pc_sel2(pc_sel_top_u_dp_dsp_block_16_8_true_inst_2_2),.pc_sel3(pc_sel_top_u_dp_dsp_block_16_8_true_inst_2_3),.pc_sel4(pc_sel_top_u_dp_dsp_block_16_8_true_inst_2_4),.pc_sel5(pc_sel_top_u_dp_dsp_block_16_8_true_inst_2_5),.pc_sel6(pc_sel_top_u_dp_dsp_block_16_8_true_inst_2_6)
    );
    assign o_result = res_papercuts;
endmodule