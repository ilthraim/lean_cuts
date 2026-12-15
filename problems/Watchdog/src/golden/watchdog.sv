module watchdog (
    input logic wb_clk_i,
    input logic wb_rst_i,
    input logic[31:0] wb_dat_i,
    output reg[31:0] wb_dat_o,
    input logic wb_we_i,
    input logic wb_stb_i,
    input logic wb_cyc_i,
    output logic wb_ack_o,
    output reg wb_int_o
);
    reg stb;
    reg we;
    reg[31:0] dat_ir;
    assign wb_ack_o = stb;
    always @(posedge wb_rst_i or posedge wb_clk_i) begin
        if (wb_rst_i) begin
            stb <= 1'b0;
            we <= 1'b0;
            dat_ir <= 32'd0;
        end
        else begin
            stb <= (wb_stb_i && wb_cyc_i);
            we <= wb_we_i;
            dat_ir <= wb_dat_i;
        end
    end
    always @(posedge wb_rst_i or posedge wb_clk_i) begin
        if (wb_rst_i) begin
            wb_dat_o <= 32'd4294967295;
        end
        else if ((stb && we)) begin
            wb_dat_o <= dat_ir;
        end
        else if (~&(wb_dat_o)) begin
            wb_dat_o <= (wb_dat_o - 32'd1);
        end
    end
    always @(posedge wb_rst_i or posedge wb_clk_i) begin
        if (wb_rst_i) begin
            wb_int_o <= 1'b0;
        end
        else if (stb) begin
            wb_int_o <= 1'b0;
        end
        else if (~|(wb_dat_o)) begin
            wb_int_o <= 1'b1;
        end
    end
endmodule