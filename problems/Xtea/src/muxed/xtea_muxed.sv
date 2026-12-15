module xtea_muxed (
    input logic clock,
    input logic reset,
    input logic mode,
    input logic[31:0] data_in1,
    input logic[31:0] data_in2,
    input logic[127:0] key_in,
    output reg[31:0] data_out1,
    output reg[31:0] data_out2,
    output reg all_done,input logic pc_sel0, pc_sel1, pc_sel2, pc_sel3, pc_sel4, pc_sel5, pc_sel6, pc_sel7, pc_sel8, pc_sel9, pc_sel10, pc_sel11, pc_sel12, pc_sel13, pc_sel14, pc_sel15, pc_sel16, pc_sel17, pc_sel18, pc_sel19, pc_sel20, pc_sel21, pc_sel22, pc_sel23, pc_sel24, pc_sel25, pc_sel26, pc_sel27, pc_sel28, pc_sel29, pc_sel30, pc_sel31, pc_sel32, pc_sel33, pc_sel34, pc_sel35, pc_sel36, pc_sel37, pc_sel38, pc_sel39, pc_sel40, pc_sel41, pc_sel42, pc_sel43, pc_sel44, pc_sel45, pc_sel46, pc_sel47, pc_sel48, pc_sel49, pc_sel50, pc_sel51, pc_sel52, pc_sel53, pc_sel54, pc_sel55, pc_sel56, pc_sel57, pc_sel58, pc_sel59, pc_sel60, pc_sel61, pc_sel62, pc_sel63, pc_sel64, pc_sel65, pc_sel66, pc_sel67, pc_sel68, pc_sel69, pc_sel70, pc_sel71, pc_sel72, pc_sel73, pc_sel74, pc_sel75, pc_sel76, pc_sel77, pc_sel78, pc_sel79, pc_sel80, pc_sel81, pc_sel82, pc_sel83, pc_sel84, pc_sel85, pc_sel86, pc_sel87, pc_sel88, pc_sel89, pc_sel90, pc_sel91, pc_sel92, pc_sel93, pc_sel94, pc_sel95, pc_sel96, pc_sel97, pc_sel98, pc_sel99, pc_sel100, pc_sel101, pc_sel102, pc_sel103, pc_sel104, pc_sel105, pc_sel106, pc_sel107, pc_sel108, pc_sel109, pc_sel110, pc_sel111, pc_sel112, pc_sel113, pc_sel114, pc_sel115, pc_sel116, pc_sel117, pc_sel118, pc_sel119, pc_sel120, pc_sel121, pc_sel122, pc_sel123, pc_sel124, pc_sel125, pc_sel126, pc_sel127, pc_sel128, pc_sel129, pc_sel130, pc_sel131, pc_sel132, pc_sel133, pc_sel134, pc_sel135, pc_sel136, pc_sel137, pc_sel138, pc_sel139, pc_sel140, pc_sel141, pc_sel142, pc_sel143, pc_sel144, pc_sel145, pc_sel146, pc_sel147, pc_sel148, pc_sel149, pc_sel150, pc_sel151, pc_sel152, pc_sel153, pc_sel154, pc_sel155, pc_sel156, pc_sel157, pc_sel158, pc_sel159, pc_sel160, pc_sel161, pc_sel162, pc_sel163, pc_sel164, pc_sel165, pc_sel166, pc_sel167, pc_sel168, pc_sel169, pc_sel170, pc_sel171, pc_sel172, pc_sel173, pc_sel174, pc_sel175
);
    reg while_flag;
    reg  while_flag_papercuts;
    assign while_flag_papercuts = pc_sel173 ? 1'b1 : (pc_sel172 ? 1'b0 : while_flag);
    reg modereg;
    reg  modereg_papercuts;
    assign modereg_papercuts = pc_sel175 ? 1'b1 : (pc_sel174 ? 1'b0 : modereg);
    reg[1:0] selectslice;
    reg [1:0] selectslice_papercuts;
    assign selectslice_papercuts = {(pc_sel8 ? 1'b0 : selectslice[1]), selectslice[0]};
    reg[7:0] state;
    reg [7:0] state_papercuts;
    assign state_papercuts = {(pc_sel9 ? 1'b0 : state[7]), state[6:0]};
    reg[7:0] x;
    reg [7:0] x_papercuts;
    assign x_papercuts = {(pc_sel10 ? 1'b0 : x[7]), x[6:0]};
    reg[31:0] sum;
    reg [31:0] sum_papercuts;
    assign sum_papercuts = {(pc_sel11 ? 1'b0 : sum[31]), sum[30:0]};
    reg[31:0] workunit1;
    reg [31:0] workunit1_papercuts;
    assign workunit1_papercuts = {(pc_sel12 ? 1'b0 : workunit1[31]), workunit1[30:0]};
    reg[31:0] workunit2;
    reg [31:0] workunit2_papercuts;
    assign workunit2_papercuts = {(pc_sel13 ? 1'b0 : workunit2[31]), workunit2[30:0]};
    reg[31:0] delta;
    reg [31:0] delta_papercuts;
    assign delta_papercuts = {(pc_sel14 ? 1'b0 : delta[31]), delta[30:0]};
    always @(posedge clock or posedge reset) begin
        if (reset) begin
            state <= 8'd0;
        end
        else begin if (!pc_sel15 && ((state_papercuts ===
                8'd0))) begin
                    state <= 8'd1;
                end else if (!pc_sel16 && ((state_papercuts ===
                8'd1))) begin
                    state <= 8'd2;
                end else if (!pc_sel17 && ((state_papercuts ===
                8'd2))) begin
                    state <= 8'd3;
                end else if (!pc_sel18 && ((state_papercuts ===
                8'd3))) begin
                    state <= ((pc_sel1 || (!pc_sel0 && (while_flag_papercuts))) ? 8'd4 : 8'd15);
                end else if (!pc_sel19 && ((state_papercuts ===
                8'd4))) begin
                    state <= ((pc_sel3 || (!pc_sel2 && (modereg_papercuts))) ? 8'd10 : 8'd5);
                end else if (!pc_sel20 && ((state_papercuts ===
                8'd5))) begin
                    state <= 8'd6;
                end else if (!pc_sel21 && ((state_papercuts ===
                8'd6))) begin
                    state <= 8'd7;
                end else if (!pc_sel22 && ((state_papercuts ===
                8'd7))) begin
                    state <= 8'd8;
                end else if (!pc_sel23 && ((state_papercuts ===
                8'd8))) begin
                    state <= 8'd9;
                end else if (!pc_sel24 && ((state_papercuts ===
                8'd9))) begin
                    state <= 8'd2;
                end else if (!pc_sel25 && ((state_papercuts ===
                8'd10))) begin
                    state <= 8'd11;
                end else if (!pc_sel26 && ((state_papercuts ===
                8'd11))) begin
                    state <= 8'd12;
                end else if (!pc_sel27 && ((state_papercuts ===
                8'd12))) begin
                    state <= 8'd13;
                end else if (!pc_sel28 && ((state_papercuts ===
                8'd13))) begin
                    state <= 8'd14;
                end else if (!pc_sel29 && ((state_papercuts ===
                8'd14))) begin
                    state <= 8'd2;
                end else if (!pc_sel30 && ((state_papercuts ===
                8'd15))) begin
                    state <= 8'd16;
                end else if (!pc_sel31 && ((state_papercuts ===
                8'd16))) begin
                    state <= 8'd17;
                end else if (!pc_sel32 && ((state_papercuts ===
                8'd17))) begin
                    state <= 8'd17;
                end else begin
                    state <= 4'bxxxx;
                end
        end
    end
    always @(posedge clock or posedge reset) begin
        if (reset) begin
            data_out1 <= 32'd0;
            data_out2 <= 32'd0;
            x <= 8'd0;
            sum <= 32'd0;
            while_flag <= 1'b0;
            workunit1 <= 32'd0;
            workunit2 <= 32'd0;
            selectslice <= 1'b0;
            all_done <= 1'b0;
            delta <= 32'd0;
            modereg <= 1'b0;
        end
        else begin if (!pc_sel33 && ((state_papercuts ===
                8'd1))) begin
                    workunit1 <= data_in1;
                    workunit2 <= data_in2;
                    delta <= 32'd2654435769;
                    sum <= ((pc_sel5 || (!pc_sel4 && (mode))) ? 32'd0 : 32'd3337565984);
                    modereg <= mode;
                end else if (!pc_sel34 && ((state_papercuts ===
                8'd2))) begin
                    if ((pc_sel7 || (!pc_sel6 && ((x_papercuts < 8'd32))))) begin
                        while_flag <= 1'b1;
                    end
                    else begin
                        while_flag <= 1'b0;
                    end
                end else if (!pc_sel35 && ((state_papercuts ===
                8'd3))) begin
                end else if (!pc_sel36 && ((state_papercuts ===
                8'd4))) begin
                end else if (!pc_sel37 && ((state_papercuts ===
                8'd5))) begin
                    selectslice <= ((pc_sel66 ? (((pc_sel68 ? (sum_papercuts) :(sum_papercuts >> 32'd11)))) :(pc_sel67 ? ( 32'd3) :(((pc_sel68 ? (sum_papercuts) :(sum_papercuts >> 32'd11))) & 32'd3))));
                end else if (!pc_sel38 && ((state_papercuts ===
                8'd6))) begin if (!pc_sel50 && ((selectslice_papercuts ===
                        2'b0))) begin
                            workunit2 <= (workunit2_papercuts - ((pc_sel69 ? ((((pc_sel71 ? (((pc_sel73 ? (workunit1_papercuts) :(workunit1_papercuts << 4)))) :(pc_sel72 ? ( ((pc_sel74 ? (workunit1_papercuts) :(workunit1_papercuts >> 5)))) :(((pc_sel73 ? (workunit1_papercuts) :(workunit1_papercuts << 4))) ^ ((pc_sel74 ? (workunit1_papercuts) :(workunit1_papercuts >> 5))))))) + workunit1_papercuts)) :(pc_sel70 ? ( (sum_papercuts + key_in[127:96])) :((((pc_sel71 ? (((pc_sel73 ? (workunit1_papercuts) :(workunit1_papercuts << 4)))) :(pc_sel72 ? ( ((pc_sel74 ? (workunit1_papercuts) :(workunit1_papercuts >> 5)))) :(((pc_sel73 ? (workunit1_papercuts) :(workunit1_papercuts << 4))) ^ ((pc_sel74 ? (workunit1_papercuts) :(workunit1_papercuts >> 5))))))) + workunit1_papercuts) ^ (sum_papercuts + key_in[127:96]))))));
                        end else if (!pc_sel51 && ((selectslice_papercuts ===
                        2'b1))) begin
                            workunit2 <= (workunit2_papercuts - ((pc_sel75 ? ((((pc_sel77 ? (((pc_sel79 ? (workunit1_papercuts) :(workunit1_papercuts << 4)))) :(pc_sel78 ? ( ((pc_sel80 ? (workunit1_papercuts) :(workunit1_papercuts >> 5)))) :(((pc_sel79 ? (workunit1_papercuts) :(workunit1_papercuts << 4))) ^ ((pc_sel80 ? (workunit1_papercuts) :(workunit1_papercuts >> 5))))))) + workunit1_papercuts)) :(pc_sel76 ? ( (sum_papercuts + key_in[95:64])) :((((pc_sel77 ? (((pc_sel79 ? (workunit1_papercuts) :(workunit1_papercuts << 4)))) :(pc_sel78 ? ( ((pc_sel80 ? (workunit1_papercuts) :(workunit1_papercuts >> 5)))) :(((pc_sel79 ? (workunit1_papercuts) :(workunit1_papercuts << 4))) ^ ((pc_sel80 ? (workunit1_papercuts) :(workunit1_papercuts >> 5))))))) + workunit1_papercuts) ^ (sum_papercuts + key_in[95:64]))))));
                        end else if (!pc_sel52 && ((selectslice_papercuts ===
                        2'b10))) begin
                            workunit2 <= (workunit2_papercuts - ((pc_sel81 ? ((((pc_sel83 ? (((pc_sel85 ? (workunit1_papercuts) :(workunit1_papercuts << 4)))) :(pc_sel84 ? ( ((pc_sel86 ? (workunit1_papercuts) :(workunit1_papercuts >> 5)))) :(((pc_sel85 ? (workunit1_papercuts) :(workunit1_papercuts << 4))) ^ ((pc_sel86 ? (workunit1_papercuts) :(workunit1_papercuts >> 5))))))) + workunit1_papercuts)) :(pc_sel82 ? ( (sum_papercuts + key_in[63:32])) :((((pc_sel83 ? (((pc_sel85 ? (workunit1_papercuts) :(workunit1_papercuts << 4)))) :(pc_sel84 ? ( ((pc_sel86 ? (workunit1_papercuts) :(workunit1_papercuts >> 5)))) :(((pc_sel85 ? (workunit1_papercuts) :(workunit1_papercuts << 4))) ^ ((pc_sel86 ? (workunit1_papercuts) :(workunit1_papercuts >> 5))))))) + workunit1_papercuts) ^ (sum_papercuts + key_in[63:32]))))));
                        end else if (!pc_sel53 && ((selectslice_papercuts ===
                        2'b11))) begin
                            workunit2 <= (workunit2_papercuts - ((pc_sel87 ? ((((pc_sel89 ? (((pc_sel91 ? (workunit1_papercuts) :(workunit1_papercuts << 4)))) :(pc_sel90 ? ( ((pc_sel92 ? (workunit1_papercuts) :(workunit1_papercuts >> 5)))) :(((pc_sel91 ? (workunit1_papercuts) :(workunit1_papercuts << 4))) ^ ((pc_sel92 ? (workunit1_papercuts) :(workunit1_papercuts >> 5))))))) + workunit1_papercuts)) :(pc_sel88 ? ( (sum_papercuts + key_in[31:0])) :((((pc_sel89 ? (((pc_sel91 ? (workunit1_papercuts) :(workunit1_papercuts << 4)))) :(pc_sel90 ? ( ((pc_sel92 ? (workunit1_papercuts) :(workunit1_papercuts >> 5)))) :(((pc_sel91 ? (workunit1_papercuts) :(workunit1_papercuts << 4))) ^ ((pc_sel92 ? (workunit1_papercuts) :(workunit1_papercuts >> 5))))))) + workunit1_papercuts) ^ (sum_papercuts + key_in[31:0]))))));
                        end else begin
                            workunit2 <= 32'd0;
                        end
                end else if (!pc_sel39 && ((state_papercuts ===
                8'd7))) begin
                    sum <= (sum_papercuts - delta_papercuts);
                end else if (!pc_sel40 && ((state_papercuts ===
                8'd8))) begin
                    selectslice <= ((pc_sel93 ? (sum_papercuts) :(pc_sel94 ? ( 32'd3) :(sum_papercuts & 32'd3))));
                end else if (!pc_sel41 && ((state_papercuts ===
                8'd9))) begin if (!pc_sel54 && ((selectslice_papercuts ===
                        2'b0))) begin
                            workunit1 <= (workunit1_papercuts - ((pc_sel95 ? ((((pc_sel97 ? (((pc_sel99 ? (workunit2_papercuts) :(workunit2_papercuts << 4)))) :(pc_sel98 ? ( ((pc_sel100 ? (workunit2_papercuts) :(workunit2_papercuts >> 5)))) :(((pc_sel99 ? (workunit2_papercuts) :(workunit2_papercuts << 4))) ^ ((pc_sel100 ? (workunit2_papercuts) :(workunit2_papercuts >> 5))))))) + workunit2_papercuts)) :(pc_sel96 ? ( (sum_papercuts + key_in[127:96])) :((((pc_sel97 ? (((pc_sel99 ? (workunit2_papercuts) :(workunit2_papercuts << 4)))) :(pc_sel98 ? ( ((pc_sel100 ? (workunit2_papercuts) :(workunit2_papercuts >> 5)))) :(((pc_sel99 ? (workunit2_papercuts) :(workunit2_papercuts << 4))) ^ ((pc_sel100 ? (workunit2_papercuts) :(workunit2_papercuts >> 5))))))) + workunit2_papercuts) ^ (sum_papercuts + key_in[127:96]))))));
                        end else if (!pc_sel55 && ((selectslice_papercuts ===
                        2'b1))) begin
                            workunit1 <= (workunit1_papercuts - ((pc_sel101 ? ((((pc_sel103 ? (((pc_sel105 ? (workunit2_papercuts) :(workunit2_papercuts << 4)))) :(pc_sel104 ? ( ((pc_sel106 ? (workunit2_papercuts) :(workunit2_papercuts >> 5)))) :(((pc_sel105 ? (workunit2_papercuts) :(workunit2_papercuts << 4))) ^ ((pc_sel106 ? (workunit2_papercuts) :(workunit2_papercuts >> 5))))))) + workunit2_papercuts)) :(pc_sel102 ? ( (sum_papercuts + key_in[95:64])) :((((pc_sel103 ? (((pc_sel105 ? (workunit2_papercuts) :(workunit2_papercuts << 4)))) :(pc_sel104 ? ( ((pc_sel106 ? (workunit2_papercuts) :(workunit2_papercuts >> 5)))) :(((pc_sel105 ? (workunit2_papercuts) :(workunit2_papercuts << 4))) ^ ((pc_sel106 ? (workunit2_papercuts) :(workunit2_papercuts >> 5))))))) + workunit2_papercuts) ^ (sum_papercuts + key_in[95:64]))))));
                        end else if (!pc_sel56 && ((selectslice_papercuts ===
                        2'b10))) begin
                            workunit1 <= (workunit1_papercuts - ((pc_sel107 ? ((((pc_sel109 ? (((pc_sel111 ? (workunit2_papercuts) :(workunit2_papercuts << 4)))) :(pc_sel110 ? ( ((pc_sel112 ? (workunit2_papercuts) :(workunit2_papercuts >> 5)))) :(((pc_sel111 ? (workunit2_papercuts) :(workunit2_papercuts << 4))) ^ ((pc_sel112 ? (workunit2_papercuts) :(workunit2_papercuts >> 5))))))) + workunit2_papercuts)) :(pc_sel108 ? ( (sum_papercuts + key_in[63:32])) :((((pc_sel109 ? (((pc_sel111 ? (workunit2_papercuts) :(workunit2_papercuts << 4)))) :(pc_sel110 ? ( ((pc_sel112 ? (workunit2_papercuts) :(workunit2_papercuts >> 5)))) :(((pc_sel111 ? (workunit2_papercuts) :(workunit2_papercuts << 4))) ^ ((pc_sel112 ? (workunit2_papercuts) :(workunit2_papercuts >> 5))))))) + workunit2_papercuts) ^ (sum_papercuts + key_in[63:32]))))));
                        end else if (!pc_sel57 && ((selectslice_papercuts ===
                        2'b11))) begin
                            workunit1 <= (workunit1_papercuts - ((pc_sel113 ? ((((pc_sel115 ? (((pc_sel117 ? (workunit2_papercuts) :(workunit2_papercuts << 4)))) :(pc_sel116 ? ( ((pc_sel118 ? (workunit2_papercuts) :(workunit2_papercuts >> 5)))) :(((pc_sel117 ? (workunit2_papercuts) :(workunit2_papercuts << 4))) ^ ((pc_sel118 ? (workunit2_papercuts) :(workunit2_papercuts >> 5))))))) + workunit2_papercuts)) :(pc_sel114 ? ( (sum_papercuts + key_in[31:0])) :((((pc_sel115 ? (((pc_sel117 ? (workunit2_papercuts) :(workunit2_papercuts << 4)))) :(pc_sel116 ? ( ((pc_sel118 ? (workunit2_papercuts) :(workunit2_papercuts >> 5)))) :(((pc_sel117 ? (workunit2_papercuts) :(workunit2_papercuts << 4))) ^ ((pc_sel118 ? (workunit2_papercuts) :(workunit2_papercuts >> 5))))))) + workunit2_papercuts) ^ (sum_papercuts + key_in[31:0]))))));
                        end else begin
                            workunit1 <= 32'd0;
                        end
                    x <= (x_papercuts + 1'b1);
                end else if (!pc_sel42 && ((state_papercuts ===
                8'd10))) begin
                    selectslice <= ((pc_sel119 ? (sum_papercuts) :(pc_sel120 ? ( 32'd3) :(sum_papercuts & 32'd3))));
                end else if (!pc_sel43 && ((state_papercuts ===
                8'd11))) begin if (!pc_sel58 && ((selectslice_papercuts ===
                        2'b0))) begin
                            workunit1 <= (workunit1_papercuts + ((pc_sel121 ? ((((pc_sel123 ? (((pc_sel125 ? (workunit2_papercuts) :(workunit2_papercuts << 4)))) :(pc_sel124 ? ( ((pc_sel126 ? (workunit2_papercuts) :(workunit2_papercuts >> 5)))) :(((pc_sel125 ? (workunit2_papercuts) :(workunit2_papercuts << 4))) ^ ((pc_sel126 ? (workunit2_papercuts) :(workunit2_papercuts >> 5))))))) + workunit2_papercuts)) :(pc_sel122 ? ( (sum_papercuts + key_in[127:96])) :((((pc_sel123 ? (((pc_sel125 ? (workunit2_papercuts) :(workunit2_papercuts << 4)))) :(pc_sel124 ? ( ((pc_sel126 ? (workunit2_papercuts) :(workunit2_papercuts >> 5)))) :(((pc_sel125 ? (workunit2_papercuts) :(workunit2_papercuts << 4))) ^ ((pc_sel126 ? (workunit2_papercuts) :(workunit2_papercuts >> 5))))))) + workunit2_papercuts) ^ (sum_papercuts + key_in[127:96]))))));
                        end else if (!pc_sel59 && ((selectslice_papercuts ===
                        2'b1))) begin
                            workunit1 <= (workunit1_papercuts + ((pc_sel127 ? ((((pc_sel129 ? (((pc_sel131 ? (workunit2_papercuts) :(workunit2_papercuts << 4)))) :(pc_sel130 ? ( ((pc_sel132 ? (workunit2_papercuts) :(workunit2_papercuts >> 5)))) :(((pc_sel131 ? (workunit2_papercuts) :(workunit2_papercuts << 4))) ^ ((pc_sel132 ? (workunit2_papercuts) :(workunit2_papercuts >> 5))))))) + workunit2_papercuts)) :(pc_sel128 ? ( (sum_papercuts + key_in[95:64])) :((((pc_sel129 ? (((pc_sel131 ? (workunit2_papercuts) :(workunit2_papercuts << 4)))) :(pc_sel130 ? ( ((pc_sel132 ? (workunit2_papercuts) :(workunit2_papercuts >> 5)))) :(((pc_sel131 ? (workunit2_papercuts) :(workunit2_papercuts << 4))) ^ ((pc_sel132 ? (workunit2_papercuts) :(workunit2_papercuts >> 5))))))) + workunit2_papercuts) ^ (sum_papercuts + key_in[95:64]))))));
                        end else if (!pc_sel60 && ((selectslice_papercuts ===
                        2'b10))) begin
                            workunit1 <= (workunit1_papercuts + ((pc_sel133 ? ((((pc_sel135 ? (((pc_sel137 ? (workunit2_papercuts) :(workunit2_papercuts << 4)))) :(pc_sel136 ? ( ((pc_sel138 ? (workunit2_papercuts) :(workunit2_papercuts >> 5)))) :(((pc_sel137 ? (workunit2_papercuts) :(workunit2_papercuts << 4))) ^ ((pc_sel138 ? (workunit2_papercuts) :(workunit2_papercuts >> 5))))))) + workunit2_papercuts)) :(pc_sel134 ? ( (sum_papercuts + key_in[63:32])) :((((pc_sel135 ? (((pc_sel137 ? (workunit2_papercuts) :(workunit2_papercuts << 4)))) :(pc_sel136 ? ( ((pc_sel138 ? (workunit2_papercuts) :(workunit2_papercuts >> 5)))) :(((pc_sel137 ? (workunit2_papercuts) :(workunit2_papercuts << 4))) ^ ((pc_sel138 ? (workunit2_papercuts) :(workunit2_papercuts >> 5))))))) + workunit2_papercuts) ^ (sum_papercuts + key_in[63:32]))))));
                        end else if (!pc_sel61 && ((selectslice_papercuts ===
                        2'b11))) begin
                            workunit1 <= (workunit1_papercuts + ((pc_sel139 ? ((((pc_sel141 ? (((pc_sel143 ? (workunit2_papercuts) :(workunit2_papercuts << 4)))) :(pc_sel142 ? ( ((pc_sel144 ? (workunit2_papercuts) :(workunit2_papercuts >> 5)))) :(((pc_sel143 ? (workunit2_papercuts) :(workunit2_papercuts << 4))) ^ ((pc_sel144 ? (workunit2_papercuts) :(workunit2_papercuts >> 5))))))) + workunit2_papercuts)) :(pc_sel140 ? ( (sum_papercuts + key_in[31:0])) :((((pc_sel141 ? (((pc_sel143 ? (workunit2_papercuts) :(workunit2_papercuts << 4)))) :(pc_sel142 ? ( ((pc_sel144 ? (workunit2_papercuts) :(workunit2_papercuts >> 5)))) :(((pc_sel143 ? (workunit2_papercuts) :(workunit2_papercuts << 4))) ^ ((pc_sel144 ? (workunit2_papercuts) :(workunit2_papercuts >> 5))))))) + workunit2_papercuts) ^ (sum_papercuts + key_in[31:0]))))));
                        end else begin
                            workunit1 <= 32'd0;
                        end
                end else if (!pc_sel44 && ((state_papercuts ===
                8'd12))) begin
                    sum <= (sum_papercuts + delta_papercuts);
                end else if (!pc_sel45 && ((state_papercuts ===
                8'd13))) begin
                    selectslice <= ((pc_sel145 ? (((pc_sel147 ? (sum_papercuts) :(sum_papercuts >> 32'd11)))) :(pc_sel146 ? ( 32'd3) :(((pc_sel147 ? (sum_papercuts) :(sum_papercuts >> 32'd11))) & 32'd3))));
                end else if (!pc_sel46 && ((state_papercuts ===
                8'd14))) begin if (!pc_sel62 && ((selectslice_papercuts ===
                        2'b0))) begin
                            workunit2 <= (workunit2_papercuts + ((pc_sel148 ? ((((pc_sel150 ? (((pc_sel152 ? (workunit1_papercuts) :(workunit1_papercuts << 4)))) :(pc_sel151 ? ( ((pc_sel153 ? (workunit1_papercuts) :(workunit1_papercuts >> 5)))) :(((pc_sel152 ? (workunit1_papercuts) :(workunit1_papercuts << 4))) ^ ((pc_sel153 ? (workunit1_papercuts) :(workunit1_papercuts >> 5))))))) + workunit1_papercuts)) :(pc_sel149 ? ( (sum_papercuts + key_in[127:96])) :((((pc_sel150 ? (((pc_sel152 ? (workunit1_papercuts) :(workunit1_papercuts << 4)))) :(pc_sel151 ? ( ((pc_sel153 ? (workunit1_papercuts) :(workunit1_papercuts >> 5)))) :(((pc_sel152 ? (workunit1_papercuts) :(workunit1_papercuts << 4))) ^ ((pc_sel153 ? (workunit1_papercuts) :(workunit1_papercuts >> 5))))))) + workunit1_papercuts) ^ (sum_papercuts + key_in[127:96]))))));
                        end else if (!pc_sel63 && ((selectslice_papercuts ===
                        2'b1))) begin
                            workunit2 <= (workunit2_papercuts + ((pc_sel154 ? ((((pc_sel156 ? (((pc_sel158 ? (workunit1_papercuts) :(workunit1_papercuts << 4)))) :(pc_sel157 ? ( ((pc_sel159 ? (workunit1_papercuts) :(workunit1_papercuts >> 5)))) :(((pc_sel158 ? (workunit1_papercuts) :(workunit1_papercuts << 4))) ^ ((pc_sel159 ? (workunit1_papercuts) :(workunit1_papercuts >> 5))))))) + workunit1_papercuts)) :(pc_sel155 ? ( (sum_papercuts + key_in[95:64])) :((((pc_sel156 ? (((pc_sel158 ? (workunit1_papercuts) :(workunit1_papercuts << 4)))) :(pc_sel157 ? ( ((pc_sel159 ? (workunit1_papercuts) :(workunit1_papercuts >> 5)))) :(((pc_sel158 ? (workunit1_papercuts) :(workunit1_papercuts << 4))) ^ ((pc_sel159 ? (workunit1_papercuts) :(workunit1_papercuts >> 5))))))) + workunit1_papercuts) ^ (sum_papercuts + key_in[95:64]))))));
                        end else if (!pc_sel64 && ((selectslice_papercuts ===
                        2'b10))) begin
                            workunit2 <= (workunit2_papercuts + ((pc_sel160 ? ((((pc_sel162 ? (((pc_sel164 ? (workunit1_papercuts) :(workunit1_papercuts << 4)))) :(pc_sel163 ? ( ((pc_sel165 ? (workunit1_papercuts) :(workunit1_papercuts >> 5)))) :(((pc_sel164 ? (workunit1_papercuts) :(workunit1_papercuts << 4))) ^ ((pc_sel165 ? (workunit1_papercuts) :(workunit1_papercuts >> 5))))))) + workunit1_papercuts)) :(pc_sel161 ? ( (sum_papercuts + key_in[63:32])) :((((pc_sel162 ? (((pc_sel164 ? (workunit1_papercuts) :(workunit1_papercuts << 4)))) :(pc_sel163 ? ( ((pc_sel165 ? (workunit1_papercuts) :(workunit1_papercuts >> 5)))) :(((pc_sel164 ? (workunit1_papercuts) :(workunit1_papercuts << 4))) ^ ((pc_sel165 ? (workunit1_papercuts) :(workunit1_papercuts >> 5))))))) + workunit1_papercuts) ^ (sum_papercuts + key_in[63:32]))))));
                        end else if (!pc_sel65 && ((selectslice_papercuts ===
                        2'b11))) begin
                            workunit2 <= (workunit2_papercuts + ((pc_sel166 ? ((((pc_sel168 ? (((pc_sel170 ? (workunit1_papercuts) :(workunit1_papercuts << 4)))) :(pc_sel169 ? ( ((pc_sel171 ? (workunit1_papercuts) :(workunit1_papercuts >> 5)))) :(((pc_sel170 ? (workunit1_papercuts) :(workunit1_papercuts << 4))) ^ ((pc_sel171 ? (workunit1_papercuts) :(workunit1_papercuts >> 5))))))) + workunit1_papercuts)) :(pc_sel167 ? ( (sum_papercuts + key_in[31:0])) :((((pc_sel168 ? (((pc_sel170 ? (workunit1_papercuts) :(workunit1_papercuts << 4)))) :(pc_sel169 ? ( ((pc_sel171 ? (workunit1_papercuts) :(workunit1_papercuts >> 5)))) :(((pc_sel170 ? (workunit1_papercuts) :(workunit1_papercuts << 4))) ^ ((pc_sel171 ? (workunit1_papercuts) :(workunit1_papercuts >> 5))))))) + workunit1_papercuts) ^ (sum_papercuts + key_in[31:0]))))));
                        end else begin
                            workunit2 <= 32'd0;
                        end
                    x <= (x_papercuts + 1'b1);
                end else if (!pc_sel47 && ((state_papercuts ===
                8'd15))) begin
                end else if (!pc_sel48 && ((state_papercuts ===
                8'd16))) begin
                    data_out1 <= workunit1_papercuts;
                    data_out2 <= workunit2_papercuts;
                end else if (!pc_sel49 && ((state_papercuts ===
                8'd17))) begin
                    all_done <= 1'b1;
                end else begin
                    data_out1 <= 32'd0;
                    data_out2 <= 32'd0;
                end
        end
    end
endmodule