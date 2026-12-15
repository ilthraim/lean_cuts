module ca_prng_muxed (
    input logic clk,
    input logic reset_n,
    input logic[31:0] init_pattern_data,
    input logic load_init_pattern,
    input logic next_pattern,
    input logic[7:0] update_rule,
    input logic load_update_rule,
    output logic[31:0] prng_data,input logic pc_sel0, pc_sel1, pc_sel2, pc_sel3, pc_sel4, pc_sel5, pc_sel6, pc_sel7, pc_sel8, pc_sel9, pc_sel10, pc_sel11, pc_sel12, pc_sel13, pc_sel14, pc_sel15, pc_sel16, pc_sel17
);
    reg[31:0] ca_state_reg;
    reg [31:0] ca_state_reg_papercuts;
    assign ca_state_reg_papercuts = {(pc_sel10 ? 1'b0 : ca_state_reg[31]), ca_state_reg[30:0]};
    reg[31:0] ca_state_new;
    reg ca_state_we;
    reg[7:0] update_rule_reg;
    reg [7:0] update_rule_reg_papercuts;
    assign update_rule_reg_papercuts = {(pc_sel12 ? 1'b0 : update_rule_reg[7]), update_rule_reg[6:0]};
    reg[31:0] tmp_ca_state_new;
    assign prng_data = ca_state_reg_papercuts;
    always @(posedge clk) begin
        if ((pc_sel1 || (!pc_sel0 && (!(reset_n))))) begin
            update_rule_reg <= 8'd30;
            ca_state_reg <= 32'd0;
        end
        else begin
            if ((pc_sel3 || (!pc_sel2 && (load_update_rule)))) begin
                update_rule_reg <= update_rule;
            end
            if ((pc_sel5 || (!pc_sel4 && (ca_state_we)))) begin
                ca_state_reg <= ca_state_new;
            end
        end
    end
    always @* begin
        case ({ca_state_reg_papercuts[31], ca_state_reg_papercuts[0], ca_state_reg_papercuts[1]})
            0: begin
                tmp_ca_state_new[0] = update_rule_reg_papercuts[0];
            end
            1: begin
                tmp_ca_state_new[0] = update_rule_reg_papercuts[1];
            end
            2: begin
                tmp_ca_state_new[0] = update_rule_reg_papercuts[2];
            end
            3: begin
                tmp_ca_state_new[0] = update_rule_reg_papercuts[3];
            end
            4: begin
                tmp_ca_state_new[0] = update_rule_reg_papercuts[4];
            end
            5: begin
                tmp_ca_state_new[0] = update_rule_reg_papercuts[5];
            end
            6: begin
                tmp_ca_state_new[0] = update_rule_reg_papercuts[6];
            end
            7: begin
                tmp_ca_state_new[0] = update_rule_reg_papercuts[7];
            end
        endcase
        case ({ca_state_reg_papercuts[0], ca_state_reg_papercuts[1], ca_state_reg_papercuts[2]})
            0: begin
                tmp_ca_state_new[1] = update_rule_reg_papercuts[0];
            end
            1: begin
                tmp_ca_state_new[1] = update_rule_reg_papercuts[1];
            end
            2: begin
                tmp_ca_state_new[1] = update_rule_reg_papercuts[2];
            end
            3: begin
                tmp_ca_state_new[1] = update_rule_reg_papercuts[3];
            end
            4: begin
                tmp_ca_state_new[1] = update_rule_reg_papercuts[4];
            end
            5: begin
                tmp_ca_state_new[1] = update_rule_reg_papercuts[5];
            end
            6: begin
                tmp_ca_state_new[1] = update_rule_reg_papercuts[6];
            end
            7: begin
                tmp_ca_state_new[1] = update_rule_reg_papercuts[7];
            end
        endcase
        case ({ca_state_reg_papercuts[1], ca_state_reg_papercuts[2], ca_state_reg_papercuts[3]})
            0: begin
                tmp_ca_state_new[2] = update_rule_reg_papercuts[0];
            end
            1: begin
                tmp_ca_state_new[2] = update_rule_reg_papercuts[1];
            end
            2: begin
                tmp_ca_state_new[2] = update_rule_reg_papercuts[2];
            end
            3: begin
                tmp_ca_state_new[2] = update_rule_reg_papercuts[3];
            end
            4: begin
                tmp_ca_state_new[2] = update_rule_reg_papercuts[4];
            end
            5: begin
                tmp_ca_state_new[2] = update_rule_reg_papercuts[5];
            end
            6: begin
                tmp_ca_state_new[2] = update_rule_reg_papercuts[6];
            end
            7: begin
                tmp_ca_state_new[2] = update_rule_reg_papercuts[7];
            end
        endcase
        case ({ca_state_reg_papercuts[2], ca_state_reg_papercuts[3], ca_state_reg_papercuts[4]})
            0: begin
                tmp_ca_state_new[3] = update_rule_reg_papercuts[0];
            end
            1: begin
                tmp_ca_state_new[3] = update_rule_reg_papercuts[1];
            end
            2: begin
                tmp_ca_state_new[3] = update_rule_reg_papercuts[2];
            end
            3: begin
                tmp_ca_state_new[3] = update_rule_reg_papercuts[3];
            end
            4: begin
                tmp_ca_state_new[3] = update_rule_reg_papercuts[4];
            end
            5: begin
                tmp_ca_state_new[3] = update_rule_reg_papercuts[5];
            end
            6: begin
                tmp_ca_state_new[3] = update_rule_reg_papercuts[6];
            end
            7: begin
                tmp_ca_state_new[3] = update_rule_reg_papercuts[7];
            end
        endcase
        case ({ca_state_reg_papercuts[3], ca_state_reg_papercuts[4], ca_state_reg_papercuts[5]})
            0: begin
                tmp_ca_state_new[4] = update_rule_reg_papercuts[0];
            end
            1: begin
                tmp_ca_state_new[4] = update_rule_reg_papercuts[1];
            end
            2: begin
                tmp_ca_state_new[4] = update_rule_reg_papercuts[2];
            end
            3: begin
                tmp_ca_state_new[4] = update_rule_reg_papercuts[3];
            end
            4: begin
                tmp_ca_state_new[4] = update_rule_reg_papercuts[4];
            end
            5: begin
                tmp_ca_state_new[4] = update_rule_reg_papercuts[5];
            end
            6: begin
                tmp_ca_state_new[4] = update_rule_reg_papercuts[6];
            end
            7: begin
                tmp_ca_state_new[4] = update_rule_reg_papercuts[7];
            end
        endcase
        case ({ca_state_reg_papercuts[4], ca_state_reg_papercuts[5], ca_state_reg_papercuts[6]})
            0: begin
                tmp_ca_state_new[5] = update_rule_reg_papercuts[0];
            end
            1: begin
                tmp_ca_state_new[5] = update_rule_reg_papercuts[1];
            end
            2: begin
                tmp_ca_state_new[5] = update_rule_reg_papercuts[2];
            end
            3: begin
                tmp_ca_state_new[5] = update_rule_reg_papercuts[3];
            end
            4: begin
                tmp_ca_state_new[5] = update_rule_reg_papercuts[4];
            end
            5: begin
                tmp_ca_state_new[5] = update_rule_reg_papercuts[5];
            end
            6: begin
                tmp_ca_state_new[5] = update_rule_reg_papercuts[6];
            end
            7: begin
                tmp_ca_state_new[5] = update_rule_reg_papercuts[7];
            end
        endcase
        case ({ca_state_reg_papercuts[5], ca_state_reg_papercuts[6], ca_state_reg_papercuts[7]})
            0: begin
                tmp_ca_state_new[6] = update_rule_reg_papercuts[0];
            end
            1: begin
                tmp_ca_state_new[6] = update_rule_reg_papercuts[1];
            end
            2: begin
                tmp_ca_state_new[6] = update_rule_reg_papercuts[2];
            end
            3: begin
                tmp_ca_state_new[6] = update_rule_reg_papercuts[3];
            end
            4: begin
                tmp_ca_state_new[6] = update_rule_reg_papercuts[4];
            end
            5: begin
                tmp_ca_state_new[6] = update_rule_reg_papercuts[5];
            end
            6: begin
                tmp_ca_state_new[6] = update_rule_reg_papercuts[6];
            end
            7: begin
                tmp_ca_state_new[6] = update_rule_reg_papercuts[7];
            end
        endcase
        case ({ca_state_reg_papercuts[6], ca_state_reg_papercuts[7], ca_state_reg_papercuts[8]})
            0: begin
                tmp_ca_state_new[7] = update_rule_reg_papercuts[0];
            end
            1: begin
                tmp_ca_state_new[7] = update_rule_reg_papercuts[1];
            end
            2: begin
                tmp_ca_state_new[7] = update_rule_reg_papercuts[2];
            end
            3: begin
                tmp_ca_state_new[7] = update_rule_reg_papercuts[3];
            end
            4: begin
                tmp_ca_state_new[7] = update_rule_reg_papercuts[4];
            end
            5: begin
                tmp_ca_state_new[7] = update_rule_reg_papercuts[5];
            end
            6: begin
                tmp_ca_state_new[7] = update_rule_reg_papercuts[6];
            end
            7: begin
                tmp_ca_state_new[7] = update_rule_reg_papercuts[7];
            end
        endcase
        case ({ca_state_reg_papercuts[7], ca_state_reg_papercuts[8], ca_state_reg_papercuts[9]})
            0: begin
                tmp_ca_state_new[8] = update_rule_reg_papercuts[0];
            end
            1: begin
                tmp_ca_state_new[8] = update_rule_reg_papercuts[1];
            end
            2: begin
                tmp_ca_state_new[8] = update_rule_reg_papercuts[2];
            end
            3: begin
                tmp_ca_state_new[8] = update_rule_reg_papercuts[3];
            end
            4: begin
                tmp_ca_state_new[8] = update_rule_reg_papercuts[4];
            end
            5: begin
                tmp_ca_state_new[8] = update_rule_reg_papercuts[5];
            end
            6: begin
                tmp_ca_state_new[8] = update_rule_reg_papercuts[6];
            end
            7: begin
                tmp_ca_state_new[8] = update_rule_reg_papercuts[7];
            end
        endcase
        case ({ca_state_reg_papercuts[8], ca_state_reg_papercuts[9], ca_state_reg_papercuts[10]})
            0: begin
                tmp_ca_state_new[9] = update_rule_reg_papercuts[0];
            end
            1: begin
                tmp_ca_state_new[9] = update_rule_reg_papercuts[1];
            end
            2: begin
                tmp_ca_state_new[9] = update_rule_reg_papercuts[2];
            end
            3: begin
                tmp_ca_state_new[9] = update_rule_reg_papercuts[3];
            end
            4: begin
                tmp_ca_state_new[9] = update_rule_reg_papercuts[4];
            end
            5: begin
                tmp_ca_state_new[9] = update_rule_reg_papercuts[5];
            end
            6: begin
                tmp_ca_state_new[9] = update_rule_reg_papercuts[6];
            end
            7: begin
                tmp_ca_state_new[9] = update_rule_reg_papercuts[7];
            end
        endcase
        case ({ca_state_reg_papercuts[9], ca_state_reg_papercuts[10], ca_state_reg_papercuts[11]})
            0: begin
                tmp_ca_state_new[10] = update_rule_reg_papercuts[0];
            end
            1: begin
                tmp_ca_state_new[10] = update_rule_reg_papercuts[1];
            end
            2: begin
                tmp_ca_state_new[10] = update_rule_reg_papercuts[2];
            end
            3: begin
                tmp_ca_state_new[10] = update_rule_reg_papercuts[3];
            end
            4: begin
                tmp_ca_state_new[10] = update_rule_reg_papercuts[4];
            end
            5: begin
                tmp_ca_state_new[10] = update_rule_reg_papercuts[5];
            end
            6: begin
                tmp_ca_state_new[10] = update_rule_reg_papercuts[6];
            end
            7: begin
                tmp_ca_state_new[10] = update_rule_reg_papercuts[7];
            end
        endcase
        case ({ca_state_reg_papercuts[10], ca_state_reg_papercuts[11], ca_state_reg_papercuts[12]})
            0: begin
                tmp_ca_state_new[11] = update_rule_reg_papercuts[0];
            end
            1: begin
                tmp_ca_state_new[11] = update_rule_reg_papercuts[1];
            end
            2: begin
                tmp_ca_state_new[11] = update_rule_reg_papercuts[2];
            end
            3: begin
                tmp_ca_state_new[11] = update_rule_reg_papercuts[3];
            end
            4: begin
                tmp_ca_state_new[11] = update_rule_reg_papercuts[4];
            end
            5: begin
                tmp_ca_state_new[11] = update_rule_reg_papercuts[5];
            end
            6: begin
                tmp_ca_state_new[11] = update_rule_reg_papercuts[6];
            end
            7: begin
                tmp_ca_state_new[11] = update_rule_reg_papercuts[7];
            end
        endcase
        case ({ca_state_reg_papercuts[11], ca_state_reg_papercuts[12], ca_state_reg_papercuts[13]})
            0: begin
                tmp_ca_state_new[12] = update_rule_reg_papercuts[0];
            end
            1: begin
                tmp_ca_state_new[12] = update_rule_reg_papercuts[1];
            end
            2: begin
                tmp_ca_state_new[12] = update_rule_reg_papercuts[2];
            end
            3: begin
                tmp_ca_state_new[12] = update_rule_reg_papercuts[3];
            end
            4: begin
                tmp_ca_state_new[12] = update_rule_reg_papercuts[4];
            end
            5: begin
                tmp_ca_state_new[12] = update_rule_reg_papercuts[5];
            end
            6: begin
                tmp_ca_state_new[12] = update_rule_reg_papercuts[6];
            end
            7: begin
                tmp_ca_state_new[12] = update_rule_reg_papercuts[7];
            end
        endcase
        case ({ca_state_reg_papercuts[12], ca_state_reg_papercuts[13], ca_state_reg_papercuts[14]})
            0: begin
                tmp_ca_state_new[13] = update_rule_reg_papercuts[0];
            end
            1: begin
                tmp_ca_state_new[13] = update_rule_reg_papercuts[1];
            end
            2: begin
                tmp_ca_state_new[13] = update_rule_reg_papercuts[2];
            end
            3: begin
                tmp_ca_state_new[13] = update_rule_reg_papercuts[3];
            end
            4: begin
                tmp_ca_state_new[13] = update_rule_reg_papercuts[4];
            end
            5: begin
                tmp_ca_state_new[13] = update_rule_reg_papercuts[5];
            end
            6: begin
                tmp_ca_state_new[13] = update_rule_reg_papercuts[6];
            end
            7: begin
                tmp_ca_state_new[13] = update_rule_reg_papercuts[7];
            end
        endcase
        case ({ca_state_reg_papercuts[13], ca_state_reg_papercuts[14], ca_state_reg_papercuts[15]})
            0: begin
                tmp_ca_state_new[14] = update_rule_reg_papercuts[0];
            end
            1: begin
                tmp_ca_state_new[14] = update_rule_reg_papercuts[1];
            end
            2: begin
                tmp_ca_state_new[14] = update_rule_reg_papercuts[2];
            end
            3: begin
                tmp_ca_state_new[14] = update_rule_reg_papercuts[3];
            end
            4: begin
                tmp_ca_state_new[14] = update_rule_reg_papercuts[4];
            end
            5: begin
                tmp_ca_state_new[14] = update_rule_reg_papercuts[5];
            end
            6: begin
                tmp_ca_state_new[14] = update_rule_reg_papercuts[6];
            end
            7: begin
                tmp_ca_state_new[14] = update_rule_reg_papercuts[7];
            end
        endcase
        case ({ca_state_reg_papercuts[14], ca_state_reg_papercuts[15], ca_state_reg_papercuts[16]})
            0: begin
                tmp_ca_state_new[15] = update_rule_reg_papercuts[0];
            end
            1: begin
                tmp_ca_state_new[15] = update_rule_reg_papercuts[1];
            end
            2: begin
                tmp_ca_state_new[15] = update_rule_reg_papercuts[2];
            end
            3: begin
                tmp_ca_state_new[15] = update_rule_reg_papercuts[3];
            end
            4: begin
                tmp_ca_state_new[15] = update_rule_reg_papercuts[4];
            end
            5: begin
                tmp_ca_state_new[15] = update_rule_reg_papercuts[5];
            end
            6: begin
                tmp_ca_state_new[15] = update_rule_reg_papercuts[6];
            end
            7: begin
                tmp_ca_state_new[15] = update_rule_reg_papercuts[7];
            end
        endcase
        case ({ca_state_reg_papercuts[15], ca_state_reg_papercuts[16], ca_state_reg_papercuts[17]})
            0: begin
                tmp_ca_state_new[16] = update_rule_reg_papercuts[0];
            end
            1: begin
                tmp_ca_state_new[16] = update_rule_reg_papercuts[1];
            end
            2: begin
                tmp_ca_state_new[16] = update_rule_reg_papercuts[2];
            end
            3: begin
                tmp_ca_state_new[16] = update_rule_reg_papercuts[3];
            end
            4: begin
                tmp_ca_state_new[16] = update_rule_reg_papercuts[4];
            end
            5: begin
                tmp_ca_state_new[16] = update_rule_reg_papercuts[5];
            end
            6: begin
                tmp_ca_state_new[16] = update_rule_reg_papercuts[6];
            end
            7: begin
                tmp_ca_state_new[16] = update_rule_reg_papercuts[7];
            end
        endcase
        case ({ca_state_reg_papercuts[16], ca_state_reg_papercuts[17], ca_state_reg_papercuts[18]})
            0: begin
                tmp_ca_state_new[17] = update_rule_reg_papercuts[0];
            end
            1: begin
                tmp_ca_state_new[17] = update_rule_reg_papercuts[1];
            end
            2: begin
                tmp_ca_state_new[17] = update_rule_reg_papercuts[2];
            end
            3: begin
                tmp_ca_state_new[17] = update_rule_reg_papercuts[3];
            end
            4: begin
                tmp_ca_state_new[17] = update_rule_reg_papercuts[4];
            end
            5: begin
                tmp_ca_state_new[17] = update_rule_reg_papercuts[5];
            end
            6: begin
                tmp_ca_state_new[17] = update_rule_reg_papercuts[6];
            end
            7: begin
                tmp_ca_state_new[17] = update_rule_reg_papercuts[7];
            end
        endcase
        case ({ca_state_reg_papercuts[17], ca_state_reg_papercuts[18], ca_state_reg_papercuts[19]})
            0: begin
                tmp_ca_state_new[18] = update_rule_reg_papercuts[0];
            end
            1: begin
                tmp_ca_state_new[18] = update_rule_reg_papercuts[1];
            end
            2: begin
                tmp_ca_state_new[18] = update_rule_reg_papercuts[2];
            end
            3: begin
                tmp_ca_state_new[18] = update_rule_reg_papercuts[3];
            end
            4: begin
                tmp_ca_state_new[18] = update_rule_reg_papercuts[4];
            end
            5: begin
                tmp_ca_state_new[18] = update_rule_reg_papercuts[5];
            end
            6: begin
                tmp_ca_state_new[18] = update_rule_reg_papercuts[6];
            end
            7: begin
                tmp_ca_state_new[18] = update_rule_reg_papercuts[7];
            end
        endcase
        case ({ca_state_reg_papercuts[18], ca_state_reg_papercuts[19], ca_state_reg_papercuts[20]})
            0: begin
                tmp_ca_state_new[19] = update_rule_reg_papercuts[0];
            end
            1: begin
                tmp_ca_state_new[19] = update_rule_reg_papercuts[1];
            end
            2: begin
                tmp_ca_state_new[19] = update_rule_reg_papercuts[2];
            end
            3: begin
                tmp_ca_state_new[19] = update_rule_reg_papercuts[3];
            end
            4: begin
                tmp_ca_state_new[19] = update_rule_reg_papercuts[4];
            end
            5: begin
                tmp_ca_state_new[19] = update_rule_reg_papercuts[5];
            end
            6: begin
                tmp_ca_state_new[19] = update_rule_reg_papercuts[6];
            end
            7: begin
                tmp_ca_state_new[19] = update_rule_reg_papercuts[7];
            end
        endcase
        case ({ca_state_reg_papercuts[19], ca_state_reg_papercuts[20], ca_state_reg_papercuts[21]})
            0: begin
                tmp_ca_state_new[20] = update_rule_reg_papercuts[0];
            end
            1: begin
                tmp_ca_state_new[20] = update_rule_reg_papercuts[1];
            end
            2: begin
                tmp_ca_state_new[20] = update_rule_reg_papercuts[2];
            end
            3: begin
                tmp_ca_state_new[20] = update_rule_reg_papercuts[3];
            end
            4: begin
                tmp_ca_state_new[20] = update_rule_reg_papercuts[4];
            end
            5: begin
                tmp_ca_state_new[20] = update_rule_reg_papercuts[5];
            end
            6: begin
                tmp_ca_state_new[20] = update_rule_reg_papercuts[6];
            end
            7: begin
                tmp_ca_state_new[20] = update_rule_reg_papercuts[7];
            end
        endcase
        case ({ca_state_reg_papercuts[20], ca_state_reg_papercuts[21], ca_state_reg_papercuts[22]})
            0: begin
                tmp_ca_state_new[21] = update_rule_reg_papercuts[0];
            end
            1: begin
                tmp_ca_state_new[21] = update_rule_reg_papercuts[1];
            end
            2: begin
                tmp_ca_state_new[21] = update_rule_reg_papercuts[2];
            end
            3: begin
                tmp_ca_state_new[21] = update_rule_reg_papercuts[3];
            end
            4: begin
                tmp_ca_state_new[21] = update_rule_reg_papercuts[4];
            end
            5: begin
                tmp_ca_state_new[21] = update_rule_reg_papercuts[5];
            end
            6: begin
                tmp_ca_state_new[21] = update_rule_reg_papercuts[6];
            end
            7: begin
                tmp_ca_state_new[21] = update_rule_reg_papercuts[7];
            end
        endcase
        case ({ca_state_reg_papercuts[21], ca_state_reg_papercuts[22], ca_state_reg_papercuts[23]})
            0: begin
                tmp_ca_state_new[22] = update_rule_reg_papercuts[0];
            end
            1: begin
                tmp_ca_state_new[22] = update_rule_reg_papercuts[1];
            end
            2: begin
                tmp_ca_state_new[22] = update_rule_reg_papercuts[2];
            end
            3: begin
                tmp_ca_state_new[22] = update_rule_reg_papercuts[3];
            end
            4: begin
                tmp_ca_state_new[22] = update_rule_reg_papercuts[4];
            end
            5: begin
                tmp_ca_state_new[22] = update_rule_reg_papercuts[5];
            end
            6: begin
                tmp_ca_state_new[22] = update_rule_reg_papercuts[6];
            end
            7: begin
                tmp_ca_state_new[22] = update_rule_reg_papercuts[7];
            end
        endcase
        case ({ca_state_reg_papercuts[22], ca_state_reg_papercuts[23], ca_state_reg_papercuts[24]})
            0: begin
                tmp_ca_state_new[23] = update_rule_reg_papercuts[0];
            end
            1: begin
                tmp_ca_state_new[23] = update_rule_reg_papercuts[1];
            end
            2: begin
                tmp_ca_state_new[23] = update_rule_reg_papercuts[2];
            end
            3: begin
                tmp_ca_state_new[23] = update_rule_reg_papercuts[3];
            end
            4: begin
                tmp_ca_state_new[23] = update_rule_reg_papercuts[4];
            end
            5: begin
                tmp_ca_state_new[23] = update_rule_reg_papercuts[5];
            end
            6: begin
                tmp_ca_state_new[23] = update_rule_reg_papercuts[6];
            end
            7: begin
                tmp_ca_state_new[23] = update_rule_reg_papercuts[7];
            end
        endcase
        case ({ca_state_reg_papercuts[23], ca_state_reg_papercuts[24], ca_state_reg_papercuts[25]})
            0: begin
                tmp_ca_state_new[24] = update_rule_reg_papercuts[0];
            end
            1: begin
                tmp_ca_state_new[24] = update_rule_reg_papercuts[1];
            end
            2: begin
                tmp_ca_state_new[24] = update_rule_reg_papercuts[2];
            end
            3: begin
                tmp_ca_state_new[24] = update_rule_reg_papercuts[3];
            end
            4: begin
                tmp_ca_state_new[24] = update_rule_reg_papercuts[4];
            end
            5: begin
                tmp_ca_state_new[24] = update_rule_reg_papercuts[5];
            end
            6: begin
                tmp_ca_state_new[24] = update_rule_reg_papercuts[6];
            end
            7: begin
                tmp_ca_state_new[24] = update_rule_reg_papercuts[7];
            end
        endcase
        case ({ca_state_reg_papercuts[24], ca_state_reg_papercuts[25], ca_state_reg_papercuts[26]})
            0: begin
                tmp_ca_state_new[25] = update_rule_reg_papercuts[0];
            end
            1: begin
                tmp_ca_state_new[25] = update_rule_reg_papercuts[1];
            end
            2: begin
                tmp_ca_state_new[25] = update_rule_reg_papercuts[2];
            end
            3: begin
                tmp_ca_state_new[25] = update_rule_reg_papercuts[3];
            end
            4: begin
                tmp_ca_state_new[25] = update_rule_reg_papercuts[4];
            end
            5: begin
                tmp_ca_state_new[25] = update_rule_reg_papercuts[5];
            end
            6: begin
                tmp_ca_state_new[25] = update_rule_reg_papercuts[6];
            end
            7: begin
                tmp_ca_state_new[25] = update_rule_reg_papercuts[7];
            end
        endcase
        case ({ca_state_reg_papercuts[25], ca_state_reg_papercuts[26], ca_state_reg_papercuts[27]})
            0: begin
                tmp_ca_state_new[26] = update_rule_reg_papercuts[0];
            end
            1: begin
                tmp_ca_state_new[26] = update_rule_reg_papercuts[1];
            end
            2: begin
                tmp_ca_state_new[26] = update_rule_reg_papercuts[2];
            end
            3: begin
                tmp_ca_state_new[26] = update_rule_reg_papercuts[3];
            end
            4: begin
                tmp_ca_state_new[26] = update_rule_reg_papercuts[4];
            end
            5: begin
                tmp_ca_state_new[26] = update_rule_reg_papercuts[5];
            end
            6: begin
                tmp_ca_state_new[26] = update_rule_reg_papercuts[6];
            end
            7: begin
                tmp_ca_state_new[26] = update_rule_reg_papercuts[7];
            end
        endcase
        case ({ca_state_reg_papercuts[26], ca_state_reg_papercuts[27], ca_state_reg_papercuts[28]})
            0: begin
                tmp_ca_state_new[27] = update_rule_reg_papercuts[0];
            end
            1: begin
                tmp_ca_state_new[27] = update_rule_reg_papercuts[1];
            end
            2: begin
                tmp_ca_state_new[27] = update_rule_reg_papercuts[2];
            end
            3: begin
                tmp_ca_state_new[27] = update_rule_reg_papercuts[3];
            end
            4: begin
                tmp_ca_state_new[27] = update_rule_reg_papercuts[4];
            end
            5: begin
                tmp_ca_state_new[27] = update_rule_reg_papercuts[5];
            end
            6: begin
                tmp_ca_state_new[27] = update_rule_reg_papercuts[6];
            end
            7: begin
                tmp_ca_state_new[27] = update_rule_reg_papercuts[7];
            end
        endcase
        case ({ca_state_reg_papercuts[27], ca_state_reg_papercuts[28], ca_state_reg_papercuts[29]})
            0: begin
                tmp_ca_state_new[28] = update_rule_reg_papercuts[0];
            end
            1: begin
                tmp_ca_state_new[28] = update_rule_reg_papercuts[1];
            end
            2: begin
                tmp_ca_state_new[28] = update_rule_reg_papercuts[2];
            end
            3: begin
                tmp_ca_state_new[28] = update_rule_reg_papercuts[3];
            end
            4: begin
                tmp_ca_state_new[28] = update_rule_reg_papercuts[4];
            end
            5: begin
                tmp_ca_state_new[28] = update_rule_reg_papercuts[5];
            end
            6: begin
                tmp_ca_state_new[28] = update_rule_reg_papercuts[6];
            end
            7: begin
                tmp_ca_state_new[28] = update_rule_reg_papercuts[7];
            end
        endcase
        case ({ca_state_reg_papercuts[28], ca_state_reg_papercuts[29], ca_state_reg_papercuts[30]})
            0: begin
                tmp_ca_state_new[29] = update_rule_reg_papercuts[0];
            end
            1: begin
                tmp_ca_state_new[29] = update_rule_reg_papercuts[1];
            end
            2: begin
                tmp_ca_state_new[29] = update_rule_reg_papercuts[2];
            end
            3: begin
                tmp_ca_state_new[29] = update_rule_reg_papercuts[3];
            end
            4: begin
                tmp_ca_state_new[29] = update_rule_reg_papercuts[4];
            end
            5: begin
                tmp_ca_state_new[29] = update_rule_reg_papercuts[5];
            end
            6: begin
                tmp_ca_state_new[29] = update_rule_reg_papercuts[6];
            end
            7: begin
                tmp_ca_state_new[29] = update_rule_reg_papercuts[7];
            end
        endcase
        case ({ca_state_reg_papercuts[29], ca_state_reg_papercuts[30], ca_state_reg_papercuts[31]})
            0: begin
                tmp_ca_state_new[30] = update_rule_reg_papercuts[0];
            end
            1: begin
                tmp_ca_state_new[30] = update_rule_reg_papercuts[1];
            end
            2: begin
                tmp_ca_state_new[30] = update_rule_reg_papercuts[2];
            end
            3: begin
                tmp_ca_state_new[30] = update_rule_reg_papercuts[3];
            end
            4: begin
                tmp_ca_state_new[30] = update_rule_reg_papercuts[4];
            end
            5: begin
                tmp_ca_state_new[30] = update_rule_reg_papercuts[5];
            end
            6: begin
                tmp_ca_state_new[30] = update_rule_reg_papercuts[6];
            end
            7: begin
                tmp_ca_state_new[30] = update_rule_reg_papercuts[7];
            end
        endcase
        case ({ca_state_reg_papercuts[30], ca_state_reg_papercuts[31], ca_state_reg_papercuts[0]})
            0: begin
                tmp_ca_state_new[31] = update_rule_reg_papercuts[0];
            end
            1: begin
                tmp_ca_state_new[31] = update_rule_reg_papercuts[1];
            end
            2: begin
                tmp_ca_state_new[31] = update_rule_reg_papercuts[2];
            end
            3: begin
                tmp_ca_state_new[31] = update_rule_reg_papercuts[3];
            end
            4: begin
                tmp_ca_state_new[31] = update_rule_reg_papercuts[4];
            end
            5: begin
                tmp_ca_state_new[31] = update_rule_reg_papercuts[5];
            end
            6: begin
                tmp_ca_state_new[31] = update_rule_reg_papercuts[6];
            end
            7: begin
                tmp_ca_state_new[31] = update_rule_reg_papercuts[7];
            end
        endcase
        if ((pc_sel7 || (!pc_sel6 && (load_init_pattern)))) begin
            ca_state_new = init_pattern_data;
        end
        else begin
            ca_state_new = tmp_ca_state_new;
        end
        if ((pc_sel9 || (!pc_sel8 && (((pc_sel14 ? (load_init_pattern) :(pc_sel15 ? ( next_pattern) :(load_init_pattern || next_pattern)))))))) begin
            ca_state_we = 1;
        end
        else begin
            ca_state_we = 0;
        end
    end
endmodule