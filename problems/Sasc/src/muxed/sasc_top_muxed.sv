module sasc_top_muxed (
    input logic clk,
    input logic rst,
    input logic rxd_i,
    output reg txd_o,
    input logic cts_i,
    output reg rts_o,
    input logic sio_ce,
    input logic sio_ce_x4,
    input logic[7:0] din_i,
    output logic[7:0] dout_o,
    input logic re_i,
    input logic we_i,
    output logic full_o,
    output logic empty_o,input logic pc_sel0, pc_sel1, pc_sel2, pc_sel3, pc_sel4, pc_sel5, pc_sel6, pc_sel7, pc_sel8, pc_sel9, pc_sel10, pc_sel11, pc_sel12, pc_sel13, pc_sel14, pc_sel15, pc_sel16, pc_sel17, pc_sel18, pc_sel19, pc_sel20, pc_sel21, pc_sel22, pc_sel23, pc_sel24, pc_sel25, pc_sel26, pc_sel27, pc_sel28, pc_sel29, pc_sel30, pc_sel31, pc_sel32, pc_sel33, pc_sel34, pc_sel35, pc_sel36, pc_sel37, pc_sel38, pc_sel39, pc_sel40, pc_sel41, pc_sel42, pc_sel43, pc_sel44, pc_sel45, pc_sel46, pc_sel47, pc_sel48, pc_sel49, pc_sel50, pc_sel51, pc_sel52, pc_sel53, pc_sel54, pc_sel55, pc_sel56, pc_sel57, pc_sel58, pc_sel59, pc_sel60, pc_sel61, pc_sel62, pc_sel63, pc_sel64, pc_sel65, pc_sel66, pc_sel67, pc_sel68, pc_sel69, pc_sel70, pc_sel71, pc_sel72, pc_sel73, pc_sel74, pc_sel75, pc_sel76, pc_sel77, pc_sel78, pc_sel79, pc_sel80, pc_sel81, pc_sel82, pc_sel83, pc_sel84, pc_sel85, pc_sel86, pc_sel87, pc_sel88, pc_sel89, pc_sel90, pc_sel91, pc_sel92, pc_sel93, pc_sel94, pc_sel95, pc_sel96, pc_sel97, pc_sel98, pc_sel99, pc_sel100, pc_sel101, pc_sel102, pc_sel103, pc_sel104, pc_sel105, pc_sel106, pc_sel107, pc_sel108, pc_sel109, pc_sel110, pc_sel111, pc_sel112, pc_sel113, pc_sel114, pc_sel115, pc_sel116, pc_sel117, pc_sel118, pc_sel119, pc_sel120, pc_sel121, pc_sel122, pc_sel123, pc_sel124, pc_sel125,input logic pc_sel_sasc_top_tx_fifo_0, pc_sel_sasc_top_tx_fifo_1, pc_sel_sasc_top_tx_fifo_2, pc_sel_sasc_top_tx_fifo_3, pc_sel_sasc_top_tx_fifo_4, pc_sel_sasc_top_tx_fifo_5, pc_sel_sasc_top_tx_fifo_6, pc_sel_sasc_top_tx_fifo_7, pc_sel_sasc_top_tx_fifo_8, pc_sel_sasc_top_tx_fifo_9, pc_sel_sasc_top_tx_fifo_10, pc_sel_sasc_top_tx_fifo_11, pc_sel_sasc_top_tx_fifo_12, pc_sel_sasc_top_tx_fifo_13, pc_sel_sasc_top_tx_fifo_14, pc_sel_sasc_top_tx_fifo_15, pc_sel_sasc_top_tx_fifo_16, pc_sel_sasc_top_tx_fifo_17, pc_sel_sasc_top_tx_fifo_18, pc_sel_sasc_top_tx_fifo_19, pc_sel_sasc_top_tx_fifo_20, pc_sel_sasc_top_tx_fifo_21, pc_sel_sasc_top_tx_fifo_22, pc_sel_sasc_top_tx_fifo_23, pc_sel_sasc_top_tx_fifo_24, pc_sel_sasc_top_tx_fifo_25, pc_sel_sasc_top_tx_fifo_26, pc_sel_sasc_top_tx_fifo_27, pc_sel_sasc_top_tx_fifo_28, pc_sel_sasc_top_tx_fifo_29, pc_sel_sasc_top_tx_fifo_30, pc_sel_sasc_top_rx_fifo_0, pc_sel_sasc_top_rx_fifo_1, pc_sel_sasc_top_rx_fifo_2, pc_sel_sasc_top_rx_fifo_3, pc_sel_sasc_top_rx_fifo_4, pc_sel_sasc_top_rx_fifo_5, pc_sel_sasc_top_rx_fifo_6, pc_sel_sasc_top_rx_fifo_7, pc_sel_sasc_top_rx_fifo_8, pc_sel_sasc_top_rx_fifo_9, pc_sel_sasc_top_rx_fifo_10, pc_sel_sasc_top_rx_fifo_11, pc_sel_sasc_top_rx_fifo_12, pc_sel_sasc_top_rx_fifo_13, pc_sel_sasc_top_rx_fifo_14, pc_sel_sasc_top_rx_fifo_15, pc_sel_sasc_top_rx_fifo_16, pc_sel_sasc_top_rx_fifo_17, pc_sel_sasc_top_rx_fifo_18, pc_sel_sasc_top_rx_fifo_19, pc_sel_sasc_top_rx_fifo_20, pc_sel_sasc_top_rx_fifo_21, pc_sel_sasc_top_rx_fifo_22, pc_sel_sasc_top_rx_fifo_23, pc_sel_sasc_top_rx_fifo_24, pc_sel_sasc_top_rx_fifo_25, pc_sel_sasc_top_rx_fifo_26, pc_sel_sasc_top_rx_fifo_27, pc_sel_sasc_top_rx_fifo_28, pc_sel_sasc_top_rx_fifo_29, pc_sel_sasc_top_rx_fifo_30
);
    wire logic[7:0] txd_p;
    wire logic [7:0] txd_p_papercuts;
    assign txd_p_papercuts = {(pc_sel50 ? 1'b0 : txd_p[7]), txd_p[6:0]};
    reg load;
    reg  load_papercuts;
    assign load_papercuts = pc_sel87 ? 1'b1 : (pc_sel86 ? 1'b0 : load);
    wire logic load_e;
    wire logic  load_e_papercuts;
    assign load_e_papercuts = pc_sel89 ? 1'b1 : (pc_sel88 ? 1'b0 : load_e);
    reg[9:0] hold_reg;
    reg [9:0] hold_reg_papercuts;
    assign hold_reg_papercuts = {(pc_sel51 ? 1'b0 : hold_reg[9]), hold_reg[8:0]};
    wire logic txf_empty;
    wire logic  txf_empty_papercuts;
    assign txf_empty_papercuts = pc_sel91 ? 1'b1 : (pc_sel90 ? 1'b0 : txf_empty);
    reg shift_en;
    reg  shift_en_papercuts;
    assign shift_en_papercuts = pc_sel93 ? 1'b1 : (pc_sel92 ? 1'b0 : shift_en);
    reg[3:0] tx_bit_cnt;
    reg [3:0] tx_bit_cnt_papercuts;
    assign tx_bit_cnt_papercuts = {(pc_sel52 ? 1'b0 : tx_bit_cnt[3]), tx_bit_cnt[2:0]};
    reg rxd_s;
    reg  rxd_s_papercuts;
    assign rxd_s_papercuts = pc_sel95 ? 1'b1 : (pc_sel94 ? 1'b0 : rxd_s);
    reg rxd_r;
    reg  rxd_r_papercuts;
    assign rxd_r_papercuts = pc_sel97 ? 1'b1 : (pc_sel96 ? 1'b0 : rxd_r);
    wire logic start;
    wire logic  start_papercuts;
    assign start_papercuts = pc_sel99 ? 1'b1 : (pc_sel98 ? 1'b0 : start);
    reg[3:0] rx_bit_cnt;
    reg [3:0] rx_bit_cnt_papercuts;
    assign rx_bit_cnt_papercuts = {(pc_sel53 ? 1'b0 : rx_bit_cnt[3]), rx_bit_cnt[2:0]};
    reg rx_go;
    reg  rx_go_papercuts;
    assign rx_go_papercuts = pc_sel101 ? 1'b1 : (pc_sel100 ? 1'b0 : rx_go);
    reg[9:0] rxr;
    reg [9:0] rxr_papercuts;
    assign rxr_papercuts = {(pc_sel54 ? 1'b0 : rxr[9]), rxr[8:0]};
    reg rx_valid;
    reg  rx_valid_papercuts;
    assign rx_valid_papercuts = pc_sel103 ? 1'b1 : (pc_sel102 ? 1'b0 : rx_valid);
    reg rx_valid_r;
    reg  rx_valid_r_papercuts;
    assign rx_valid_r_papercuts = pc_sel105 ? 1'b1 : (pc_sel104 ? 1'b0 : rx_valid_r);
    wire logic rx_we;
    wire logic  rx_we_papercuts;
    assign rx_we_papercuts = pc_sel107 ? 1'b1 : (pc_sel106 ? 1'b0 : rx_we);
    wire logic rxf_full;
    wire logic  rxf_full_papercuts;
    assign rxf_full_papercuts = pc_sel109 ? 1'b1 : (pc_sel108 ? 1'b0 : rxf_full);
    reg txf_empty_r;
    reg  txf_empty_r_papercuts;
    assign txf_empty_r_papercuts = pc_sel111 ? 1'b1 : (pc_sel110 ? 1'b0 : txf_empty_r);
    reg shift_en_r;
    reg  shift_en_r_papercuts;
    assign shift_en_r_papercuts = pc_sel113 ? 1'b1 : (pc_sel112 ? 1'b0 : shift_en_r);
    reg rxd_r1;
    reg  rxd_r1_papercuts;
    assign rxd_r1_papercuts = pc_sel115 ? 1'b1 : (pc_sel114 ? 1'b0 : rxd_r1);
    reg change;
    reg  change_papercuts;
    assign change_papercuts = pc_sel117 ? 1'b1 : (pc_sel116 ? 1'b0 : change);
    reg rx_sio_ce_d;
    reg rx_sio_ce_r1;
    reg  rx_sio_ce_r1_papercuts;
    assign rx_sio_ce_r1_papercuts = pc_sel121 ? 1'b1 : (pc_sel120 ? 1'b0 : rx_sio_ce_r1);
    reg rx_sio_ce_r2;
    reg  rx_sio_ce_r2_papercuts;
    assign rx_sio_ce_r2_papercuts = pc_sel123 ? 1'b1 : (pc_sel122 ? 1'b0 : rx_sio_ce_r2);
    reg rx_sio_ce;
    reg  rx_sio_ce_papercuts;
    assign rx_sio_ce_papercuts = pc_sel125 ? 1'b1 : (pc_sel124 ? 1'b0 : rx_sio_ce);
    reg[1:0] dpll_state;
    reg [1:0] dpll_state_papercuts;
    assign dpll_state_papercuts = {(pc_sel55 ? 1'b0 : dpll_state[1]), dpll_state[0]};
    reg[1:0] dpll_next_state;
    reg[5:0] rxd_dly;
    reg [5:0] rxd_dly_papercuts;
    assign rxd_dly_papercuts = {(pc_sel57 ? 1'b0 : rxd_dly[5]), rxd_dly[4:0]};
    sasc_top_tx_fifo_muxed tx_fifo (
        .clk(clk),
        .rst(rst),
        .clr(1'b0),
        .din(din_i),
        .we(we_i),
        .dout(txd_p),
        .re(load_e_papercuts),
        .full(full_o),
        .empty(txf_empty),.pc_sel0(pc_sel_sasc_top_tx_fifo_0),.pc_sel1(pc_sel_sasc_top_tx_fifo_1),.pc_sel2(pc_sel_sasc_top_tx_fifo_2),.pc_sel3(pc_sel_sasc_top_tx_fifo_3),.pc_sel4(pc_sel_sasc_top_tx_fifo_4),.pc_sel5(pc_sel_sasc_top_tx_fifo_5),.pc_sel6(pc_sel_sasc_top_tx_fifo_6),.pc_sel7(pc_sel_sasc_top_tx_fifo_7),.pc_sel8(pc_sel_sasc_top_tx_fifo_8),.pc_sel9(pc_sel_sasc_top_tx_fifo_9),.pc_sel10(pc_sel_sasc_top_tx_fifo_10),.pc_sel11(pc_sel_sasc_top_tx_fifo_11),.pc_sel12(pc_sel_sasc_top_tx_fifo_12),.pc_sel13(pc_sel_sasc_top_tx_fifo_13),.pc_sel14(pc_sel_sasc_top_tx_fifo_14),.pc_sel15(pc_sel_sasc_top_tx_fifo_15),.pc_sel16(pc_sel_sasc_top_tx_fifo_16),.pc_sel17(pc_sel_sasc_top_tx_fifo_17),.pc_sel18(pc_sel_sasc_top_tx_fifo_18),.pc_sel19(pc_sel_sasc_top_tx_fifo_19),.pc_sel20(pc_sel_sasc_top_tx_fifo_20),.pc_sel21(pc_sel_sasc_top_tx_fifo_21),.pc_sel22(pc_sel_sasc_top_tx_fifo_22),.pc_sel23(pc_sel_sasc_top_tx_fifo_23),.pc_sel24(pc_sel_sasc_top_tx_fifo_24),.pc_sel25(pc_sel_sasc_top_tx_fifo_25),.pc_sel26(pc_sel_sasc_top_tx_fifo_26),.pc_sel27(pc_sel_sasc_top_tx_fifo_27),.pc_sel28(pc_sel_sasc_top_tx_fifo_28),.pc_sel29(pc_sel_sasc_top_tx_fifo_29),.pc_sel30(pc_sel_sasc_top_tx_fifo_30)
    );
    sasc_top_rx_fifo_muxed rx_fifo (
        .clk(clk),
        .rst(rst),
        .clr(1'b0),
        .din(rxr_papercuts[9:2]),
        .we(rx_we_papercuts),
        .dout(dout_o),
        .re(re_i),
        .full(rxf_full),
        .empty(empty_o),.pc_sel0(pc_sel_sasc_top_rx_fifo_0),.pc_sel1(pc_sel_sasc_top_rx_fifo_1),.pc_sel2(pc_sel_sasc_top_rx_fifo_2),.pc_sel3(pc_sel_sasc_top_rx_fifo_3),.pc_sel4(pc_sel_sasc_top_rx_fifo_4),.pc_sel5(pc_sel_sasc_top_rx_fifo_5),.pc_sel6(pc_sel_sasc_top_rx_fifo_6),.pc_sel7(pc_sel_sasc_top_rx_fifo_7),.pc_sel8(pc_sel_sasc_top_rx_fifo_8),.pc_sel9(pc_sel_sasc_top_rx_fifo_9),.pc_sel10(pc_sel_sasc_top_rx_fifo_10),.pc_sel11(pc_sel_sasc_top_rx_fifo_11),.pc_sel12(pc_sel_sasc_top_rx_fifo_12),.pc_sel13(pc_sel_sasc_top_rx_fifo_13),.pc_sel14(pc_sel_sasc_top_rx_fifo_14),.pc_sel15(pc_sel_sasc_top_rx_fifo_15),.pc_sel16(pc_sel_sasc_top_rx_fifo_16),.pc_sel17(pc_sel_sasc_top_rx_fifo_17),.pc_sel18(pc_sel_sasc_top_rx_fifo_18),.pc_sel19(pc_sel_sasc_top_rx_fifo_19),.pc_sel20(pc_sel_sasc_top_rx_fifo_20),.pc_sel21(pc_sel_sasc_top_rx_fifo_21),.pc_sel22(pc_sel_sasc_top_rx_fifo_22),.pc_sel23(pc_sel_sasc_top_rx_fifo_23),.pc_sel24(pc_sel_sasc_top_rx_fifo_24),.pc_sel25(pc_sel_sasc_top_rx_fifo_25),.pc_sel26(pc_sel_sasc_top_rx_fifo_26),.pc_sel27(pc_sel_sasc_top_rx_fifo_27),.pc_sel28(pc_sel_sasc_top_rx_fifo_28),.pc_sel29(pc_sel_sasc_top_rx_fifo_29),.pc_sel30(pc_sel_sasc_top_rx_fifo_30)
    );
    always @(posedge clk) begin
        if ((pc_sel1 || (!pc_sel0 && (!(rst))))) begin
            txf_empty_r <= 1'b1;
        end
        else if ((pc_sel3 || (!pc_sel2 && (sio_ce)))) begin
            txf_empty_r <= txf_empty_papercuts;
        end
    end
    always @(posedge clk) begin
        load <= ((pc_sel58 ? (((pc_sel60 ? (!(txf_empty_r_papercuts)) :(pc_sel61 ? ( !(shift_en_papercuts)) :(!(txf_empty_r_papercuts) & !(shift_en_papercuts)))))) :(pc_sel59 ? ( !(cts_i)) :(((pc_sel60 ? (!(txf_empty_r_papercuts)) :(pc_sel61 ? ( !(shift_en_papercuts)) :(!(txf_empty_r_papercuts) & !(shift_en_papercuts))))) & !(cts_i)))));
    end
    assign load_e = ((pc_sel62 ? (load_papercuts) :(pc_sel63 ? ( sio_ce) :(load_papercuts & sio_ce))));
    always @(posedge clk) begin
        if ((pc_sel5 || (!pc_sel4 && (load_e_papercuts)))) begin
            hold_reg <= {1'b1, txd_p_papercuts, 1'b0};
        end
        else if ((pc_sel7 || (!pc_sel6 && (((pc_sel64 ? (shift_en_papercuts) :(pc_sel65 ? ( sio_ce) :(shift_en_papercuts & sio_ce)))))))) begin
            hold_reg <= {1'b1, hold_reg_papercuts[9:1]};
        end
    end
    always @(posedge clk) begin
        if ((pc_sel9 || (!pc_sel8 && (!(rst))))) begin
            txd_o <= 1'b1;
        end
        else if ((pc_sel11 || (!pc_sel10 && (sio_ce)))) begin
            if ((pc_sel13 || (!pc_sel12 && (((pc_sel66 ? (shift_en_papercuts) :(pc_sel67 ? ( shift_en_r_papercuts) :(shift_en_papercuts | shift_en_r_papercuts)))))))) begin
                txd_o <= hold_reg_papercuts[0];
            end
            else begin
                txd_o <= 1'b1;
            end
        end
    end
    always @(posedge clk) begin
        if ((pc_sel15 || (!pc_sel14 && (!(rst))))) begin
            tx_bit_cnt <= 4'b1001;
        end
        else if ((pc_sel17 || (!pc_sel16 && (load_e_papercuts)))) begin
            tx_bit_cnt <= 4'b0;
        end
        else if ((pc_sel19 || (!pc_sel18 && (((pc_sel68 ? (shift_en_papercuts) :(pc_sel69 ? ( sio_ce) :(shift_en_papercuts & sio_ce)))))))) begin
            tx_bit_cnt <= (tx_bit_cnt_papercuts + 4'b1);
        end
    end
    always @(posedge clk) begin
        shift_en <= (tx_bit_cnt_papercuts != 4'b1001);
    end
    always @(posedge clk) begin
        if ((pc_sel21 || (!pc_sel20 && (!(rst))))) begin
            shift_en_r <= 1'b0;
        end
        else if ((pc_sel23 || (!pc_sel22 && (sio_ce)))) begin
            shift_en_r <= shift_en_papercuts;
        end
    end
    always @(posedge clk) begin
        rxd_dly[5:1] <= rxd_dly_papercuts[4:0];
        rxd_dly[0] <= rxd_i;
        rxd_s <= rxd_dly_papercuts[5];
        rxd_r <= rxd_s_papercuts;
    end
    assign start = ((pc_sel70 ? ((rxd_r_papercuts == 1'b1)) :(pc_sel71 ? ( (rxd_s_papercuts == 1'b0)) :((rxd_r_papercuts == 1'b1) & (rxd_s_papercuts == 1'b0)))));
    always @(posedge clk) begin
        if ((pc_sel25 || (!pc_sel24 && (!(rst))))) begin
            rx_bit_cnt <= 4'b1010;
        end
        else if ((pc_sel27 || (!pc_sel26 && (((pc_sel72 ? (!(rx_go_papercuts)) :(pc_sel73 ? ( start_papercuts) :(!(rx_go_papercuts) & start_papercuts)))))))) begin
            rx_bit_cnt <= 4'b0;
        end
        else if ((pc_sel29 || (!pc_sel28 && (((pc_sel74 ? (rx_go_papercuts) :(pc_sel75 ? ( rx_sio_ce_papercuts) :(rx_go_papercuts & rx_sio_ce_papercuts)))))))) begin
            rx_bit_cnt <= (rx_bit_cnt_papercuts + 4'b1);
        end
    end
    always @(posedge clk) begin
        rx_go <= (rx_bit_cnt_papercuts != 4'b1010);
    end
    always @(posedge clk) begin
        rx_valid <= (rx_bit_cnt_papercuts == 4'b1001);
    end
    always @(posedge clk) begin
        rx_valid_r <= rx_valid_papercuts;
    end
    assign rx_we = ((pc_sel76 ? (((pc_sel78 ? (!(rx_valid_r_papercuts)) :(pc_sel79 ? ( rx_valid_papercuts) :(!(rx_valid_r_papercuts) & rx_valid_papercuts))))) :(pc_sel77 ? ( !(rxf_full_papercuts)) :(((pc_sel78 ? (!(rx_valid_r_papercuts)) :(pc_sel79 ? ( rx_valid_papercuts) :(!(rx_valid_r_papercuts) & rx_valid_papercuts)))) & !(rxf_full_papercuts)))));
    always @(posedge clk) begin
        if ((pc_sel31 || (!pc_sel30 && (((pc_sel80 ? (rx_go_papercuts) :(pc_sel81 ? ( rx_sio_ce_papercuts) :(rx_go_papercuts & rx_sio_ce_papercuts)))))))) begin
            rxr <= {rxd_s_papercuts, rxr_papercuts[9:1]};
        end
    end
    always @(posedge clk) begin
        rts_o <= rxf_full_papercuts;
    end
    always @(posedge clk) begin
        if ((pc_sel33 || (!pc_sel32 && (sio_ce_x4)))) begin
            rxd_r1 <= rxd_s_papercuts;
        end
    end
    always @(posedge clk) begin
        if ((pc_sel35 || (!pc_sel34 && (!(rst))))) begin
            change <= 1'b0;
        end
        else if ((pc_sel37 || (!pc_sel36 && (((pc_sel82 ? ((rxd_dly_papercuts[1] != rxd_r1_papercuts)) :(pc_sel83 ? ( (rxd_dly_papercuts[1] != rxd_s_papercuts)) :((rxd_dly_papercuts[1] != rxd_r1_papercuts) || (rxd_dly_papercuts[1] != rxd_s_papercuts))))))))) begin
            change <= 1'b1;
        end
        else if ((pc_sel39 || (!pc_sel38 && (sio_ce_x4)))) begin
            change <= 1'b0;
        end
    end
    always @(posedge clk or negedge rst) begin
        if (!(rst)) begin
            dpll_state <= 2'b1;
        end
        else if ((pc_sel41 || (!pc_sel40 && (sio_ce_x4)))) begin
            dpll_state <= dpll_next_state;
        end
    end
    always @(dpll_state_papercuts or change_papercuts) begin
        rx_sio_ce_d = 1'b0;
        case (dpll_state_papercuts)
            2'b0: begin
                if ((pc_sel43 || (!pc_sel42 && (change_papercuts)))) begin
                    dpll_next_state = 3'b0;
                end
                else begin
                    dpll_next_state = 3'b1;
                end
            end
            2'b1: begin
                rx_sio_ce_d = 1'b1;
                if ((pc_sel45 || (!pc_sel44 && (change_papercuts)))) begin
                    dpll_next_state = 3'b11;
                end
                else begin
                    dpll_next_state = 3'b10;
                end
            end
            2'b10: begin
                if ((pc_sel47 || (!pc_sel46 && (change_papercuts)))) begin
                    dpll_next_state = 3'b0;
                end
                else begin
                    dpll_next_state = 3'b11;
                end
            end
            2'b11: begin
                if ((pc_sel49 || (!pc_sel48 && (change_papercuts)))) begin
                    dpll_next_state = 3'b0;
                end
                else begin
                    dpll_next_state = 3'b0;
                end
            end
        endcase
    end
    always @(posedge clk) begin
        rx_sio_ce_r1 <= rx_sio_ce_d;
    end
    always @(posedge clk) begin
        rx_sio_ce_r2 <= rx_sio_ce_r1_papercuts;
    end
    always @(posedge clk) begin
        rx_sio_ce <= ((pc_sel84 ? (rx_sio_ce_r1_papercuts) :(pc_sel85 ? ( !(rx_sio_ce_r2_papercuts)) :(rx_sio_ce_r1_papercuts & !(rx_sio_ce_r2_papercuts)))));
    end
endmodule