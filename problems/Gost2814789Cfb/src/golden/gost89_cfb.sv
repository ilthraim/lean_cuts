module gost89_cfb (
    input logic clk,
    input logic reset,
    input logic mode,
    input logic load_data,
    input logic[511:0] sbox,
    input logic[255:0] key,
    input logic[63:0] in,
    output reg[63:0] out,
    output reg busy
);
    reg[63:0] gamma;
    reg[63:0] in_value;
    wire logic[63:0] out_ecb;
    wire logic reset_ecb;
    wire logic load_ecb;
    wire logic busy_ecb;
    assign load_ecb = (!(reset) && load_data);
    assign reset_ecb = load_ecb;
    gost89_cfb_ecb_encrypt ecb_encrypt (
        .clk(clk),
        .reset(reset_ecb),
        .load_data(load_ecb),
        .sbox(sbox),
        .key(key),
        .in(gamma),
        .out(out_ecb),
        .busy(busy_ecb)
    );
    always @(posedge clk) begin
        if ((reset && !(load_data))) begin
            gamma <= in;
            busy <= 0;
        end
        if ((!(reset) & load_data)) begin
            in_value <= in;
            busy <= 1;
        end
        if ((((!(reset) && !(load_data)) && !(busy_ecb)) && busy)) begin
            if (mode) begin
                gamma <= in_value;
            end
            else begin
                gamma <= (out_ecb ^ in_value);
            end
            out <= (out_ecb ^ in_value);
            busy <= 0;
        end
    end
endmodule