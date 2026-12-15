module watchdog_muxed (
    input logic wb_clk_i,
    input logic wb_rst_i,
    input logic[31:0] wb_dat_i,
    output reg[31:0] wb_dat_o,
    input logic wb_we_i,
    input logic wb_stb_i,
    input logic wb_cyc_i,
    output logic wb_ack_o,
    output reg wb_int_o,input logic pc_sel0, pc_sel1, pc_sel2, pc_sel3, pc_sel4, pc_sel5, pc_sel6, pc_sel7, pc_sel8, pc_sel9, pc_sel10, pc_sel11, pc_sel12, pc_sel13, pc_sel14, pc_sel15, pc_sel16
);
    reg stb;
    reg  stb_papercuts;
    assign stb_papercuts = pc_sel14 ? 1'b1 : (pc_sel13 ? 1'b0 : stb);
    reg we;
    reg  we_papercuts;
    assign we_papercuts = pc_sel16 ? 1'b1 : (pc_sel15 ? 1'b0 : we);
    reg[31:0] dat_ir;
    reg [31:0] dat_ir_papercuts;
    assign dat_ir_papercuts = {(pc_sel8 ? 1'b0 : dat_ir[31]), dat_ir[30:0]};
    assign wb_ack_o = stb_papercuts;
    always @(posedge wb_rst_i or posedge wb_clk_i) begin
        if (wb_rst_i) begin
            stb <= 1'b0;
            we <= 1'b0;
            dat_ir <= 32'd0;
        end
        else begin
            stb <= ((pc_sel9 ? (wb_stb_i) :(pc_sel10 ? ( wb_cyc_i) :(wb_stb_i && wb_cyc_i))));
            we <= wb_we_i;
            dat_ir <= wb_dat_i;
        end
    end
    always @(posedge wb_rst_i or posedge wb_clk_i) begin
        if (wb_rst_i) begin
            wb_dat_o <= 32'd4294967295;
        end
        else if ((pc_sel1 || (!pc_sel0 && (((pc_sel11 ? (stb_papercuts) :(pc_sel12 ? ( we_papercuts) :(stb_papercuts && we_papercuts)))))))) begin
            wb_dat_o <= dat_ir_papercuts;
        end
        else if ((pc_sel3 || (!pc_sel2 && (~&(wb_dat_o))))) begin
            wb_dat_o <= (wb_dat_o - 32'd1);
        end
    end
    always @(posedge wb_rst_i or posedge wb_clk_i) begin
        if (wb_rst_i) begin
            wb_int_o <= 1'b0;
        end
        else if ((pc_sel5 || (!pc_sel4 && (stb_papercuts)))) begin
            wb_int_o <= 1'b0;
        end
        else if ((pc_sel7 || (!pc_sel6 && (~|(wb_dat_o))))) begin
            wb_int_o <= 1'b1;
        end
    end
endmodule