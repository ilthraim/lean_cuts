module diffeq_paj_convert (
    input logic[31:0] Xinport,
    input logic[31:0] Yinport,
    input logic[31:0] Uinport,
    input logic[31:0] Aport,
    input logic[31:0] DXport,
    output reg[31:0] Xoutport,
    output reg[31:0] Youtport,
    output reg[31:0] Uoutport,
    input logic clk,
    input logic reset
);
    reg[31:0] x_var;
    reg[31:0] y_var;
    reg[31:0] u_var;
    wire logic[31:0] temp;
    reg looping;
    assign temp = (u_var * DXport);
    always @(posedge clk) begin
        if ((reset == 1'b1)) begin
            looping <= 1'b0;
            x_var <= 0;
            y_var <= 0;
            u_var <= 0;
        end
        else if ((looping == 1'b0)) begin
            x_var <= Xinport;
            y_var <= Yinport;
            u_var <= Uinport;
            looping <= 1'b1;
        end
        else if ((x_var < Aport)) begin
            u_var <= ((u_var - ((temp * 3) * x_var)) - ((DXport * 3) * y_var));
            y_var <= (y_var + temp);
            x_var <= (x_var + DXport);
            looping <= looping;
        end
        else begin
            Xoutport <= x_var;
            Youtport <= y_var;
            Uoutport <= u_var;
            looping <= 1'b0;
        end
    end
endmodule