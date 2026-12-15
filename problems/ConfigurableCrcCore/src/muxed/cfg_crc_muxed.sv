module cfg_crc_muxed #(
    parameter logic signed[31:0] datw = 6,
    parameter logic[5:0] coff = 6'b100101
) (
    input logic clk,
    input logic rst,
    input logic rst_syn,
    input logic crc_en,
    input logic dat_i,
    output reg[4:0] dat_o,input logic pc_sel0, pc_sel1, pc_sel2, pc_sel3, pc_sel4, pc_sel5, pc_sel6, pc_sel7, pc_sel8, pc_sel9, pc_sel10, pc_sel11
);
    wire logic lsb = ((pc_sel6 ? (dat_i) :(pc_sel7 ? ( dat_o[4]) :(dat_i ^ dat_o[4]))));
    wire logic  lsb_papercuts;
    assign lsb_papercuts = pc_sel11 ? 1'b1 : (pc_sel10 ? 1'b0 : lsb);
    integer i;
    always @(posedge clk or posedge rst) begin
        if (rst) begin
            dat_o <= 0;
        end
        else if ((pc_sel1 || (!pc_sel0 && (rst_syn)))) begin
            dat_o <= 0;
        end
        else if ((pc_sel3 || (!pc_sel2 && (crc_en)))) begin
            dat_o[0] <= lsb_papercuts;
            for (i = 0; (i <= 3); i = (i + 1)) begin
                if ((pc_sel5 || (!pc_sel4 && (coff[(i + 1)])))) begin
                    dat_o[(i + 1)] <= ((pc_sel8 ? (dat_o[i]) :(pc_sel9 ? ( lsb_papercuts) :(dat_o[i] ^ lsb_papercuts))));
                end
                else begin
                    dat_o[(i + 1)] <= dat_o[i];
                end
            end
        end
    end
endmodule