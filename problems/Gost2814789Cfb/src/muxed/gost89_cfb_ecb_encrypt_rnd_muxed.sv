
module gost89_cfb_ecb_encrypt_rnd_muxed (
    input logic clk,
    input logic[511:0] sbox,
    input logic[31:0] key,
    input logic[31:0] n1,
    input logic[31:0] n2,
    output logic[31:0] out1,
    output logic[31:0] out2,input logic pc_sel0, pc_sel1, pc_sel2, pc_sel3, pc_sel4, pc_sel5
);
    wire logic[31:0] tmp1;
    wire logic [31:0] tmp1_papercuts;
    assign tmp1_papercuts = {(pc_sel0 ? 1'b0 : tmp1[31]), tmp1[30:0]};
    wire logic[31:0] tmp2;
    wire logic [31:0] tmp2_papercuts;
    assign tmp2_papercuts = {(pc_sel1 ? 1'b0 : tmp2[31]), tmp2[30:0]};
    assign tmp1 = (n1 + key);
    gost89_cfb_ecb_encrypt_rnd_sbox1_muxed sbox1 (
        .sbox(sbox[511:448]),
        .in(tmp1_papercuts[3:0]),
        .out(tmp2[3:0])
    );
    gost89_cfb_ecb_encrypt_rnd_sbox2_muxed sbox2 (
        .sbox(sbox[447:384]),
        .in(tmp1_papercuts[7:4]),
        .out(tmp2[7:4])
    );
    gost89_cfb_ecb_encrypt_rnd_sbox3_muxed sbox3 (
        .sbox(sbox[383:320]),
        .in(tmp1_papercuts[11:8]),
        .out(tmp2[11:8])
    );
    gost89_cfb_ecb_encrypt_rnd_sbox4_muxed sbox4 (
        .sbox(sbox[319:256]),
        .in(tmp1_papercuts[15:12]),
        .out(tmp2[15:12])
    );
    gost89_cfb_ecb_encrypt_rnd_sbox5_muxed sbox5 (
        .sbox(sbox[255:192]),
        .in(tmp1_papercuts[19:16]),
        .out(tmp2[19:16])
    );
    gost89_cfb_ecb_encrypt_rnd_sbox6_muxed sbox6 (
        .sbox(sbox[191:128]),
        .in(tmp1_papercuts[23:20]),
        .out(tmp2[23:20])
    );
    gost89_cfb_ecb_encrypt_rnd_sbox7_muxed sbox7 (
        .sbox(sbox[127:64]),
        .in(tmp1_papercuts[27:24]),
        .out(tmp2[27:24])
    );
    gost89_cfb_ecb_encrypt_rnd_sbox8_muxed sbox8 (
        .sbox(sbox[63:0]),
        .in(tmp1_papercuts[31:28]),
        .out(tmp2[31:28])
    );
    assign out1[10:0] = ((pc_sel2 ? (tmp2_papercuts[31:21]) :(pc_sel3 ? ( n2[10:0]) :(tmp2_papercuts[31:21] ^ n2[10:0]))));
    assign out1[31:11] = ((pc_sel4 ? (tmp2_papercuts[20:0]) :(pc_sel5 ? ( n2[31:11]) :(tmp2_papercuts[20:0] ^ n2[31:11]))));
    assign out2 = n1;
endmodule