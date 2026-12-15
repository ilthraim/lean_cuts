module AntiLog2_muxed (
    input logic[9:0] DIN,
    input logic clk,
    output reg[23:0] DOUT,input logic pc_sel0, pc_sel1, pc_sel2, pc_sel3
);
    reg[3:0] barrelshfcnt;
    reg [3:0] barrelshfcnt_papercuts;
    assign barrelshfcnt_papercuts = {(pc_sel0 ? 1'b0 : barrelshfcnt[3]), barrelshfcnt[2:0]};
    reg[22:0] LUTout;
    reg [22:0] LUTout_papercuts;
    assign LUTout_papercuts = {(pc_sel1 ? 1'b0 : LUTout[22]), LUTout[21:0]};
    wire logic[38:0] tmp1 = ((pc_sel3 ? ({1'b1, LUTout_papercuts}) :({1'b1, LUTout_papercuts} << barrelshfcnt_papercuts)));
    wire logic [38:0] tmp1_papercuts;
    assign tmp1_papercuts = {(pc_sel2 ? 1'b0 : tmp1[38]), tmp1[37:0]};
    always @(posedge clk) begin
        barrelshfcnt <= DIN[9:6];
        DOUT <= tmp1_papercuts[38:15];
    end
    always @(posedge clk) begin
        case (DIN[5:0])
            0: begin
                LUTout <= 0;
            end
            1: begin
                LUTout <= 91346;
            end
            2: begin
                LUTout <= 183687;
            end
            3: begin
                LUTout <= 277033;
            end
            4: begin
                LUTout <= 371395;
            end
            5: begin
                LUTout <= 466786;
            end
            6: begin
                LUTout <= 563215;
            end
            7: begin
                LUTout <= 660693;
            end
            8: begin
                LUTout <= 759234;
            end
            9: begin
                LUTout <= 858847;
            end
            10: begin
                LUTout <= 959546;
            end
            11: begin
                LUTout <= 1061340;
            end
            12: begin
                LUTout <= 1164243;
            end
            13: begin
                LUTout <= 1268267;
            end
            14: begin
                LUTout <= 1373424;
            end
            15: begin
                LUTout <= 1479725;
            end
            16: begin
                LUTout <= 1587184;
            end
            17: begin
                LUTout <= 1695814;
            end
            18: begin
                LUTout <= 1805626;
            end
            19: begin
                LUTout <= 1916634;
            end
            20: begin
                LUTout <= 2028850;
            end
            21: begin
                LUTout <= 2142289;
            end
            22: begin
                LUTout <= 2256963;
            end
            23: begin
                LUTout <= 2372886;
            end
            24: begin
                LUTout <= 2490071;
            end
            25: begin
                LUTout <= 2608532;
            end
            26: begin
                LUTout <= 2728283;
            end
            27: begin
                LUTout <= 2849338;
            end
            28: begin
                LUTout <= 2971711;
            end
            29: begin
                LUTout <= 3095417;
            end
            30: begin
                LUTout <= 3220470;
            end
            31: begin
                LUTout <= 3346884;
            end
            32: begin
                LUTout <= 3474675;
            end
            33: begin
                LUTout <= 3603858;
            end
            34: begin
                LUTout <= 3734447;
            end
            35: begin
                LUTout <= 3866459;
            end
            36: begin
                LUTout <= 3999908;
            end
            37: begin
                LUTout <= 4134810;
            end
            38: begin
                LUTout <= 4271181;
            end
            39: begin
                LUTout <= 4409037;
            end
            40: begin
                LUTout <= 4548394;
            end
            41: begin
                LUTout <= 4689269;
            end
            42: begin
                LUTout <= 4831678;
            end
            43: begin
                LUTout <= 4975637;
            end
            44: begin
                LUTout <= 5121164;
            end
            45: begin
                LUTout <= 5268276;
            end
            46: begin
                LUTout <= 5416990;
            end
            47: begin
                LUTout <= 5567323;
            end
            48: begin
                LUTout <= 5719293;
            end
            49: begin
                LUTout <= 5872918;
            end
            50: begin
                LUTout <= 6028216;
            end
            51: begin
                LUTout <= 6185205;
            end
            52: begin
                LUTout <= 6343903;
            end
            53: begin
                LUTout <= 6504329;
            end
            54: begin
                LUTout <= 6666503;
            end
            55: begin
                LUTout <= 6830442;
            end
            56: begin
                LUTout <= 6996167;
            end
            57: begin
                LUTout <= 7163696;
            end
            58: begin
                LUTout <= 7333050;
            end
            59: begin
                LUTout <= 7504247;
            end
            60: begin
                LUTout <= 7677309;
            end
            61: begin
                LUTout <= 7852255;
            end
            62: begin
                LUTout <= 8029107;
            end
            63: begin
                LUTout <= 8207884;
            end
        endcase
    end
endmodule