module ptc_top_muxed (
    input logic wb_clk_i,
    input logic wb_rst_i,
    input logic wb_cyc_i,
    input logic[15:0] wb_adr_i,
    input logic[31:0] wb_dat_i,
    input logic[3:0] wb_sel_i,
    input logic wb_we_i,
    input logic wb_stb_i,
    output reg[31:0] wb_dat_o,
    output logic wb_ack_o,
    output logic wb_err_o,
    output logic wb_inta_o,
    input logic gate_clk_pad_i,
    input logic capt_pad_i,
    output reg pwm_pad_o,
    output logic oen_padoen_o,input logic pc_sel0, pc_sel1, pc_sel2, pc_sel3, pc_sel4, pc_sel5, pc_sel6, pc_sel7, pc_sel8, pc_sel9, pc_sel10, pc_sel11, pc_sel12, pc_sel13, pc_sel14, pc_sel15, pc_sel16, pc_sel17, pc_sel18, pc_sel19, pc_sel20, pc_sel21, pc_sel22, pc_sel23, pc_sel24, pc_sel25, pc_sel26, pc_sel27, pc_sel28, pc_sel29, pc_sel30, pc_sel31, pc_sel32, pc_sel33, pc_sel34, pc_sel35, pc_sel36, pc_sel37, pc_sel38, pc_sel39, pc_sel40, pc_sel41, pc_sel42, pc_sel43, pc_sel44, pc_sel45, pc_sel46, pc_sel47, pc_sel48, pc_sel49, pc_sel50, pc_sel51, pc_sel52, pc_sel53, pc_sel54, pc_sel55, pc_sel56, pc_sel57, pc_sel58, pc_sel59, pc_sel60, pc_sel61, pc_sel62, pc_sel63, pc_sel64, pc_sel65, pc_sel66, pc_sel67, pc_sel68, pc_sel69, pc_sel70, pc_sel71, pc_sel72, pc_sel73, pc_sel74, pc_sel75, pc_sel76, pc_sel77, pc_sel78, pc_sel79, pc_sel80, pc_sel81, pc_sel82, pc_sel83, pc_sel84, pc_sel85, pc_sel86, pc_sel87, pc_sel88, pc_sel89, pc_sel90, pc_sel91, pc_sel92, pc_sel93, pc_sel94, pc_sel95, pc_sel96, pc_sel97, pc_sel98, pc_sel99, pc_sel100, pc_sel101, pc_sel102, pc_sel103, pc_sel104, pc_sel105, pc_sel106, pc_sel107, pc_sel108, pc_sel109, pc_sel110, pc_sel111, pc_sel112, pc_sel113, pc_sel114, pc_sel115, pc_sel116, pc_sel117, pc_sel118, pc_sel119, pc_sel120, pc_sel121, pc_sel122, pc_sel123, pc_sel124, pc_sel125, pc_sel126, pc_sel127, pc_sel128, pc_sel129, pc_sel130, pc_sel131, pc_sel132, pc_sel133, pc_sel134, pc_sel135, pc_sel136, pc_sel137, pc_sel138, pc_sel139, pc_sel140, pc_sel141, pc_sel142
);
    reg[31:0] rptc_cntr;
    reg [31:0] rptc_cntr_papercuts;
    assign rptc_cntr_papercuts = {(pc_sel30 ? 1'b0 : rptc_cntr[31]), rptc_cntr[30:0]};
    reg[31:0] rptc_hrc;
    reg [31:0] rptc_hrc_papercuts;
    assign rptc_hrc_papercuts = {(pc_sel31 ? 1'b0 : rptc_hrc[31]), rptc_hrc[30:0]};
    reg[31:0] rptc_lrc;
    reg [31:0] rptc_lrc_papercuts;
    assign rptc_lrc_papercuts = {(pc_sel32 ? 1'b0 : rptc_lrc[31]), rptc_lrc[30:0]};
    reg[8:0] rptc_ctrl;
    reg [8:0] rptc_ctrl_papercuts;
    assign rptc_ctrl_papercuts = {(pc_sel33 ? 1'b0 : rptc_ctrl[8]), rptc_ctrl[7:0]};
    wire logic rptc_cntr_sel;
    wire logic  rptc_cntr_sel_papercuts;
    assign rptc_cntr_sel_papercuts = pc_sel108 ? 1'b1 : (pc_sel107 ? 1'b0 : rptc_cntr_sel);
    wire logic rptc_hrc_sel;
    wire logic  rptc_hrc_sel_papercuts;
    assign rptc_hrc_sel_papercuts = pc_sel110 ? 1'b1 : (pc_sel109 ? 1'b0 : rptc_hrc_sel);
    wire logic rptc_lrc_sel;
    wire logic  rptc_lrc_sel_papercuts;
    assign rptc_lrc_sel_papercuts = pc_sel112 ? 1'b1 : (pc_sel111 ? 1'b0 : rptc_lrc_sel);
    wire logic rptc_ctrl_sel;
    wire logic  rptc_ctrl_sel_papercuts;
    assign rptc_ctrl_sel_papercuts = pc_sel114 ? 1'b1 : (pc_sel113 ? 1'b0 : rptc_ctrl_sel);
    wire logic hrc_match;
    wire logic  hrc_match_papercuts;
    assign hrc_match_papercuts = pc_sel116 ? 1'b1 : (pc_sel115 ? 1'b0 : hrc_match);
    wire logic lrc_match;
    wire logic  lrc_match_papercuts;
    assign lrc_match_papercuts = pc_sel118 ? 1'b1 : (pc_sel117 ? 1'b0 : lrc_match);
    wire logic restart;
    wire logic  restart_papercuts;
    assign restart_papercuts = pc_sel120 ? 1'b1 : (pc_sel119 ? 1'b0 : restart);
    wire logic stop;
    wire logic  stop_papercuts;
    assign stop_papercuts = pc_sel122 ? 1'b1 : (pc_sel121 ? 1'b0 : stop);
    wire logic cntr_clk;
    wire logic  cntr_clk_papercuts;
    assign cntr_clk_papercuts = pc_sel124 ? 1'b1 : (pc_sel123 ? 1'b0 : cntr_clk);
    wire logic cntr_rst;
    wire logic  cntr_rst_papercuts;
    assign cntr_rst_papercuts = pc_sel126 ? 1'b1 : (pc_sel125 ? 1'b0 : cntr_rst);
    wire logic hrc_clk;
    wire logic  hrc_clk_papercuts;
    assign hrc_clk_papercuts = pc_sel128 ? 1'b1 : (pc_sel127 ? 1'b0 : hrc_clk);
    wire logic lrc_clk;
    wire logic  lrc_clk_papercuts;
    assign lrc_clk_papercuts = pc_sel130 ? 1'b1 : (pc_sel129 ? 1'b0 : lrc_clk);
    wire logic eclk_gate;
    wire logic  eclk_gate_papercuts;
    assign eclk_gate_papercuts = pc_sel132 ? 1'b1 : (pc_sel131 ? 1'b0 : eclk_gate);
    wire logic gate;
    wire logic  gate_papercuts;
    assign gate_papercuts = pc_sel134 ? 1'b1 : (pc_sel133 ? 1'b0 : gate);
    wire logic pwm_rst;
    wire logic  pwm_rst_papercuts;
    assign pwm_rst_papercuts = pc_sel136 ? 1'b1 : (pc_sel135 ? 1'b0 : pwm_rst);
    reg int_sig;
    reg  int_sig_papercuts;
    assign int_sig_papercuts = pc_sel138 ? 1'b1 : (pc_sel137 ? 1'b0 : int_sig);
    wire logic int_match;
    wire logic  int_match_papercuts;
    assign int_match_papercuts = pc_sel140 ? 1'b1 : (pc_sel139 ? 1'b0 : int_match);
    wire logic full_decoding;
    wire logic  full_decoding_papercuts;
    assign full_decoding_papercuts = pc_sel142 ? 1'b1 : (pc_sel141 ? 1'b0 : full_decoding);
    assign wb_ack_o = ((pc_sel37 ? (((pc_sel39 ? (wb_cyc_i) :(pc_sel40 ? ( wb_stb_i) :(wb_cyc_i & wb_stb_i))))) :(pc_sel38 ? ( !(wb_err_o)) :(((pc_sel39 ? (wb_cyc_i) :(pc_sel40 ? ( wb_stb_i) :(wb_cyc_i & wb_stb_i)))) & !(wb_err_o)))));
    assign wb_err_o = ((pc_sel41 ? (((pc_sel43 ? (wb_cyc_i) :(pc_sel44 ? ( wb_stb_i) :(wb_cyc_i & wb_stb_i))))) :(pc_sel42 ? ( ((pc_sel45 ? (!(full_decoding_papercuts)) :(pc_sel46 ? ( (wb_sel_i != 4'b1111)) :(!(full_decoding_papercuts) | (wb_sel_i != 4'b1111)))))) :(((pc_sel43 ? (wb_cyc_i) :(pc_sel44 ? ( wb_stb_i) :(wb_cyc_i & wb_stb_i)))) & ((pc_sel45 ? (!(full_decoding_papercuts)) :(pc_sel46 ? ( (wb_sel_i != 4'b1111)) :(!(full_decoding_papercuts) | (wb_sel_i != 4'b1111)))))))));
    assign cntr_clk = ((pc_sel1 || (!pc_sel0 && (rptc_ctrl_papercuts[1]))) ? eclk_gate_papercuts : wb_clk_i);
    assign cntr_rst = wb_rst_i;
    assign hrc_clk = ((pc_sel3 || (!pc_sel2 && (rptc_ctrl_papercuts[8]))) ? capt_pad_i : wb_clk_i);
    assign lrc_clk = ((pc_sel5 || (!pc_sel4 && (rptc_ctrl_papercuts[8]))) ? ~(capt_pad_i) : wb_clk_i);
    assign oen_padoen_o = ~(rptc_ctrl_papercuts[3]);
    assign eclk_gate = ((pc_sel47 ? (gate_clk_pad_i) :(pc_sel48 ? ( rptc_ctrl_papercuts[2]) :(gate_clk_pad_i ^ rptc_ctrl_papercuts[2]))));
    assign gate = ((pc_sel49 ? (eclk_gate_papercuts) :(pc_sel50 ? ( ~(rptc_ctrl_papercuts[1])) :(eclk_gate_papercuts & ~(rptc_ctrl_papercuts[1])))));
    assign full_decoding = ((pc_sel51 ? ((wb_adr_i[15:5] == 11'd0)) :(pc_sel52 ? ( (wb_adr_i[1:0] == 2'b0)) :((wb_adr_i[15:5] == 11'd0) & (wb_adr_i[1:0] == 2'b0)))));
    assign rptc_cntr_sel = ((pc_sel53 ? (((pc_sel55 ? (((pc_sel57 ? (wb_cyc_i) :(pc_sel58 ? ( wb_stb_i) :(wb_cyc_i & wb_stb_i))))) :(pc_sel56 ? ( (wb_adr_i[4:2] == 2'b0)) :(((pc_sel57 ? (wb_cyc_i) :(pc_sel58 ? ( wb_stb_i) :(wb_cyc_i & wb_stb_i)))) & (wb_adr_i[4:2] == 2'b0)))))) :(pc_sel54 ? ( full_decoding_papercuts) :(((pc_sel55 ? (((pc_sel57 ? (wb_cyc_i) :(pc_sel58 ? ( wb_stb_i) :(wb_cyc_i & wb_stb_i))))) :(pc_sel56 ? ( (wb_adr_i[4:2] == 2'b0)) :(((pc_sel57 ? (wb_cyc_i) :(pc_sel58 ? ( wb_stb_i) :(wb_cyc_i & wb_stb_i)))) & (wb_adr_i[4:2] == 2'b0))))) & full_decoding_papercuts))));
    assign rptc_hrc_sel = ((pc_sel59 ? (((pc_sel61 ? (((pc_sel63 ? (wb_cyc_i) :(pc_sel64 ? ( wb_stb_i) :(wb_cyc_i & wb_stb_i))))) :(pc_sel62 ? ( (wb_adr_i[4:2] == 2'b1)) :(((pc_sel63 ? (wb_cyc_i) :(pc_sel64 ? ( wb_stb_i) :(wb_cyc_i & wb_stb_i)))) & (wb_adr_i[4:2] == 2'b1)))))) :(pc_sel60 ? ( full_decoding_papercuts) :(((pc_sel61 ? (((pc_sel63 ? (wb_cyc_i) :(pc_sel64 ? ( wb_stb_i) :(wb_cyc_i & wb_stb_i))))) :(pc_sel62 ? ( (wb_adr_i[4:2] == 2'b1)) :(((pc_sel63 ? (wb_cyc_i) :(pc_sel64 ? ( wb_stb_i) :(wb_cyc_i & wb_stb_i)))) & (wb_adr_i[4:2] == 2'b1))))) & full_decoding_papercuts))));
    assign rptc_lrc_sel = ((pc_sel65 ? (((pc_sel67 ? (((pc_sel69 ? (wb_cyc_i) :(pc_sel70 ? ( wb_stb_i) :(wb_cyc_i & wb_stb_i))))) :(pc_sel68 ? ( (wb_adr_i[4:2] == 2'b10)) :(((pc_sel69 ? (wb_cyc_i) :(pc_sel70 ? ( wb_stb_i) :(wb_cyc_i & wb_stb_i)))) & (wb_adr_i[4:2] == 2'b10)))))) :(pc_sel66 ? ( full_decoding_papercuts) :(((pc_sel67 ? (((pc_sel69 ? (wb_cyc_i) :(pc_sel70 ? ( wb_stb_i) :(wb_cyc_i & wb_stb_i))))) :(pc_sel68 ? ( (wb_adr_i[4:2] == 2'b10)) :(((pc_sel69 ? (wb_cyc_i) :(pc_sel70 ? ( wb_stb_i) :(wb_cyc_i & wb_stb_i)))) & (wb_adr_i[4:2] == 2'b10))))) & full_decoding_papercuts))));
    assign rptc_ctrl_sel = ((pc_sel71 ? (((pc_sel73 ? (((pc_sel75 ? (wb_cyc_i) :(pc_sel76 ? ( wb_stb_i) :(wb_cyc_i & wb_stb_i))))) :(pc_sel74 ? ( (wb_adr_i[4:2] == 2'b11)) :(((pc_sel75 ? (wb_cyc_i) :(pc_sel76 ? ( wb_stb_i) :(wb_cyc_i & wb_stb_i)))) & (wb_adr_i[4:2] == 2'b11)))))) :(pc_sel72 ? ( full_decoding_papercuts) :(((pc_sel73 ? (((pc_sel75 ? (wb_cyc_i) :(pc_sel76 ? ( wb_stb_i) :(wb_cyc_i & wb_stb_i))))) :(pc_sel74 ? ( (wb_adr_i[4:2] == 2'b11)) :(((pc_sel75 ? (wb_cyc_i) :(pc_sel76 ? ( wb_stb_i) :(wb_cyc_i & wb_stb_i)))) & (wb_adr_i[4:2] == 2'b11))))) & full_decoding_papercuts))));
    always @(posedge wb_clk_i or posedge wb_rst_i) begin
        if (wb_rst_i) begin
            rptc_ctrl <= 9'd0;
        end
        else if ((pc_sel7 || (!pc_sel6 && (((pc_sel77 ? (rptc_ctrl_sel_papercuts) :(pc_sel78 ? ( wb_we_i) :(rptc_ctrl_sel_papercuts && wb_we_i)))))))) begin
            rptc_ctrl <= wb_dat_i[8:0];
        end
        else if ((pc_sel9 || (!pc_sel8 && (rptc_ctrl_papercuts[5])))) begin
            rptc_ctrl[6] <= ((pc_sel79 ? (rptc_ctrl_papercuts[6]) :(pc_sel80 ? ( int_sig_papercuts) :(rptc_ctrl_papercuts[6] | int_sig_papercuts))));
        end
    end
    always @(posedge hrc_clk_papercuts or posedge wb_rst_i) begin
        if (wb_rst_i) begin
            rptc_hrc <= 32'd0;
        end
        else if ((pc_sel11 || (!pc_sel10 && (((pc_sel81 ? (rptc_hrc_sel_papercuts) :(pc_sel82 ? ( wb_we_i) :(rptc_hrc_sel_papercuts && wb_we_i)))))))) begin
            rptc_hrc <= wb_dat_i[31:0];
        end
        else if ((pc_sel13 || (!pc_sel12 && (rptc_ctrl_papercuts[8])))) begin
            rptc_hrc <= rptc_cntr_papercuts;
        end
    end
    always @(posedge lrc_clk_papercuts or posedge wb_rst_i) begin
        if (wb_rst_i) begin
            rptc_lrc <= 32'd0;
        end
        else if ((pc_sel15 || (!pc_sel14 && (((pc_sel83 ? (rptc_lrc_sel_papercuts) :(pc_sel84 ? ( wb_we_i) :(rptc_lrc_sel_papercuts && wb_we_i)))))))) begin
            rptc_lrc <= wb_dat_i[31:0];
        end
        else if ((pc_sel17 || (!pc_sel16 && (rptc_ctrl_papercuts[8])))) begin
            rptc_lrc <= rptc_cntr_papercuts;
        end
    end
    always @(posedge cntr_clk_papercuts or posedge cntr_rst_papercuts) begin
        if (cntr_rst_papercuts) begin
            rptc_cntr <= 32'd0;
        end
        else if ((pc_sel19 || (!pc_sel18 && (((pc_sel85 ? (rptc_cntr_sel_papercuts) :(pc_sel86 ? ( wb_we_i) :(rptc_cntr_sel_papercuts && wb_we_i)))))))) begin
            rptc_cntr <= wb_dat_i[31:0];
        end
        else if ((pc_sel21 || (!pc_sel20 && (restart_papercuts)))) begin
            rptc_cntr <= 32'd0;
        end
        else if ((pc_sel23 || (!pc_sel22 && (((pc_sel87 ? (((pc_sel89 ? (!(stop_papercuts)) :(pc_sel90 ? ( rptc_ctrl_papercuts[0]) :(!(stop_papercuts) && rptc_ctrl_papercuts[0]))))) :(pc_sel88 ? ( !(gate_papercuts)) :(((pc_sel89 ? (!(stop_papercuts)) :(pc_sel90 ? ( rptc_ctrl_papercuts[0]) :(!(stop_papercuts) && rptc_ctrl_papercuts[0])))) && !(gate_papercuts))))))))) begin
            rptc_cntr <= (rptc_cntr_papercuts + 1);
        end
    end
    always @(wb_adr_i or rptc_hrc_papercuts or rptc_lrc_papercuts or rptc_ctrl_papercuts or rptc_cntr_papercuts) begin if (!pc_sel34 && ((wb_adr_i[4:2] ===  // synopsys full_case parallel_case
            2'b1))) begin
                wb_dat_o[31:0] = {rptc_hrc_papercuts};
            end else if (!pc_sel35 && ((wb_adr_i[4:2] ===
            2'b10))) begin
                wb_dat_o[31:0] = {rptc_lrc_papercuts};
            end else if (!pc_sel36 && ((wb_adr_i[4:2] ===
            2'b11))) begin
                wb_dat_o[31:0] = {23'd0, rptc_ctrl_papercuts};
            end else begin
                wb_dat_o[31:0] = {rptc_cntr_papercuts};
            end
    end
    assign hrc_match = ((pc_sel91 ? (rptc_ctrl_papercuts[0]) :(pc_sel92 ? ( (rptc_cntr_papercuts == rptc_hrc_papercuts)) :(rptc_ctrl_papercuts[0] & (rptc_cntr_papercuts == rptc_hrc_papercuts)))));
    assign lrc_match = ((pc_sel93 ? (rptc_ctrl_papercuts[0]) :(pc_sel94 ? ( (rptc_cntr_papercuts == rptc_lrc_papercuts)) :(rptc_ctrl_papercuts[0] & (rptc_cntr_papercuts == rptc_lrc_papercuts)))));
    assign restart = ((pc_sel95 ? (((pc_sel97 ? (lrc_match_papercuts) :(pc_sel98 ? ( ~(rptc_ctrl_papercuts[4])) :(lrc_match_papercuts & ~(rptc_ctrl_papercuts[4])))))) :(pc_sel96 ? ( rptc_ctrl_papercuts[7]) :(((pc_sel97 ? (lrc_match_papercuts) :(pc_sel98 ? ( ~(rptc_ctrl_papercuts[4])) :(lrc_match_papercuts & ~(rptc_ctrl_papercuts[4]))))) | rptc_ctrl_papercuts[7]))));
    assign stop = ((pc_sel99 ? (lrc_match_papercuts) :(pc_sel100 ? ( rptc_ctrl_papercuts[4]) :(lrc_match_papercuts & rptc_ctrl_papercuts[4]))));
    assign pwm_rst = ((pc_sel101 ? (lrc_match_papercuts) :(pc_sel102 ? ( wb_rst_i) :(lrc_match_papercuts | wb_rst_i))));
    always @(posedge wb_clk_i) begin
        if ((pc_sel25 || (!pc_sel24 && (pwm_rst_papercuts)))) begin
            pwm_pad_o <= 1'b0;
        end
        else if ((pc_sel27 || (!pc_sel26 && (hrc_match_papercuts)))) begin
            pwm_pad_o <= 1'b1;
        end
    end
    assign int_match = ((pc_sel103 ? (((pc_sel105 ? (lrc_match_papercuts) :(pc_sel106 ? ( hrc_match_papercuts) :(lrc_match_papercuts | hrc_match_papercuts))))) :(pc_sel104 ? ( rptc_ctrl_papercuts[5]) :(((pc_sel105 ? (lrc_match_papercuts) :(pc_sel106 ? ( hrc_match_papercuts) :(lrc_match_papercuts | hrc_match_papercuts)))) & rptc_ctrl_papercuts[5]))));
    always @(posedge wb_rst_i or posedge wb_clk_i) begin
        if (wb_rst_i) begin
            int_sig <= 1'b0;
        end
        else if ((pc_sel29 || (!pc_sel28 && (int_match_papercuts)))) begin
            int_sig <= 1'b1;
        end
        else begin
            int_sig <= 1'b0;
        end
    end
    assign wb_inta_o = rptc_ctrl_papercuts[6];
endmodule