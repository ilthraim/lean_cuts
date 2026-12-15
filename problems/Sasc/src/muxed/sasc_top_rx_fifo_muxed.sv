
module sasc_top_rx_fifo_muxed (
    input logic clk,
    input logic rst,
    input logic clr,
    input logic[7:0] din,
    input logic we,
    output logic[7:0] dout,
    input logic re,
    output logic full,
    output logic empty,input logic pc_sel0, pc_sel1, pc_sel2, pc_sel3, pc_sel4, pc_sel5, pc_sel6, pc_sel7, pc_sel8, pc_sel9, pc_sel10, pc_sel11, pc_sel12, pc_sel13, pc_sel14, pc_sel15, pc_sel16, pc_sel17, pc_sel18, pc_sel19, pc_sel20, pc_sel21, pc_sel22, pc_sel23, pc_sel24, pc_sel25, pc_sel26, pc_sel27, pc_sel28, pc_sel29, pc_sel30
);
    reg[7:0] mem[0:3];
    reg[1:0] wp;
    reg [1:0] wp_papercuts;
    assign wp_papercuts = {(pc_sel19 ? 1'b0 : wp[1]), wp[0]};
    reg[1:0] rp;
    reg [1:0] rp_papercuts;
    assign rp_papercuts = {(pc_sel20 ? 1'b0 : rp[1]), rp[0]};
    wire logic[1:0] wp_p1;
    wire logic [1:0] wp_p1_papercuts;
    assign wp_p1_papercuts = {(pc_sel21 ? 1'b0 : wp_p1[1]), wp_p1[0]};
    wire logic[1:0] rp_p1;
    wire logic [1:0] rp_p1_papercuts;
    assign rp_p1_papercuts = {(pc_sel22 ? 1'b0 : rp_p1[1]), rp_p1[0]};
    reg gb;
    reg  gb_papercuts;
    assign gb_papercuts = pc_sel30 ? 1'b1 : (pc_sel29 ? 1'b0 : gb);
    always @(posedge clk or negedge rst) begin
        if (!(rst)) begin
            wp <= 2'b0;
        end
        else if ((pc_sel1 || (!pc_sel0 && (clr)))) begin
            wp <= 2'b0;
        end
        else if ((pc_sel3 || (!pc_sel2 && (we)))) begin
            wp <= wp_p1_papercuts;
        end
    end
    assign wp_p1 = (wp_papercuts + 2'b1);
    always @(posedge clk or negedge rst) begin
        if (!(rst)) begin
            rp <= 2'b0;
        end
        else if ((pc_sel5 || (!pc_sel4 && (clr)))) begin
            rp <= 2'b0;
        end
        else if ((pc_sel7 || (!pc_sel6 && (re)))) begin
            rp <= rp_p1_papercuts;
        end
    end
    assign rp_p1 = (rp_papercuts + 2'b1);
    assign dout = mem[rp];
    always @(posedge clk) begin
        if ((pc_sel9 || (!pc_sel8 && (we)))) begin
            mem[wp] <= din;
        end
    end
    assign empty = ((pc_sel23 ? ((wp_papercuts == rp_papercuts)) :(pc_sel24 ? ( !(gb_papercuts)) :((wp_papercuts == rp_papercuts) & !(gb_papercuts)))));
    assign full = ((pc_sel25 ? ((wp_papercuts == rp_papercuts)) :(pc_sel26 ? ( gb_papercuts) :((wp_papercuts == rp_papercuts) & gb_papercuts))));
    always @(posedge clk) begin
        if ((pc_sel11 || (!pc_sel10 && (!(rst))))) begin
            gb <= 1'b0;
        end
        else if ((pc_sel13 || (!pc_sel12 && (clr)))) begin
            gb <= 1'b0;
        end
        else if ((pc_sel15 || (!pc_sel14 && (((pc_sel27 ? ((wp_p1_papercuts == rp_papercuts)) :(pc_sel28 ? ( we) :((wp_p1_papercuts == rp_papercuts) & we)))))))) begin
            gb <= 1'b1;
        end
        else if ((pc_sel17 || (!pc_sel16 && (re)))) begin
            gb <= 1'b0;
        end
    end
endmodule