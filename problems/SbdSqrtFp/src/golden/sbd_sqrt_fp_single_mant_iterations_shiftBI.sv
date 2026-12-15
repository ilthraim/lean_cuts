
module sbd_sqrt_fp_single_mant_iterations_shiftBI (
    input logic[2:0] SINLSB,
    input logic[1:0] SINMSB,
    input logic[47:0] PIN,
    input logic LOAD,
    input logic LR,
    input logic RST,
    input logic SHIFT,
    input logic CLK,
    output logic[47:0] POUT
);
    reg[47:0] writeData;
    reg[47:0] readData;
    wire logic[1:0] sel = {LOAD, LR};
    assign POUT = readData;
    always @(posedge CLK) begin
        if (RST) begin
            readData <= 0;
        end
        else if ((SHIFT | LOAD)) begin
            readData <= writeData;
        end
    end
    always @(sel or readData or SINLSB or SINMSB or PIN) begin
        casez (sel)
            2'b0: begin
                writeData = {readData[44:0], SINLSB};
            end
            2'b1: begin
                writeData = {SINMSB, readData[47:2]};
            end
            2'b1z: begin
                writeData = PIN;
            end
        endcase
    end
endmodule