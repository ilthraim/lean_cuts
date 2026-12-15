module cfg_crc #(
    parameter logic signed[31:0] datw = 6,
    parameter logic[5:0] coff = 6'b100101
) (
    input logic clk,
    input logic rst,
    input logic rst_syn,
    input logic crc_en,
    input logic dat_i,
    output reg[4:0] dat_o
);
    wire logic lsb = (dat_i ^ dat_o[4]);
    integer i;
    always @(posedge clk or posedge rst) begin
        if (rst) begin
            dat_o <= 0;
        end
        else if (rst_syn) begin
            dat_o <= 0;
        end
        else if (crc_en) begin
            dat_o[0] <= lsb;
            for (i = 0; (i <= 3); i = (i + 1)) begin
                if (coff[(i + 1)]) begin
                    dat_o[(i + 1)] <= (dat_o[i] ^ lsb);
                end
                else begin
                    dat_o[(i + 1)] <= dat_o[i];
                end
            end
        end
    end
endmodule