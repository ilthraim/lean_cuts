
module gost89_cfb_ecb_encrypt_muxed (
    input logic clk,
    input logic reset,
    input logic load_data,
    input logic[511:0] sbox,
    input logic[255:0] key,
    input logic[63:0] in,
    output reg[63:0] out,
    output reg busy,input logic pc_sel0, pc_sel1, pc_sel2, pc_sel3, pc_sel4, pc_sel5, pc_sel6, pc_sel7, pc_sel8, pc_sel9, pc_sel10, pc_sel11, pc_sel12, pc_sel13, pc_sel14, pc_sel15, pc_sel16, pc_sel17, pc_sel18, pc_sel19, pc_sel20, pc_sel21, pc_sel22, pc_sel23,input logic pc_sel_gost89_cfb_ecb_encrypt_rnd_0, pc_sel_gost89_cfb_ecb_encrypt_rnd_1, pc_sel_gost89_cfb_ecb_encrypt_rnd_2, pc_sel_gost89_cfb_ecb_encrypt_rnd_3, pc_sel_gost89_cfb_ecb_encrypt_rnd_4, pc_sel_gost89_cfb_ecb_encrypt_rnd_5
);
    reg[5:0] round_num;
    reg [5:0] round_num_papercuts;
    assign round_num_papercuts = {(pc_sel12 ? 1'b0 : round_num[5]), round_num[4:0]};
    reg[31:0] n1;
    reg [31:0] n1_papercuts;
    assign n1_papercuts = {(pc_sel13 ? 1'b0 : n1[31]), n1[30:0]};
    reg[31:0] n2;
    reg [31:0] n2_papercuts;
    assign n2_papercuts = {(pc_sel14 ? 1'b0 : n2[31]), n2[30:0]};
    reg[31:0] round_key;
    reg [31:0] round_key_papercuts;
    assign round_key_papercuts = {(pc_sel15 ? 1'b0 : round_key[31]), round_key[30:0]};
    wire logic[31:0] out1;
    wire logic [31:0] out1_papercuts;
    assign out1_papercuts = {(pc_sel16 ? 1'b0 : out1[31]), out1[30:0]};
    wire logic[31:0] out2;
    wire logic [31:0] out2_papercuts;
    assign out2_papercuts = {(pc_sel17 ? 1'b0 : out2[31]), out2[30:0]};
    gost89_cfb_ecb_encrypt_rnd_muxed rnd (
        .clk(clk),
        .sbox(sbox),
        .key(round_key_papercuts),
        .n1(n1_papercuts),
        .n2(n2_papercuts),
        .out1(out1),
        .out2(out2),.pc_sel0(pc_sel_gost89_cfb_ecb_encrypt_rnd_0),.pc_sel1(pc_sel_gost89_cfb_ecb_encrypt_rnd_1),.pc_sel2(pc_sel_gost89_cfb_ecb_encrypt_rnd_2),.pc_sel3(pc_sel_gost89_cfb_ecb_encrypt_rnd_3),.pc_sel4(pc_sel_gost89_cfb_ecb_encrypt_rnd_4),.pc_sel5(pc_sel_gost89_cfb_ecb_encrypt_rnd_5)
    );
    always @(posedge clk) begin
        if ((pc_sel1 || (!pc_sel0 && (load_data)))) begin
            n1 <= in[63:32];
            n2 <= in[31:0];
            busy <= 1;
            round_num <= 0;
        end
        if ((pc_sel3 || (!pc_sel2 && (((pc_sel18 ? (reset) :(pc_sel19 ? ( !(load_data)) :(reset && !(load_data))))))))) begin
            busy <= 0;
            round_num <= 32;
        end
        if ((pc_sel5 || (!pc_sel4 && (((pc_sel20 ? (!(reset)) :(pc_sel21 ? ( !(load_data)) :(!(reset) && !(load_data))))))))) begin
            if ((pc_sel7 || (!pc_sel6 && ((round_num_papercuts < 32))))) begin
                round_num <= (round_num_papercuts + 1);
            end
            if ((pc_sel9 || (!pc_sel8 && (((pc_sel22 ? ((round_num_papercuts > 0)) :(pc_sel23 ? ( (round_num_papercuts < 32)) :((round_num_papercuts > 0) && (round_num_papercuts < 32))))))))) begin
                n1 <= out1_papercuts;
                n2 <= out2_papercuts;
            end
            if ((pc_sel11 || (!pc_sel10 && ((round_num_papercuts == 32))))) begin
                out[63:32] <= out2_papercuts;
                out[31:0] <= out1_papercuts;
                busy <= 0;
            end
        end
    end
    always @(posedge clk) begin
        case (round_num_papercuts)
            0: begin
                round_key <= key[255:224];
            end
            1: begin
                round_key <= key[223:192];
            end
            2: begin
                round_key <= key[191:160];
            end
            3: begin
                round_key <= key[159:128];
            end
            4: begin
                round_key <= key[127:96];
            end
            5: begin
                round_key <= key[95:64];
            end
            6: begin
                round_key <= key[63:32];
            end
            7: begin
                round_key <= key[31:0];
            end
            8: begin
                round_key <= key[255:224];
            end
            9: begin
                round_key <= key[223:192];
            end
            10: begin
                round_key <= key[191:160];
            end
            11: begin
                round_key <= key[159:128];
            end
            12: begin
                round_key <= key[127:96];
            end
            13: begin
                round_key <= key[95:64];
            end
            14: begin
                round_key <= key[63:32];
            end
            15: begin
                round_key <= key[31:0];
            end
            16: begin
                round_key <= key[255:224];
            end
            17: begin
                round_key <= key[223:192];
            end
            18: begin
                round_key <= key[191:160];
            end
            19: begin
                round_key <= key[159:128];
            end
            20: begin
                round_key <= key[127:96];
            end
            21: begin
                round_key <= key[95:64];
            end
            22: begin
                round_key <= key[63:32];
            end
            23: begin
                round_key <= key[31:0];
            end
            24: begin
                round_key <= key[31:0];
            end
            25: begin
                round_key <= key[63:32];
            end
            26: begin
                round_key <= key[95:64];
            end
            27: begin
                round_key <= key[127:96];
            end
            28: begin
                round_key <= key[159:128];
            end
            29: begin
                round_key <= key[191:160];
            end
            30: begin
                round_key <= key[223:192];
            end
            31: begin
                round_key <= key[255:224];
            end
        endcase
    end
endmodule