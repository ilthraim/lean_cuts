module gost89_cfb_muxed (
    input logic clk,
    input logic reset,
    input logic mode,
    input logic load_data,
    input logic[511:0] sbox,
    input logic[255:0] key,
    input logic[63:0] in,
    output reg[63:0] out,
    output reg busy,input logic pc_sel0, pc_sel1, pc_sel2, pc_sel3, pc_sel4, pc_sel5, pc_sel6, pc_sel7, pc_sel8, pc_sel9, pc_sel10, pc_sel11, pc_sel12, pc_sel13, pc_sel14, pc_sel15, pc_sel16, pc_sel17, pc_sel18, pc_sel19, pc_sel20, pc_sel21, pc_sel22, pc_sel23, pc_sel24, pc_sel25, pc_sel26, pc_sel27, pc_sel28, pc_sel29, pc_sel30, pc_sel31, pc_sel32,input logic pc_sel_gost89_cfb_ecb_encrypt_0, pc_sel_gost89_cfb_ecb_encrypt_1, pc_sel_gost89_cfb_ecb_encrypt_2, pc_sel_gost89_cfb_ecb_encrypt_3, pc_sel_gost89_cfb_ecb_encrypt_4, pc_sel_gost89_cfb_ecb_encrypt_5, pc_sel_gost89_cfb_ecb_encrypt_6, pc_sel_gost89_cfb_ecb_encrypt_7, pc_sel_gost89_cfb_ecb_encrypt_8, pc_sel_gost89_cfb_ecb_encrypt_9, pc_sel_gost89_cfb_ecb_encrypt_10, pc_sel_gost89_cfb_ecb_encrypt_11, pc_sel_gost89_cfb_ecb_encrypt_12, pc_sel_gost89_cfb_ecb_encrypt_13, pc_sel_gost89_cfb_ecb_encrypt_14, pc_sel_gost89_cfb_ecb_encrypt_15, pc_sel_gost89_cfb_ecb_encrypt_16, pc_sel_gost89_cfb_ecb_encrypt_17, pc_sel_gost89_cfb_ecb_encrypt_18, pc_sel_gost89_cfb_ecb_encrypt_19, pc_sel_gost89_cfb_ecb_encrypt_20, pc_sel_gost89_cfb_ecb_encrypt_21, pc_sel_gost89_cfb_ecb_encrypt_22, pc_sel_gost89_cfb_ecb_encrypt_23, pc_sel_gost89_cfb_ecb_encrypt_rnd_0, pc_sel_gost89_cfb_ecb_encrypt_rnd_1, pc_sel_gost89_cfb_ecb_encrypt_rnd_2, pc_sel_gost89_cfb_ecb_encrypt_rnd_3, pc_sel_gost89_cfb_ecb_encrypt_rnd_4, pc_sel_gost89_cfb_ecb_encrypt_rnd_5
);
    reg[63:0] gamma;
    reg [63:0] gamma_papercuts;
    assign gamma_papercuts = {(pc_sel8 ? 1'b0 : gamma[63]), gamma[62:0]};
    reg[63:0] in_value;
    reg [63:0] in_value_papercuts;
    assign in_value_papercuts = {(pc_sel9 ? 1'b0 : in_value[63]), in_value[62:0]};
    wire logic[63:0] out_ecb;
    wire logic [63:0] out_ecb_papercuts;
    assign out_ecb_papercuts = {(pc_sel10 ? 1'b0 : out_ecb[63]), out_ecb[62:0]};
    wire logic reset_ecb;
    wire logic  reset_ecb_papercuts;
    assign reset_ecb_papercuts = pc_sel28 ? 1'b1 : (pc_sel27 ? 1'b0 : reset_ecb);
    wire logic load_ecb;
    wire logic  load_ecb_papercuts;
    assign load_ecb_papercuts = pc_sel30 ? 1'b1 : (pc_sel29 ? 1'b0 : load_ecb);
    wire logic busy_ecb;
    wire logic  busy_ecb_papercuts;
    assign busy_ecb_papercuts = pc_sel32 ? 1'b1 : (pc_sel31 ? 1'b0 : busy_ecb);
    assign load_ecb = ((pc_sel11 ? (!(reset)) :(pc_sel12 ? ( load_data) :(!(reset) && load_data))));
    assign reset_ecb = load_ecb_papercuts;
    gost89_cfb_ecb_encrypt_muxed ecb_encrypt (
        .clk(clk),
        .reset(reset_ecb_papercuts),
        .load_data(load_ecb_papercuts),
        .sbox(sbox),
        .key(key),
        .in(gamma_papercuts),
        .out(out_ecb),
        .busy(busy_ecb),.pc_sel0(pc_sel_gost89_cfb_ecb_encrypt_0),.pc_sel1(pc_sel_gost89_cfb_ecb_encrypt_1),.pc_sel2(pc_sel_gost89_cfb_ecb_encrypt_2),.pc_sel3(pc_sel_gost89_cfb_ecb_encrypt_3),.pc_sel4(pc_sel_gost89_cfb_ecb_encrypt_4),.pc_sel5(pc_sel_gost89_cfb_ecb_encrypt_5),.pc_sel6(pc_sel_gost89_cfb_ecb_encrypt_6),.pc_sel7(pc_sel_gost89_cfb_ecb_encrypt_7),.pc_sel8(pc_sel_gost89_cfb_ecb_encrypt_8),.pc_sel9(pc_sel_gost89_cfb_ecb_encrypt_9),.pc_sel10(pc_sel_gost89_cfb_ecb_encrypt_10),.pc_sel11(pc_sel_gost89_cfb_ecb_encrypt_11),.pc_sel12(pc_sel_gost89_cfb_ecb_encrypt_12),.pc_sel13(pc_sel_gost89_cfb_ecb_encrypt_13),.pc_sel14(pc_sel_gost89_cfb_ecb_encrypt_14),.pc_sel15(pc_sel_gost89_cfb_ecb_encrypt_15),.pc_sel16(pc_sel_gost89_cfb_ecb_encrypt_16),.pc_sel17(pc_sel_gost89_cfb_ecb_encrypt_17),.pc_sel18(pc_sel_gost89_cfb_ecb_encrypt_18),.pc_sel19(pc_sel_gost89_cfb_ecb_encrypt_19),.pc_sel20(pc_sel_gost89_cfb_ecb_encrypt_20),.pc_sel21(pc_sel_gost89_cfb_ecb_encrypt_21),.pc_sel22(pc_sel_gost89_cfb_ecb_encrypt_22),.pc_sel23(pc_sel_gost89_cfb_ecb_encrypt_23),.pc_sel_gost89_cfb_ecb_encrypt_rnd_0(pc_sel_gost89_cfb_ecb_encrypt_rnd_0),.pc_sel_gost89_cfb_ecb_encrypt_rnd_1(pc_sel_gost89_cfb_ecb_encrypt_rnd_1),.pc_sel_gost89_cfb_ecb_encrypt_rnd_2(pc_sel_gost89_cfb_ecb_encrypt_rnd_2),.pc_sel_gost89_cfb_ecb_encrypt_rnd_3(pc_sel_gost89_cfb_ecb_encrypt_rnd_3),.pc_sel_gost89_cfb_ecb_encrypt_rnd_4(pc_sel_gost89_cfb_ecb_encrypt_rnd_4),.pc_sel_gost89_cfb_ecb_encrypt_rnd_5(pc_sel_gost89_cfb_ecb_encrypt_rnd_5)
    );
    always @(posedge clk) begin
        if ((pc_sel1 || (!pc_sel0 && (((pc_sel13 ? (reset) :(pc_sel14 ? ( !(load_data)) :(reset && !(load_data))))))))) begin
            gamma <= in;
            busy <= 0;
        end
        if ((pc_sel3 || (!pc_sel2 && (((pc_sel15 ? (!(reset)) :(pc_sel16 ? ( load_data) :(!(reset) & load_data)))))))) begin
            in_value <= in;
            busy <= 1;
        end
        if ((pc_sel5 || (!pc_sel4 && (((pc_sel17 ? (((pc_sel19 ? (((pc_sel21 ? (!(reset)) :(pc_sel22 ? ( !(load_data)) :(!(reset) && !(load_data)))))) :(pc_sel20 ? ( !(busy_ecb_papercuts)) :(((pc_sel21 ? (!(reset)) :(pc_sel22 ? ( !(load_data)) :(!(reset) && !(load_data))))) && !(busy_ecb_papercuts)))))) :(pc_sel18 ? ( busy) :(((pc_sel19 ? (((pc_sel21 ? (!(reset)) :(pc_sel22 ? ( !(load_data)) :(!(reset) && !(load_data)))))) :(pc_sel20 ? ( !(busy_ecb_papercuts)) :(((pc_sel21 ? (!(reset)) :(pc_sel22 ? ( !(load_data)) :(!(reset) && !(load_data))))) && !(busy_ecb_papercuts))))) && busy)))))))) begin
            if ((pc_sel7 || (!pc_sel6 && (mode)))) begin
                gamma <= in_value_papercuts;
            end
            else begin
                gamma <= ((pc_sel23 ? (out_ecb_papercuts) :(pc_sel24 ? ( in_value_papercuts) :(out_ecb_papercuts ^ in_value_papercuts))));
            end
            out <= ((pc_sel25 ? (out_ecb_papercuts) :(pc_sel26 ? ( in_value_papercuts) :(out_ecb_papercuts ^ in_value_papercuts))));
            busy <= 0;
        end
    end
endmodule