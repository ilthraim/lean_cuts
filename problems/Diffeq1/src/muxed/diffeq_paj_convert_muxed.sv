module diffeq_paj_convert_muxed (
    input logic[31:0] Xinport,
    input logic[31:0] Yinport,
    input logic[31:0] Uinport,
    input logic[31:0] Aport,
    input logic[31:0] DXport,
    output reg[31:0] Xoutport,
    output reg[31:0] Youtport,
    output reg[31:0] Uoutport,
    input logic clk,
    input logic reset,input logic pc_sel0, pc_sel1, pc_sel2, pc_sel3, pc_sel4, pc_sel5, pc_sel6, pc_sel7, pc_sel8, pc_sel9, pc_sel10, pc_sel11
);
    reg[31:0] x_var;
    reg [31:0] x_var_papercuts;
    assign x_var_papercuts = {(pc_sel6 ? 1'b0 : x_var[31]), x_var[30:0]};
    reg[31:0] y_var;
    reg [31:0] y_var_papercuts;
    assign y_var_papercuts = {(pc_sel7 ? 1'b0 : y_var[31]), y_var[30:0]};
    reg[31:0] u_var;
    reg [31:0] u_var_papercuts;
    assign u_var_papercuts = {(pc_sel8 ? 1'b0 : u_var[31]), u_var[30:0]};
    wire logic[31:0] temp;
    wire logic [31:0] temp_papercuts;
    assign temp_papercuts = {(pc_sel9 ? 1'b0 : temp[31]), temp[30:0]};
    reg looping;
    reg  looping_papercuts;
    assign looping_papercuts = pc_sel11 ? 1'b1 : (pc_sel10 ? 1'b0 : looping);
    assign temp = (u_var_papercuts * DXport);
    always @(posedge clk) begin
        if ((pc_sel1 || (!pc_sel0 && ((reset == 1'b1))))) begin
            looping <= 1'b0;
            x_var <= 0;
            y_var <= 0;
            u_var <= 0;
        end
        else if ((pc_sel3 || (!pc_sel2 && ((looping_papercuts == 1'b0))))) begin
            x_var <= Xinport;
            y_var <= Yinport;
            u_var <= Uinport;
            looping <= 1'b1;
        end
        else if ((pc_sel5 || (!pc_sel4 && ((x_var_papercuts < Aport))))) begin
            u_var <= ((u_var_papercuts - ((temp_papercuts * 3) * x_var_papercuts)) - ((DXport * 3) * y_var_papercuts));
            y_var <= (y_var_papercuts + temp_papercuts);
            x_var <= (x_var_papercuts + DXport);
            looping <= looping_papercuts;
        end
        else begin
            Xoutport <= x_var_papercuts;
            Youtport <= y_var_papercuts;
            Uoutport <= u_var_papercuts;
            looping <= 1'b0;
        end
    end
endmodule