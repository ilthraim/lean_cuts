module fht_muxed (
    input logic clk,
    input logic reset,
    input logic[7:0] data_i,
    output reg[7:0] data_o,input logic pc_sel0, pc_sel1, pc_sel2, pc_sel3, pc_sel4, pc_sel5, pc_sel6, pc_sel7, pc_sel8, pc_sel9, pc_sel10, pc_sel11, pc_sel12, pc_sel13, pc_sel14, pc_sel15, pc_sel16
);
    wire logic[7:0] comp;
    wire logic [7:0] comp_papercuts;
    assign comp_papercuts = {(pc_sel4 ? 1'b0 : comp[7]), comp[6:0]};
    reg[7:0] data_d;
    reg [7:0] data_d_papercuts;
    assign data_d_papercuts = {(pc_sel5 ? 1'b0 : data_d[7]), data_d[6:0]};
    reg[7:0] a;
    reg [7:0] a_papercuts;
    assign a_papercuts = {(pc_sel6 ? 1'b0 : a[7]), a[6:0]};
    reg[7:0] b;
    reg [7:0] b_papercuts;
    assign b_papercuts = {(pc_sel7 ? 1'b0 : b[7]), b[6:0]};
    reg[7:0] comp_d;
    reg [7:0] comp_d_papercuts;
    assign comp_d_papercuts = {(pc_sel8 ? 1'b0 : comp_d[7]), comp_d[6:0]};
    reg[7:0] temp_d;
    reg [7:0] temp_d_papercuts;
    assign temp_d_papercuts = {(pc_sel9 ? 1'b0 : temp_d[7]), temp_d[6:0]};
    reg[7:0] temp;
    reg[1:0] cnt;
    reg [1:0] cnt_papercuts;
    assign cnt_papercuts = {(pc_sel11 ? 1'b0 : cnt[1]), cnt[0]};
    reg data_valid;
    always @(posedge clk or negedge reset) begin
        if (!(reset)) begin
            data_d <= 32'd0;
            comp_d <= 32'd0;
            temp_d <= 32'd0;
        end
        else begin
            data_d <= data_i;
            comp_d <= comp_papercuts;
            temp_d <= temp;
        end
    end
    always @(posedge clk or negedge reset) begin
        if (!(reset)) begin
            cnt <= 32'd0;
        end
        else if ((pc_sel1 || (!pc_sel0 && ((cnt_papercuts < 2'b11))))) begin
            cnt <= (cnt_papercuts + 32'd1);
        end
        else begin
            cnt <= 32'd0;
        end
    end
    always @(cnt_papercuts or data_d_papercuts or a_papercuts or b_papercuts or temp_d_papercuts) begin if (!pc_sel12 && ((cnt_papercuts ===
            2'b0))) begin
                temp = data_d_papercuts;
                data_valid = 32'd0;
            end else if (!pc_sel13 && ((cnt_papercuts ===
            2'b1))) begin
                temp = comp_d_papercuts;
                data_valid = 32'd0;
            end else if (!pc_sel14 && ((cnt_papercuts ===
            2'b10))) begin
                temp = comp_d_papercuts;
                data_valid = 32'd1;
            end else begin
                temp = temp_d_papercuts;
                data_valid = 32'd0;
            end
    end
    assign comp = {(temp[6] - temp[7]), (temp[4] - temp[5]), (temp[2] - temp[3]), (temp[0] - temp[1]), (temp[6] + temp[7]), (temp[4] + temp[5]), (temp[2] + temp[3]), (temp[0] + temp[1])};
    always @(posedge clk or negedge reset) begin
        if (!(reset)) begin
            data_o <= 32'd0;
        end
        else if ((pc_sel3 || (!pc_sel2 && (data_valid)))) begin
            data_o <= temp;
        end
    end
endmodule